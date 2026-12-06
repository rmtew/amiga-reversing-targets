# F.O.F.T. SPS 0613 reconstruction map

Analysis: [a68d4551](https://github.com/rmtew/amiga-reversing2/commit/a68d4551e560a0718aea3c0d7b903dca6a27086a). Facts revision `c94190f57b2b671d8bdb007386d20ce9c362326d299a06dbbae0b2f04ed8b134`.

This is a static evidence map, not a completion percentage. Byte-identical reconstruction, supported layouts, and runtime witnesses are different claims.

## Disk, members and assets

| Member | Stored bytes | Canonical owner / offset | Counting |
|---|---:|---|---|
| main | 489472 | main + `$0` | independent owner |
| boot | 4000 | boot + `$0` | independent owner |
| music-5 | 29578 | music-5 + `$0` | independent owner |
| music-9 | 50000 | main + `$57800` | shared view; excluded from sum |

Original game-disc: 995846 encoded bytes, SHA-256 `da33fc1e068d73078094fc4cb6f72ab69a9c2f30f4094b8321033aedb6237b93`.

| Physical placement | Member | Assembly owner | Bytes | Physical spans |
|---|---|---|---:|---:|
| 1 | main | main | 489472 | 82 |
| 2 | music-9 | main | 50000 | 9 |
| 3 | boot | boot | 4000 | 1 |
| 4 | music-5 | music-5 | 29578 | 5 |

Unique decoded owner bytes: **523050**. The physical IPF is a different encoded domain; no percentage uses that denominator.
**37 unchanged required INCBIN assets**. Exact paths, hashes, ranges and placements: [summary JSON](reports/summary.json).

Music-9 is a 50,000-byte view at main source `$57800`; it has no independent build/heatmap and is not counted twice. Only members evidenced by this disk manifest are listed.

## Offset-aligned maps

Legend: gray = unclassified; blue = recognized with semantic completeness unmeasured; teal = supported typed record layout; amber = intentional packaged asset. Tiles show stacked byte shares, not a threshold-selected winning color. A corner marker locates every tile with unclassified bytes, including tiny shares. SVGs support light/dark backgrounds and exact tile tooltips.

| Member | Unclassified | Recognized | Record layout | Assets |
|---|---:|---:|---:|---:|
| boot | 763 | 1472 | 1765 | 0 |
| main | 2838 | 268588 | 62351 | 155695 |
| music-5 | 623 | 2929 | 2660 | 23366 |

[Accessible complete ranges and no-inbound lists](reports/ranges.md). Recognized code is never promoted to supported structure merely by renaming a label. Unresolved control flow is recorded separately; no-inbound does not mean dead.

### boot

![boot source evidence heatmap](reports/boot.svg)

Unclassified tiles: [00000000 (226 B)](reports/ranges.md#boot-tile-00000000), [00000400 (530 B)](reports/ranges.md#boot-tile-00000400), [00000800 (7 B)](reports/ranges.md#boot-tile-00000800).

### main

![main source evidence heatmap](reports/main.svg)

Unclassified tiles: [0000C800 (2 B)](reports/ranges.md#main-tile-0000c800), [0000FC00 (12 B)](reports/ranges.md#main-tile-0000fc00), [00010400 (8 B)](reports/ranges.md#main-tile-00010400), [00011400 (22 B)](reports/ranges.md#main-tile-00011400), [00014800 (2 B)](reports/ranges.md#main-tile-00014800), [0001A800 (38 B)](reports/ranges.md#main-tile-0001a800), [0001AC00 (36 B)](reports/ranges.md#main-tile-0001ac00), [0001B800 (580 B)](reports/ranges.md#main-tile-0001b800), [0001BC00 (580 B)](reports/ranges.md#main-tile-0001bc00), [0001D800 (44 B)](reports/ranges.md#main-tile-0001d800), [0001E400 (14 B)](reports/ranges.md#main-tile-0001e400), [0001E800 (8 B)](reports/ranges.md#main-tile-0001e800), [0001EC00 (258 B)](reports/ranges.md#main-tile-0001ec00), [0001F000 (4 B)](reports/ranges.md#main-tile-0001f000), [0001F400 (108 B)](reports/ranges.md#main-tile-0001f400), [00029000 (14 B)](reports/ranges.md#main-tile-00029000), [0002B000 (342 B)](reports/ranges.md#main-tile-0002b000), [0002D000 (2 B)](reports/ranges.md#main-tile-0002d000), [0002D400 (8 B)](reports/ranges.md#main-tile-0002d400), [0002DC00 (2 B)](reports/ranges.md#main-tile-0002dc00), [0002EC00 (2 B)](reports/ranges.md#main-tile-0002ec00), [0002F800 (32 B)](reports/ranges.md#main-tile-0002f800), [0002FC00 (2 B)](reports/ranges.md#main-tile-0002fc00), [00031000 (50 B)](reports/ranges.md#main-tile-00031000), [00031400 (22 B)](reports/ranges.md#main-tile-00031400), [00031C00 (1 B)](reports/ranges.md#main-tile-00031c00), [00032000 (2 B)](reports/ranges.md#main-tile-00032000), [00032400 (2 B)](reports/ranges.md#main-tile-00032400), [00032C00 (90 B)](reports/ranges.md#main-tile-00032c00), [00033000 (1 B)](reports/ranges.md#main-tile-00033000), [00033400 (2 B)](reports/ranges.md#main-tile-00033400), [00033800 (46 B)](reports/ranges.md#main-tile-00033800), [00033C00 (10 B)](reports/ranges.md#main-tile-00033c00), [00034000 (1 B)](reports/ranges.md#main-tile-00034000), [00034400 (2 B)](reports/ranges.md#main-tile-00034400), [00034C00 (19 B)](reports/ranges.md#main-tile-00034c00), [00035000 (4 B)](reports/ranges.md#main-tile-00035000), [00036000 (2 B)](reports/ranges.md#main-tile-00036000), [00036400 (12 B)](reports/ranges.md#main-tile-00036400), [00037000 (2 B)](reports/ranges.md#main-tile-00037000), [00037400 (8 B)](reports/ranges.md#main-tile-00037400), [0003A800 (68 B)](reports/ranges.md#main-tile-0003a800), [0003AC00 (3 B)](reports/ranges.md#main-tile-0003ac00), [0003C800 (2 B)](reports/ranges.md#main-tile-0003c800), [0003CC00 (3 B)](reports/ranges.md#main-tile-0003cc00), [0003EC00 (4 B)](reports/ranges.md#main-tile-0003ec00), [0003F800 (2 B)](reports/ranges.md#main-tile-0003f800), [00046000 (66 B)](reports/ranges.md#main-tile-00046000), [00046400 (2 B)](reports/ranges.md#main-tile-00046400), [00048C00 (4 B)](reports/ranges.md#main-tile-00048c00), [00049000 (10 B)](reports/ranges.md#main-tile-00049000), [0004D800 (2 B)](reports/ranges.md#main-tile-0004d800), [0004DC00 (28 B)](reports/ranges.md#main-tile-0004dc00), [0004E800 (16 B)](reports/ranges.md#main-tile-0004e800), [00057800 (4 B)](reports/ranges.md#main-tile-00057800), [00057C00 (2 B)](reports/ranges.md#main-tile-00057c00), [00058000 (68 B)](reports/ranges.md#main-tile-00058000), [00058400 (146 B)](reports/ranges.md#main-tile-00058400), [00058800 (12 B)](reports/ranges.md#main-tile-00058800).

### music-5

![music-5 source evidence heatmap](reports/music-5.svg)

Unclassified tiles: [00000000 (6 B)](reports/ranges.md#music-5-tile-00000000), [00000C00 (74 B)](reports/ranges.md#music-5-tile-00000c00), [00001000 (1 B)](reports/ranges.md#music-5-tile-00001000), [00001400 (160 B)](reports/ranges.md#music-5-tile-00001400), [00003400 (378 B)](reports/ranges.md#music-5-tile-00003400), [00006000 (2 B)](reports/ranges.md#music-5-tile-00006000), [00007000 (2 B)](reports/ranges.md#music-5-tile-00007000).

## Publication history and comparison

![Publication history](reports/history.svg)

History links only comparable payload/analyzer/metric identities; breaks are retained explicitly.

The previous report matches the pinned pre-edit revision; comparable counts are preserved in summary JSON.

## Verification

Independent native/vasm, five disk placements and exact IPF reconstruction: receipt `9f6f914236215a6405ab284b794e5efaca9e324b823b31039f83a5d80e3ce2ae`. No emulator run is implied. See [provenance](../PROVENANCE.md) and the [analysis receipt](https://github.com/rmtew/amiga-reversing2/blob/a68d4551e560a0718aea3c0d7b903dca6a27086a/docs/validation/foft-music5-playback-effects.json).

## Native publication counts

| Member | Unclassified ranges | Unclassified bytes | Blocks with no recorded inbound | Generic labels |
|---|---:|---:|---:|---:|
| boot | 3 | 763 | 0 | 1 |
| main | 141 | 2838 | 16 | 1084 |
| music-5 | 12 | 623 | 4 | 1 |

Primitive-only versus semantically complete data is not an exported native measure. The maps' record-layout subset is narrower and does not turn the other data into proven primitive-only semantics.

The history chart uses one fixed Main-owner scale and cumulative boundary lines over the exact disjoint Unclassified / Recognized / Record layout / Assets partition in each matched committed export. Missing or mismatched partitions stay unavailable, rather than being estimated from overlapping raw measures. Layout extents can include unnamed gaps; field-level semantic and reviewed-source byte coverage are unavailable. Classified = owner payload minus native unknown, including the layout and asset subsets; raw totals are not added together. When bound, UTC export commit times supply elapsed spacing and pending times stay unplaced until a later normal publication; otherwise the axis labels its date/order fallback. Identity breaks remain gaps.

| Publication / date | Unclassified B | Classified B | Record-layout B | Asset B | Comparison |
|---|---:|---:|---:|---:|---|
| [7ee5fd8f](https://github.com/rmtew/amiga-reversing2/commit/7ee5fd8fc10d95756a271d97aa98100db6f9739b) / date unavailable; export [3876bbc5](https://github.com/rmtew/amiga-reversing-targets/commit/3876bbc5b90869942efa90a8a6e112163a07ed62) 2026-12-05T00:05:10Z | 14074 | 475398 | 43862 | 155695 | first retained point |
| [584181d7](https://github.com/rmtew/amiga-reversing2/commit/584181d7a47b44ab0f7267a2e7b521e095efed55) / 2026-12-05; export [aab23f7b](https://github.com/rmtew/amiga-reversing-targets/commit/aab23f7b66781e4eb12661c87369e8c1839b001d) 2026-12-05T01:04:05Z | 13890 | 475582 | 44054 | 155695 | changed identity: analysis_implementation_sha256 |
| [2937da49](https://github.com/rmtew/amiga-reversing2/commit/2937da49dbb03ec27e1824fd3584bfa7eaef6400) / 2026-12-05; export [04215676](https://github.com/rmtew/amiga-reversing-targets/commit/042156768429f406b6bbe428ceb3cd3c260ea2dd) 2026-12-05T03:02:31Z | 13890 | 475582 | 44150 | 155695 | changed identity: analysis_implementation_sha256 |
| [05998646](https://github.com/rmtew/amiga-reversing2/commit/059986467fe6f326dd4ec347abcc1d053408f75b) / 2026-12-05; export [1d522f1b](https://github.com/rmtew/amiga-reversing-targets/commit/1d522f1bb81775c24a3a93b78a1f00939d13c7c6) 2026-12-05T04:04:15Z | 13810 | 475662 | 44294 | 155695 | comparable |
| [15254871](https://github.com/rmtew/amiga-reversing2/commit/1525487172dda10bde7ecad9abcc6b1854084677) / 2026-12-05; export [f77c146f](https://github.com/rmtew/amiga-reversing-targets/commit/f77c146f696e095b529f570dd26342030c70cc0d) 2026-12-05T05:01:51Z | 12914 | 476558 | 45190 | 155695 | changed identity: analysis_implementation_sha256 |
| [609a16ac](https://github.com/rmtew/amiga-reversing2/commit/609a16ac87a175d826a35a353c7cba1e8e6c50b2) / 2026-12-05; export [c6a16b70](https://github.com/rmtew/amiga-reversing-targets/commit/c6a16b70b8bf3476cef181b4f6ebfb01c74c50b2) 2026-12-05T05:52:27Z | 12384 | 477088 | 45720 | 155695 | comparable |
| [2cd6032f](https://github.com/rmtew/amiga-reversing2/commit/2cd6032f6caad2945a70e2bf30a4453e38ac420f) / 2026-12-05; export [56ac4a53](https://github.com/rmtew/amiga-reversing-targets/commit/56ac4a538b8fcfb00ee99ef42b4176b23f91f81f) 2026-12-05T06:35:14Z | 10504 | 478968 | 46288 | 155695 | comparable |
| [6e35d274](https://github.com/rmtew/amiga-reversing2/commit/6e35d27426edf24ee88235196b6ba3c9f61a2292) / 2026-12-05; export [e49d11f8](https://github.com/rmtew/amiga-reversing-targets/commit/e49d11f8b9957f40ff5097000c52849ac6e479bc) 2026-12-05T08:11:12Z | 4891 | 484581 | 51904 | 155695 | changed identity: backend_sha256; changed identity: analysis_implementation_sha256 |
| [1b348fa6](https://github.com/rmtew/amiga-reversing2/commit/1b348fa6d859968272441e5100b299fafb7f86f6) / 2026-12-05; export [f1635e63](https://github.com/rmtew/amiga-reversing-targets/commit/f1635e63ebd102dd8769fb229d1e1b470358ea85) 2026-12-05T09:19:07Z | 4549 | 484923 | 52080 | 155695 | changed identity: analysis_implementation_sha256 |
| [d79eefdb](https://github.com/rmtew/amiga-reversing2/commit/d79eefdb45ec768a5f32e83802a2ce025086eff3) / 2026-12-05; export [02232842](https://github.com/rmtew/amiga-reversing-targets/commit/0223284283056bacdafcd8f8a3de0d45a86371d3) 2026-12-05T10:21:47Z | 4549 | 484923 | 52080 | 155695 | comparable |
| [d79eefdb](https://github.com/rmtew/amiga-reversing2/commit/d79eefdb45ec768a5f32e83802a2ce025086eff3) / 2026-12-05; export [693c1621](https://github.com/rmtew/amiga-reversing-targets/commit/693c1621c1a7687fa8c86f12e6fa92266192a3ff) 2026-12-05T11:35:07Z | 4273 | 485199 | 52520 | 155695 | comparable |
| [648594aa](https://github.com/rmtew/amiga-reversing2/commit/648594aaf48e0076118c110b97d43ab1df9c5684) / 2026-12-05; export [cf342078](https://github.com/rmtew/amiga-reversing-targets/commit/cf342078e8dfe8bd323ef6a395a2cd36aecba788) 2026-12-05T12:14:27Z | 4211 | 485261 | 52616 | 155695 | comparable |
| [e7018381](https://github.com/rmtew/amiga-reversing2/commit/e70183812a6c39cfc0e067973c73749f14a65b67) / 2026-12-05; export [391ac40d](https://github.com/rmtew/amiga-reversing-targets/commit/391ac40dc969f9d83c87b46ecdfd4ab17b26ef84) 2026-12-05T13:11:19Z | 4149 | 485323 | 53492 | 155695 | comparable |
| [4356b1e1](https://github.com/rmtew/amiga-reversing2/commit/4356b1e17557afbebb097e1d52d07ec6be126a82) / 2026-12-05; export [137db21f](https://github.com/rmtew/amiga-reversing-targets/commit/137db21f305fe9a7c6982137d009b8ee598d2e77) 2026-12-05T14:06:23Z | 3702 | 485770 | 53944 | 155695 | comparable |
| [2f9fb4dd](https://github.com/rmtew/amiga-reversing2/commit/2f9fb4ddce8a59936dac53a747ac90924447e04d) / 2026-12-05; export [f4c1fa15](https://github.com/rmtew/amiga-reversing-targets/commit/f4c1fa15ae932cc34a65c11f1c6385ccf171989f) 2026-12-05T15:03:22Z | 3600 | 485872 | 54048 | 155695 | comparable |
| [fc05685d](https://github.com/rmtew/amiga-reversing2/commit/fc05685dd753d537bde26392bbef10f6b4e706af) / 2026-12-05; export [de989df1](https://github.com/rmtew/amiga-reversing-targets/commit/de989df1d9deeccd6a7f06b39cff15fd8ec1eafc) 2026-12-05T16:11:53Z | 3600 | 485872 | 54446 | 155695 | comparable |
| [418cadac](https://github.com/rmtew/amiga-reversing2/commit/418cadac665459cb514fc0630d96244ae1825c16) / 2026-12-05; export [4404e879](https://github.com/rmtew/amiga-reversing-targets/commit/4404e8799743636574b0a5168c240b7020533f36) 2026-12-05T17:20:56Z | 3582 | 485890 | 54492 | 155695 | comparable |
| [f65114b8](https://github.com/rmtew/amiga-reversing2/commit/f65114b89a0eafae2170e3d91307aff368528cf5) / 2026-12-05; export [cb21861b](https://github.com/rmtew/amiga-reversing-targets/commit/cb21861ba1fc99feed74c44761df9f8f8e7bf161) 2026-12-05T18:19:46Z | 3552 | 485920 | 54534 | 155695 | comparable |
| [ca93f9cd](https://github.com/rmtew/amiga-reversing2/commit/ca93f9cdb126758a468f102da360242483da88c9) / 2026-12-05; export [2706e3aa](https://github.com/rmtew/amiga-reversing-targets/commit/2706e3aacfec596cfa10cb8946774604e8d0344b) 2026-12-05T19:09:49Z | 3471 | 486001 | 55182 | 155695 | comparable |
| [e7e0d4d5](https://github.com/rmtew/amiga-reversing2/commit/e7e0d4d56224d520a74e4c58d43bcbfd0eb0edf5) / 2026-12-05; export [c1315313](https://github.com/rmtew/amiga-reversing-targets/commit/c1315313842edffcf2ddb7033f531398c41f619a) 2026-12-05T20:12:50Z | 3296 | 486176 | 58002 | 155695 | comparable |
| [660c0e44](https://github.com/rmtew/amiga-reversing2/commit/660c0e4446761d52f0b65458b12bca472f970d9f) / 2026-12-05; export [a14cd4ab](https://github.com/rmtew/amiga-reversing-targets/commit/a14cd4abc589abfc38b9057ccb861af29824d93a) 2026-12-05T21:36:17Z | 3296 | 486176 | 58018 | 155695 | changed identity: backend_sha256; changed identity: analysis_implementation_sha256 |
| [98d6734b](https://github.com/rmtew/amiga-reversing2/commit/98d6734be0eae837db15c137af960f9d3f0901f5) / 2026-12-05; export [e9c008a7](https://github.com/rmtew/amiga-reversing-targets/commit/e9c008a7090e915e9ccfeea192b268b83f6d56cb) 2026-12-05T22:26:24Z | 3294 | 486178 | 58104 | 155695 | comparable |
| [71fc8fd6](https://github.com/rmtew/amiga-reversing2/commit/71fc8fd6bc1cfa2d5daa83f1551fb29297018aee) / 2026-12-05; export [7fac5fc9](https://github.com/rmtew/amiga-reversing-targets/commit/7fac5fc9b323f8070126515d7a16fd37edb32f0d) 2026-12-05T23:35:57Z | 3294 | 486178 | 58114 | 155695 | comparable |
| [5f10f700](https://github.com/rmtew/amiga-reversing2/commit/5f10f700d364f07a51574e33d007e8c41a3b0d6e) / 2026-12-06; export [f96f4c85](https://github.com/rmtew/amiga-reversing-targets/commit/f96f4c856d008c3ce26c6748c5fd2c5c3de12a32) 2026-12-06T00:31:33Z | 3294 | 486178 | 59665 | 155695 | comparable |
| [3830e073](https://github.com/rmtew/amiga-reversing2/commit/3830e07395cbdf5761244cacd04f58e112b89535) / 2026-12-06; export [06a979e6](https://github.com/rmtew/amiga-reversing-targets/commit/06a979e65387a34f9f97b31b07ed74c5b89c78c4) 2026-12-06T01:38:45Z | 3294 | 486178 | 59679 | 155695 | comparable |
| [9066370e](https://github.com/rmtew/amiga-reversing2/commit/9066370e567a5c51920cc3f8462134ff8edfd566) / 2026-12-06; export [aaf1db84](https://github.com/rmtew/amiga-reversing-targets/commit/aaf1db84de3ac2ad4f4bf106cc1515c7562c4554) 2026-12-06T02:37:59Z | 3294 | 486178 | 59793 | 155695 | comparable |
| [d9c11403](https://github.com/rmtew/amiga-reversing2/commit/d9c114035f3dcdc747a1239ebc93cc6d0edd7c26) / 2026-12-06; export [d2723649](https://github.com/rmtew/amiga-reversing-targets/commit/d27236490724742d2f62bf11fabe16ae62348da2) 2026-12-06T03:21:13Z | 3294 | 486178 | 60121 | 155695 | comparable |
| [9415f8fb](https://github.com/rmtew/amiga-reversing2/commit/9415f8fbbad4bef2e487ea17123194abe29c7202) / 2026-12-06; export [9aacd243](https://github.com/rmtew/amiga-reversing-targets/commit/9aacd243ff3821cce8d4851edee6056da29f3bf3) 2026-12-06T04:25:41Z | 3294 | 486178 | 60145 | 155695 | comparable |
| [ea3feaa2](https://github.com/rmtew/amiga-reversing2/commit/ea3feaa28d5d877d0521ca789c2471ebeedbcf9a) / 2026-12-06; export [f7a2f9c9](https://github.com/rmtew/amiga-reversing-targets/commit/f7a2f9c91efbe3d25d103ebda59b34d6b9a73bf1) 2026-12-06T05:18:06Z | 3273 | 486199 | 60207 | 155695 | comparable |
| [d65ff8eb](https://github.com/rmtew/amiga-reversing2/commit/d65ff8eb574f31525ca332a96716f9cbde20fcb4) / 2026-12-06; export [e9d35458](https://github.com/rmtew/amiga-reversing-targets/commit/e9d354586b2867ac798ef597ae14b727ae76e641) 2026-12-06T06:21:59Z | 3273 | 486199 | 60283 | 155695 | comparable |
| [56d0925e](https://github.com/rmtew/amiga-reversing2/commit/56d0925e3d80c676bd0a4ecd1e8ae46d77637635) / 2026-12-06; export [25ff080f](https://github.com/rmtew/amiga-reversing-targets/commit/25ff080fda6370980e945f4faeaec4178aa9d4ba) 2026-12-06T07:32:42Z | 3179 | 486293 | 60663 | 155695 | comparable |
| [5c9c607b](https://github.com/rmtew/amiga-reversing2/commit/5c9c607b670ba1f26fe29ae81454587be810c740) / 2026-12-06; export [0a698ce3](https://github.com/rmtew/amiga-reversing-targets/commit/0a698ce3df633fa55015945633c40d546e0f53fe) 2026-12-06T08:50:22Z | 3110 | 486362 | 60855 | 155695 | comparable |
| [fa88af2a](https://github.com/rmtew/amiga-reversing2/commit/fa88af2aa1811a197d9e561e6e2700304a2e0b1e) / 2026-12-06; export [d514f789](https://github.com/rmtew/amiga-reversing-targets/commit/d514f78998dc2984466071d16cf9cf60165968fe) 2026-12-06T09:40:42Z | 3072 | 486400 | 61071 | 155695 | comparable |
| [883615b6](https://github.com/rmtew/amiga-reversing2/commit/883615b63e70317be99e6ba604762d06aa0ad1be) / 2026-12-06; export [eef707f6](https://github.com/rmtew/amiga-reversing-targets/commit/eef707f62db63df859361984a3ce8878307f0d94) 2026-12-06T10:44:20Z | 3060 | 486412 | 61175 | 155695 | comparable |
| [8667ec25](https://github.com/rmtew/amiga-reversing2/commit/8667ec25e268a838f26a882947f3a4a9729dfbf7) / 2026-12-06; export [04eb41a6](https://github.com/rmtew/amiga-reversing-targets/commit/04eb41a66911a63d5181c6426814aca14a6d8f0b) 2026-12-06T11:54:46Z | 3052 | 486420 | 61217 | 155695 | comparable |
| [b489cc02](https://github.com/rmtew/amiga-reversing2/commit/b489cc0238e7ab6e0c983260c35f530fdc44a902) / 2026-12-06; export [a61c0b24](https://github.com/rmtew/amiga-reversing-targets/commit/a61c0b24a7a8dce16b1a0dfd782b71896eec0a63) 2026-12-06T12:45:53Z | 3030 | 486442 | 61493 | 155695 | comparable |
| [90063284](https://github.com/rmtew/amiga-reversing2/commit/90063284493a7548a1bf8994dd4737eb61c0e30a) / 2026-12-06; export [a972cb59](https://github.com/rmtew/amiga-reversing-targets/commit/a972cb59c9b6b1c8614c431fa1f6fa62c09ec72a) 2026-12-06T13:39:48Z | 3028 | 486444 | 62025 | 155695 | comparable |
| [5c8d3fd0](https://github.com/rmtew/amiga-reversing2/commit/5c8d3fd05bda69e77c7f24f63a541d0c1068a50c) / 2026-12-06; export [85ae3a64](https://github.com/rmtew/amiga-reversing-targets/commit/85ae3a64e83e7d590009b6af43b9c7342592e348) 2026-12-06T14:47:22Z | 2838 | 486634 | 62215 | 155695 | comparable |
| [471cf29f](https://github.com/rmtew/amiga-reversing2/commit/471cf29f2bfd54fdbef6423db4e4fb6954f324d4) / 2026-12-06; export [5c896f6d](https://github.com/rmtew/amiga-reversing-targets/commit/5c896f6dc9212147c568f1b47135a095aab8dbc9) 2026-12-06T15:56:16Z | 2838 | 486634 | 62215 | 155695 | comparable |
| [cca696e5](https://github.com/rmtew/amiga-reversing2/commit/cca696e59baea99f81a0b6f75160818efa0b4f94) / 2026-12-06; export [b14b8e27](https://github.com/rmtew/amiga-reversing-targets/commit/b14b8e270f74e4c060f8924e63024c0d16953854) 2026-12-06T16:54:04Z | 2838 | 486634 | 62215 | 155695 | changed identity: backend_sha256 |
| [c3c22aa2](https://github.com/rmtew/amiga-reversing2/commit/c3c22aa2a83af1343fab8961bc1c38bfc724522d) / 2026-12-06; export [2eb9ee14](https://github.com/rmtew/amiga-reversing-targets/commit/2eb9ee144a5d4e23fd9da13e71f7603809f360ed) 2026-12-06T18:00:12Z | 2838 | 486634 | 62351 | 155695 | changed identity: analysis_implementation_sha256 |
| [a68d4551](https://github.com/rmtew/amiga-reversing2/commit/a68d4551e560a0718aea3c0d7b903dca6a27086a) / 2026-12-06; export time pending | 2838 | 486634 | 62351 | 155695 | comparable |

## Optional one-page viewer

[Interactive address/source viewer](https://rmtew.github.io/amiga-reversing-targets/foft-sps0613/viewer/) · [source, deployment and mapping limits](viewer/README.md). The static maps above remain available. Pages activation and anonymous public verification are recorded separately from the source-byte proof.
