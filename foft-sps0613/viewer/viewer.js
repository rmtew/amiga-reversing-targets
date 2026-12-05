const $ = (id) => document.getElementById(id);
const colors = {unclassified:'#969ca8', recognized:'#547fbd', structure:'#14866f', assets:'#b46b16'};
const labels = {unclassified:'Unclassified', recognized:'Recognized · limited semantics', structure:'Supported record layout', assets:'Intentional asset'};
const hex = (n) => '$' + n.toString(16).toUpperCase();
const node = (tag, text, cls) => { const e=document.createElement(tag); if(text!==undefined)e.textContent=text; if(cls)e.className=cls; return e; };
const sha = async (bytes) => [...new Uint8Array(await crypto.subtle.digest('SHA-256',bytes))].map(x=>x.toString(16).padStart(2,'0')).join('');
let report, index, member='main', group=null, selected=0, columns=32, sourceToken=0;
const sourceCache=new Map();
const evidenceURL=(path)=>`https://github.com/rmtew/amiga-reversing2/blob/${index.analysis_commit}/${path}`;
const link=(text,url)=>{const a=node('a',text);a.href=url;a.target='_blank';a.rel='noopener';return a;};
const intersects=(a,b)=>a.start<b.end&&b.start<a.end;
const tileEntries=(tile)=>index.entries.filter(e=>e.member===member&&intersects(e,tile));
function matches(tile){const entries=tileEntries(tile);return group==='unassigned'?!entries.some(e=>e.groups.length):!group||entries.some(e=>e.groups.includes(group));}
function error(message){$('error').hidden=false;$('error').textContent=message;}
function updateShare(){const url=new URL(location.href);url.search='';url.searchParams.set('member',member);url.searchParams.set('address',report.decoded[member].tiles[selected].start.toString(16));if(group)url.searchParams.set('group',group);$('share').href=url.href;}
function drawGrid(){
  columns=matchMedia('(max-width:600px)').matches?6:32;
  const step=columns===6?44:20, edge=step-2, tiles=report.decoded[member].tiles;
  const svg=document.createElementNS('http://www.w3.org/2000/svg','svg');
  svg.setAttribute('viewBox',`0 0 ${65+columns*step} ${24+Math.ceil(tiles.length/columns)*step}`);
  svg.setAttribute('role','grid');svg.setAttribute('aria-label',`${member} offset-aligned source tiles`);
  tiles.forEach((t,i)=>{
    const x=65+(i%columns)*step,y=18+Math.floor(i/columns)*step;
    if(i%columns===0){const text=document.createElementNS(svg.namespaceURI,'text');text.setAttribute('x','0');text.setAttribute('y',String(y+14));text.textContent=t.start.toString(16).toUpperCase().padStart(6,'0');svg.append(text);}
    const cell=document.createElementNS(svg.namespaceURI,'g');cell.dataset.tile=String(i);cell.dataset.start=String(t.start);cell.setAttribute('role','gridcell');cell.tabIndex=i===selected?0:-1;
    cell.setAttribute('aria-label',`${member}, ${hex(t.start)} to ${hex(t.end)} exclusive; `+Object.keys(colors).map(k=>`${labels[k]} ${t.bytes[k]} bytes`).join('; '));
    cell.setAttribute('aria-selected',String(i===selected));cell.classList.add('tile');if(i===selected)cell.classList.add('selected');if(!matches(t))cell.classList.add('muted-tile');
    let cursor=y;for(const [k,color]of Object.entries(colors)){const h=edge*t.bytes[k]/(t.end-t.start);if(h){const rect=document.createElementNS(svg.namespaceURI,'rect');for(const [a,v]of Object.entries({x,y:cursor,width:edge,height:h,fill:color}))rect.setAttribute(a,String(v));cell.append(rect);cursor+=h;}}
    if(t.bytes.unclassified){const marker=document.createElementNS(svg.namespaceURI,'path');marker.setAttribute('d',`M${x},${y}h${columns===6?7:4}v${columns===6?7:4}z`);marker.setAttribute('fill','#21252d');marker.setAttribute('stroke','#fff');marker.setAttribute('stroke-width','.6');cell.append(marker);}
    const border=document.createElementNS(svg.namespaceURI,'rect');for(const [a,v]of Object.entries({x,y,width:edge,height:edge}))border.setAttribute(a,String(v));border.classList.add('tile-outline');cell.append(border);
    const title=document.createElementNS(svg.namespaceURI,'title');title.textContent=cell.getAttribute('aria-label');cell.append(title);
    cell.addEventListener('mouseenter',()=>inspectTile(i,false));cell.addEventListener('focus',()=>inspectTile(i,false));cell.addEventListener('click',()=>inspectTile(i,true));
    cell.addEventListener('keydown',(event)=>{let next=i;const moves={ArrowRight:1,ArrowLeft:-1,ArrowDown:columns,ArrowUp:-columns};if(event.key in moves)next=Math.max(0,Math.min(tiles.length-1,i+moves[event.key]));else if(event.key==='Home')next=0;else if(event.key==='End')next=tiles.length-1;else if(event.key==='Enter'||event.key===' '){event.preventDefault();inspectTile(i,true);return;}else return;event.preventDefault();$('grid').querySelector(`[data-tile="${next}"]`).focus();});
    svg.append(cell);
  });$('grid').replaceChildren(svg);
}
function renderGroups(){
  const query=$('search').value.trim().toLowerCase();const container=$('groups');container.replaceChildren();
  for(const g of [{id:null,name:'All source',description:'All canonical owners; no subsystem claim.'},{id:'unassigned',name:'Unassigned',description:'Not assigned to this partial curated index.'},...index.groups]){
    const names=index.entries.filter(e=>e.groups.includes(g.id)).map(e=>e.name).join(' ');
    if(query&&!(g.name+' '+g.description+' '+names).toLowerCase().includes(query))continue;
    const button=node('button',g.name);button.setAttribute('aria-pressed',String(group===g.id));button.append(node('small',g.description));button.addEventListener('click',()=>selectGroup(g.id));container.append(button);
  }
}
function selectGroup(id){group=id;renderGroups();let entry=index.entries.find(e=>e.groups.includes(id)&&e.line_mapping.locations.length)||index.entries.find(e=>e.groups.includes(id));if(entry){member=entry.member;selected=report.decoded[member].tiles.findIndex(t=>t.start<=entry.start&&entry.start<t.end);$('member').value=member;}else if(id==='unassigned'){selected=Math.max(0,report.decoded[member].tiles.findIndex(t=>!tileEntries(t).some(e=>e.groups.length)));}drawGrid();inspectTile(Math.max(0,selected),!!entry);}
function inspectTile(i,activate){
  const tile=report.decoded[member].tiles[i];selected=i;$('selection-status').textContent=`${member} · ${hex(tile.start)}–${hex(tile.end)} exclusive · ${tile.end-tile.start} bytes`;
  $('grid').querySelectorAll('.tile').forEach(e=>{const chosen=Number(e.dataset.tile)===i;e.classList.toggle('selected',chosen);e.setAttribute('aria-selected',String(chosen));e.tabIndex=chosen?0:-1;});
  const panel=$('details');panel.replaceChildren(node('h3',`${hex(tile.start)}–${hex(tile.end)}`));const dl=node('dl');for(const k of Object.keys(colors)){dl.append(node('dt',labels[k]),node('dd',`${tile.bytes[k]} B`));}panel.append(dl);
  const entries=tileEntries(tile);if(!entries.length)panel.append(node('p','No curated source association for this tile. This does not imply dead or unknown code.','muted'));
  for(const e of entries){const item=node('div',undefined,'entry');item.append(node('strong',e.name),node('code',`${hex(e.start)}–${hex(e.end)} · ${e.member}`),node('div',e.evidence_state.replaceAll('_',' '),'badge'),node('p',e.scope));if(e.groups.length>1)item.append(node('p','Shared across: '+e.groups.map(id=>index.groups.find(g=>g.id===id).name).join(', ')+'; counted once.','muted'));
    if(e.line_mapping.locations.length){const button=node('button','View checked source anchor');button.addEventListener('click',()=>openSource(e));item.append(button);}else{item.append(node('p',e.line_mapping.reason,'muted'),link('Pinned listing download',index.listings[e.member].raw_url));}panel.append(item);}
  if(group&&group!=='unassigned'){const g=index.groups.find(g=>g.id===group);if(g){panel.append(node('h3','Remaining bounds'));const ul=node('ul');g.gaps.forEach(gap=>ul.append(node('li',gap)));panel.append(ul);g.evidence.forEach(path=>panel.append(link('Evidence note',evidenceURL(path)),node('span',' ')));}}
  updateShare();if(activate){const entry=entries.find(e=>e.line_mapping.locations.length);if(entry)openSource(entry);else{sourceToken++;$('source-lines').replaceChildren();$('source-heading').textContent='Source window';$('source-status').textContent='No exact file-line mapping was retained for this selection. Byte ranges remain exact; native row IDs and next labels are not file-line extents.';$('source-links').replaceChildren(link('Download pinned '+member+' listing',index.listings[member].raw_url));}}
}
async function loadSource(owner){
  if(!sourceCache.has(owner))sourceCache.set(owner,(async()=>{const binding=index.listings[owner];const url=new URL(binding.raw_url);if(url.protocol!=='https:'||url.hostname!=='raw.githubusercontent.com'||!url.pathname.startsWith(`/rmtew/amiga-reversing-targets/${index.listing_commit}/`))throw Error('Untrusted source route');const response=await fetch(url,{credentials:'omit'});if(!response.ok)throw Error(`Source HTTP ${response.status}`);const bytes=await response.arrayBuffer();if(bytes.byteLength!==binding.bytes||await sha(bytes)!==binding.sha256)throw Error('Source hash mismatch: source window refused');const lines=new TextDecoder('utf-8',{fatal:true}).decode(bytes).replaceAll('\r\n','\n').split('\n');if(lines.at(-1)==='')lines.pop();if(lines.length!==binding.lines)throw Error('Pinned line count differs');return lines;})());
  return sourceCache.get(owner);
}
async function loadWindow(entry){
  const binding=index.listings[entry.member],anchor=entry.line_mapping.locations[0],excerpt=anchor.excerpt;
  if(!excerpt)return{lines:await loadSource(entry.member),start:1,excerpt:false,sha:binding.sha256};
  if(!/^source-windows\/[a-z0-9-]+\.json$/.test(excerpt.path))throw Error('Untrusted source window route');
  const key=excerpt.path+':'+excerpt.sha256;
  if(!sourceCache.has(key))sourceCache.set(key,(async()=>{const response=await fetch('../reports/'+excerpt.path,{credentials:'omit'});if(!response.ok)throw Error('Source window HTTP '+response.status);const bytes=await response.arrayBuffer();if(bytes.byteLength!==excerpt.size||await sha(bytes)!==excerpt.sha256)throw Error('Source window hash mismatch: display refused');const data=JSON.parse(new TextDecoder('utf-8',{fatal:true}).decode(bytes));if(data.schema!=='reconstruction-source-window/v1'||data.file!==binding.file||data.listing_commit!==index.listing_commit||data.listing_sha256!==binding.sha256||!Number.isInteger(data.line_start)||data.line_start<1||data.line_end_exclusive>binding.lines+1||data.line_end_exclusive-data.line_start!==data.lines.length||data.lines.length>61||!data.lines.every(line=>typeof line==='string'))throw Error('Source window identity differs');return{lines:data.lines,start:data.line_start,excerpt:true,sha:excerpt.sha256};})().catch(error=>{sourceCache.delete(key);throw error;}));
  return sourceCache.get(key);
}
async function openSource(entry){
  const token=++sourceToken,binding=index.listings[entry.member],anchor=entry.line_mapping.locations[0];$('source-heading').textContent=`Source · ${entry.name}`;$('source-status').textContent='Fetching immutable public listing and verifying SHA-256…';$('source-lines').replaceChildren();$('source-links').replaceChildren(link('Commit-pinned Raw listing',binding.raw_url));
  try{const loaded=await loadWindow(entry),lines=loaded.lines;if(token!==sourceToken)return;if(lines[anchor.line_start-loaded.start]!==entry.name+':')throw Error('Checked label anchor differs');const start=Math.max(loaded.start,anchor.line_start-8),end=Math.min(loaded.start+lines.length-1,start+60),fragment=document.createDocumentFragment();for(let number=start;number<=end;number++){const row=node('div',undefined,'code-row'+(number===anchor.line_start?' anchor':''));row.dataset.line=String(number);const lineNo=node('span',String(number),'line-no');lineNo.setAttribute('aria-hidden','true');const code=node('code',lines[number-loaded.start]);row.append(lineNo,code);row.setAttribute('aria-label',`Line ${number}: ${lines[number-loaded.start]}`);fragment.append(row);}$('source-lines').replaceChildren(fragment);$('source-status').textContent=`${loaded.excerpt?'Excerpt SHA-256 verified':'Full listing SHA-256 verified'} ${loaded.sha} · full listing fingerprint ${binding.sha256} · ${index.listing_commit.slice(0,8)} · exact entry-label line ${anchor.line_start}. Other displayed lines are context, not a byte-mapped routine extent.`;const back=node('button','Back to selected tile');back.addEventListener('click',()=>{$('grid').querySelector(`[data-tile="${selected}"]`).focus();$('grid').querySelector(`[data-tile="${selected}"]`).scrollIntoView({block:'center'});});$('source-links').append(node('span',' '),back);$('source-window').scrollIntoView({block:'start'});
  }catch(e){if(token===sourceToken)$('source-status').textContent='Source window unavailable: '+e.message;}
}
async function start(){
  const [r,i]=await Promise.all([fetch('../reports/summary.json',{credentials:'omit'}),fetch('../reports/source-index.json',{credentials:'omit'})]);if(!r.ok||!i.ok)throw Error('Report or source index could not load');const bytes=await r.arrayBuffer();index=await i.json();if(index.schema!=='reconstruction-source-index/v1'||await sha(bytes)!==index.report_sha256)throw Error('Report/index identity mismatch');report=JSON.parse(new TextDecoder().decode(bytes));if(index.revision!==report.revision||index.unique_owner_bytes!==report.unique_owner_bytes)throw Error('Revision or owner count mismatch');
  const params=new URLSearchParams(location.search);if(params.has('member')&&report.decoded[params.get('member')])member=params.get('member');const address=params.get('address');if(address&&/^[0-9a-f]+$/i.test(address)){const value=parseInt(address,16);if(value<report.decoded[member].size)selected=Math.floor(value/1024);}if(params.has('group')&&[...index.groups.map(g=>g.id),'unassigned'].includes(params.get('group')))group=params.get('group');
  $('identity').textContent=`Facts ${report.revision.slice(0,12)} · listing ${index.listing_commit.slice(0,8)} · ${index.entries.length} filtered source entries. Release byte proof is separate from runtime behavior.`;$('owner-total').textContent=`${report.unique_owner_bytes.toLocaleString()} canonical owner bytes; aliases excluded`;
  for(const owner of ['main','boot','music-5']){$('member').append(new Option(`${owner} · ${report.decoded[owner].size.toLocaleString()} B`,owner));}$('member').value=member;$('member').addEventListener('change',()=>{member=$('member').value;selected=0;drawGrid();inspectTile(0,true);});
  $('search').addEventListener('input',renderGroups);$('go').addEventListener('click',()=>{const text=$('address').value.trim().replace(/^\$|^0x/i,'');if(!/^[0-9a-f]+$/i.test(text)){error('Enter a hexadecimal member offset.');return;}const n=parseInt(text,16);if(n>=report.decoded[member].size){error('Offset is outside the canonical member.');return;}$('error').hidden=true;inspectTile(Math.floor(n/1024),true);$('grid').querySelector(`[data-tile="${selected}"]`).scrollIntoView({block:'center'});});$('address').addEventListener('keydown',e=>{if(e.key==='Enter')$('go').click();});
  for(const alias of index.aliases){const button=node('button',`${alias.id} ↳ ${alias.owner} + ${hex(alias.owner_offset)}`);button.addEventListener('click',()=>{member=alias.owner;$('member').value=member;group=null;selected=Math.floor(alias.owner_offset/1024);renderGroups();drawGrid();inspectTile(selected,true);$('selection-status').textContent+=` · ${alias.id} is a shared view, not additional owner bytes`;});$('aliases').append(button);}
  $('report-link').href=`https://github.com/rmtew/amiga-reversing-targets/blob/${index.listing_commit}/foft-sps0613/README.md`;$('proof-link').href=evidenceURL('docs/validation/foft-system-detail-panel.json');renderGroups();drawGrid();inspectTile(selected,false);let width=innerWidth;addEventListener('resize',()=>{if((width<=600)!==(innerWidth<=600)){width=innerWidth;drawGrid();inspectTile(selected,false);}});document.body.dataset.ready='true';
}
start().catch(e=>error(e.message));
