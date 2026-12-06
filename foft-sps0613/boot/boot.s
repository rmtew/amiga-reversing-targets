; Memory map
;   code[$00000000-$00000FA0] -> runtime[$00078000-$00078FA0] policy materialized
;   Absolute memory refs:
;     absolute[$00000800] refs=5 access=a
;     absolute[$00058000] refs=1 access=a
;     absolute[$00070000] refs=1 access=a
;     absolute[$0007A4F8] refs=1 access=a
;     absolute[$0007A4FC-$0007A4FE] refs=1 access=r

; AmigaOS compatibility
;   required OS floor: unknown
;   evidence: no recovered OS calls

 INCLUDE "platform/amiga-export-symbols.i"

; STRUCT DiskResourceDescriptor
    RSRESET
DiskResourceDescriptor_destination RS.L 1
DiskResourceDescriptor_start_track RS.L 1
DiskResourceDescriptor_track_offset RS.L 1
DiskResourceDescriptor_remaining_bytes RS.L 1
DiskResourceDescriptor_SIZEOF EQU __RS

; STRUCT BootTrackReadState
    RSRESET
BootTrackReadState_recoveryBudget RS.W 1
BootTrackReadState_savedTrackForRecovery RS.W 1
BootTrackReadState_currentLogicalTrack RS.W 1
BootTrackReadState_captureBudget RS.W 1
BootTrackReadState_sectorRecordsRemaining RS.W 1
BootTrackReadState_SIZEOF EQU __RS

; STRUCT BootSectorCompletion
    RSRESET
BootSectorCompletion_sector0Seen RS.B 1
BootSectorCompletion_sector1Seen RS.B 1
BootSectorCompletion_sector2Seen RS.B 1
BootSectorCompletion_completionLowByte RS.B 1
BootSectorCompletion_SIZEOF EQU __RS

; STRUCT BootCopperMove
    RSRESET
BootCopperMove_registerOffset RS.W 1
BootCopperMove_value RS.W 1
BootCopperMove_SIZEOF EQU __RS

; STRUCT BootCopperWait
    RSRESET
BootCopperWait_beamMatch RS.W 1
BootCopperWait_beamMask RS.W 1
BootCopperWait_SIZEOF EQU __RS

; STRUCT BootPaletteColor
    RSRESET
BootPaletteColor_rgb12 RS.W 1
BootPaletteColor_SIZEOF EQU __RS

; STRUCT ByteValueCell
    RSRESET
ByteValueCell_value RS.B 1
ByteValueCell_SIZEOF EQU __RS

_ciaa	EQU	$BFE001
_ciab	EQU	$BFD000
_custom	EQU	$DFF000
absolute_slot_00000800	EQU	$800
absolute_slot_00058000	EQU	$58000
absolute_slot_00070000	EQU	$70000
absolute_slot_0007A4F8	EQU	$7A4F8
disk_buffer_00000800	EQU	$800
m68k_vector_privilege_violation	EQU	$20

    SECTION code,code
BootLoaderEntry:
    ORG $78000
abs_0_00078000:
	lea.l ConfigureBootTitleDisplay(pc),a0
	move.l a0,m68k_vector_privilege_violation.w
    ; On 68000, attempting SR=$2700 either falls through in supervisor mode or enters the installed privilege handler at the next label. The handler does not consume the exception frame.
	move #$2700,sr
    ; Sets up four title planes and the fixed Copper list, loads resource 0, then deinterleaves its 32000 bytes and loads 16 colors. Main loads follow the sync-word check.
ConfigureBootTitleDisplay:
	lea.l _custom.l,a6
	move.w #$FFF,color(a6)
	move.w #(4<<PLNCNTSHFT)|COLORON,bplcon0(a6)	; display 4 bitplanes lores color
	move.w #$0,bplcon1(a6)	; display scroll pf1=0 pf2=0
	move.w #$0,bplcon2(a6)
	move.w #$0,bpl1mod(a6)	; bitplane modulo 0 bytes
	move.w #$0,bpl2mod(a6)	; bitplane modulo 0 bytes
	move.w #$2C81,diwstrt(a6)	; display window start v=$2C h=$81
	move.w #$F4C1,diwstop(a6)	; display window stop v=$F4 h=$C1
	move.w #$38,ddfstrt(a6)	; display fetch start $38
	move.w #$D0,ddfstop(a6)	; display fetch stop $D0
	move.l #bootTitleBitplaneMoves,cop1lc(a6)	; copper_list pointer
	clr.w copjmp1(a6)
	clr.w _custom+color.l	; palette color 0
	jsr InitializeBootFloppyReader(pc)
	jsr StartBootDrive0Motor(pc)
	moveq.l #0,d0
	jsr LoadBootResource(pc)
	lea.l absolute_slot_00058000.l,a0
	lea.l absolute_slot_00070000.l,a1
	move.w #$F9F,d7
    ; Copies 4000 groups of four WORDs from the 32000-byte title resource into four 8000-byte planes at $70000, $71F40, $73E80 and $75DC0.
CopyBootTitlePlaneWords:
	move.w (a0)+,(a1)
	move.w (a0)+,$1F40(a1)
	move.w (a0)+,$3E80(a1)
	move.w (a0)+,$5DC0(a1)
	addq.w #2,a1
	dbf.w d7,CopyBootTitlePlaneWords
	lea.l bootTitlePalette(pc),a0
	lea.l color(a6),a1
	moveq.l #15,d7
LoadBootTitlePaletteWord:
	move.w (a0)+,(a1)+	; operand 1: BootPaletteColor_rgb12 at (a0)+
	dbf.w d7,LoadBootTitlePaletteWord
	move.w #DMAF_SETCLR|DMAF_BLITHOG|DMAF_MASTER|DMAF_RASTER|DMAF_COPPER|DMAF_BLITTER|DMAF_DISK,dmacon(a6)
RetryBootSyncWordCheck:
	move.w #$F00,_custom+color.l
	move.w #$9E,d0
	jsr SeekBootLogicalTrack(pc)
	lea.l disk_buffer_00000800.l,a0
	jsr ReadBootSyncPatternTrack(pc)
	lea.l absolute_slot_00000800.l,a0
	jsr CheckBootSyncWordSeparation.l
	bmi.w RetryBootSyncWordCheck
	clr.w _custom+color.l	; palette color 0
	moveq.l #1,d0
	jsr LoadBootResource(pc)
	lea.l _custom.l,a6
    ; Disable RASTER before resource 2 can overwrite the $70000..$77D00 title planes. Successful resource 1 loads replace the staged source at $58000; visibility is unproved.
	move.w #DMAF_RASTER,dmacon(a6)
	moveq.l #2,d0
	jsr LoadBootResource(pc)
	jsr StopBootDrive0Motor(pc)
    ; At the recognized Main entry, a four-plane copy reuses $78000 and overwrites Boot storage. This jump does not test the error BYTE or prove active Copper/DMA order.
	jmp $00000800.l
ReadBootSyncPatternTrack:
	jsr WaitBootIndexEvent(pc)
	lea.l _custom.l,a6
	move.w #INTF_DSKBLK,intreq(a6)
	move.l a0,dskpt(a6)	; disk_buffer pointer $00000800
	move.w #$4124,dsksync(a6)	; disk sync word $4124
	move.w #ADKF_PRE560NS|ADKF_MFMPREC|ADKF_UARTBRK|ADKF_WORDSYNC|ADKF_MSBSYNC|ADKF_FAST,adkcon(a6)
	move.w #ADKF_SETCLR|ADKF_MFMPREC|ADKF_UARTBRK|ADKF_WORDSYNC|ADKF_FAST,adkcon(a6)
	move.w #$4000,dsklen(a6)
	move.w #$9B58,dsklen(a6)	; disk DMA read 14000 bytes
	move.w #$9B58,dsklen(a6)	; disk DMA read 14000 bytes
	jsr WaitBootDiskDma(pc)
	rts
    ; Requires the first $4124 WORD, then counts intervening WORDs until another $4124. The scan has no explicit bound. Preserve the signed 6400 comparison and original failure paths.
CheckBootSyncWordSeparation:
	move.w #$4124,d1
	cmp.w (a0)+,d1
	bne.w ReturnBootFirstSyncMismatch
	moveq.l #-1,d0
CountBootSyncGapWords:
	addq.w #1,d0
	cmp.w (a0)+,d1
	bne.b CountBootSyncGapWords
	subi.w #6400,d0
	bpl.b ReturnBootSyncAccepted
	jmp BootSyncSpacingFailure.l
ReturnBootSyncAccepted:
	clr.w d0
	rts
ReturnBootFirstSyncMismatch:
	move.w #$FFFF,d0
	rts
InitializeBootFloppyReader:
	lea.l _custom.l,a6
	lea.l _ciaa.l,a5
	lea.l _ciab.l,a4
	move.w #$4000,dsklen(a6)
	move.w #DMAF_SETCLR|DMAF_MASTER|DMAF_DISK,dmacon(a6)
	move.w #$4489,dsksync(a6)	; disk sync word $4489
	move.w #ADKF_PRE140NS,adkcon(a6)
	move.w #ADKF_PRE280NS,adkcon(a6)
	move.w #ADKF_SETCLR|ADKF_MFMPREC,adkcon(a6)
	move.w #ADKF_UARTBRK,adkcon(a6)
	move.w #ADKF_SETCLR|ADKF_WORDSYNC,adkcon(a6)
	move.w #ADKF_MSBSYNC,adkcon(a6)
	move.w #ADKF_SETCLR|ADKF_FAST,adkcon(a6)
	move.b #$FF,ciaddrb(a4)
	move.b #$3,ciaddra(a5)
	jsr StartBootDrive0Motor(pc)
	jsr RecalibrateBootDrive(pc)
	jsr StopBootDrive0Motor(pc)
	rts
bootSectorSeenFlags:
	dc.b $00	; sector0Seen
	dc.b $00	; sector1Seen
	dc.b $00	; sector2Seen
	dc.b $00	; completionLowByte
    ; Clears four completion bytes once per call. Each capture scans three 4040-byte sector records; accepted IDs 0..2 decode 2000 bytes each. Recovery keeps already-set sector flags.
ReadBootDecodedTrack:
	lea.l _custom.l,a6
	move.l #$0,bootSectorSeenFlags.l
	move.w #$5,gBootTrackReader.l
	move.w #$A,gBootTrackReader_captureBudget.l
    ; Without success, the shown budget transitions allow at most 66 captures. Hardware polls may never return; no wall-time bound or IRQ/alias preservation is implied.
WaitBeforeBootTrackRetry:
	jsr WaitBootIndexEvent(pc)
RetryBootTrackCapture:
	jsr ReadBootRawTrack(pc)
	move.w $0007A4FC.l,d0
	jsr DecodeBootMfmByte(pc)
	cmp.w gBootTrackReader_currentLogicalTrack(pc),d0
	beq.b BeginBootSectorScan
	subq.w #1,gBootTrackReader.l
	bmi.w BootTrackReadFailed
	jsr RecoverBootTrackPosition(pc)
	bra.b RetryBootTrackCapture
    ; Three encoded records per capture. Track-ID failures consume recovery budget; incomplete sectors consume capture budget, reloaded only after its own recovery path.
BeginBootSectorScan:
	move.w #$2,gBootTrackReader_sectorRecordsRemaining.l
	lea.l absolute_slot_0007A4F8.l,a5
    ; Decode masks the ID to 0..255; signed BGT 2 therefore admits only 0..2. Skip seen sectors; compare the encoded-word XOR before decoding 2000 bytes at decoded base + ID*2000.
ReadNextBootSectorRecord:
	move.w $0006(a5),d0
	jsr DecodeBootMfmByte(pc)
	cmp.w #$2,d0
	bgt.w AdvanceBootSectorRecord
	lea.l bootSectorSeenFlags(pc),a4
	tst.b $0(a4,d0.w)
	bne.b AdvanceBootSectorRecord
	move.w d0,d7
	lea.l bootDecodedTrackMemberPrefix.l,a0
	mulu.w #$7D0,d0
	adda.l d0,a0
	movea.l a0,a2
	move.w $0FA8(a5),d0
	jsr DecodeBootMfmByte(pc)
	move.w d0,d4
	lsl.w #8,d4
	move.w $0FAA(a5),d0
	jsr DecodeBootMfmByte(pc)
	or.w d0,d4
	lea.l $0008(a5),a0
	move.w #$3E7,d0
	jsr ChecksumBootEncodedWords(pc)
	cmp.w d1,d4
	beq.b AcceptBootDecodedSector
	bra.b AdvanceBootSectorRecord
AcceptBootDecodedSector:
	move.w d7,d0
	move.w #$7CF,d0
	movea.l a2,a0
	lea.l $0008(a5),a1
	jsr DecodeBootMfmBytes(pc)
	lea.l bootSectorSeenFlags(pc),a4
	move.b #$FF,$0(a4,d7.w)
AdvanceBootSectorRecord:
	lea.l $0FC8(a5),a5
	subq.w #1,gBootTrackReader_sectorRecordsRemaining.l
	bpl.w ReadNextBootSectorRecord
	move.l bootSectorSeenFlags(pc),d0
	cmp.l #$FFFFFF00,d0
	beq.b BootTrackReadSucceeded
	subq.w #1,gBootTrackReader_captureBudget.l
	cmpi.w #5,gBootTrackReader_captureBudget.l
	bgt.w RetryBootTrackCapture
	bpl.w WaitBeforeBootTrackRetry
	subq.w #1,gBootTrackReader.l
	bmi.b BootTrackReadFailed
	jsr RecoverBootTrackPosition(pc)
	move.w #$A,gBootTrackReader_captureBudget.l
	bra.w RetryBootTrackCapture
BootTrackReadFailed:
	move.l bootSectorSeenFlags(pc),d1
	moveq.l #-1,d0
	rts
BootTrackReadSucceeded:
	move.l bootSectorSeenFlags(pc),d1
	moveq.l #0,d0
	rts
    ; Reads 6076 WORDs to $7A4F8 using $4489 sync, then waits for DSKBLK. The three sector records use 4040-byte stride. This is a static DMA programming contract, not a timing witness.
ReadBootRawTrack:
	move.w #$2,$009C(a6)
	move.l #$7A4F8,$0020(a6)
	move.w #$4489,$007E(a6)
	move.w #$7F00,$009E(a6)
	move.w #$9D00,$009E(a6)
	move.w #$4000,$0024(a6)
	move.w #$97BC,$0024(a6)
	move.w #$97BC,$0024(a6)
	jsr WaitBootDiskDma(pc)
	rts
	dc.b $4E,$BA,$03,$56,$4D,$F9,$00,$DF,$F0,$00,$3D,$7C,$00,$02,$00,$9C
	dc.b $2D,$7C,$00,$07,$A4,$F8,$00,$20,$3D,$7C,$41,$24,$00,$7E,$3D,$7C
	dc.b $7F,$00,$00,$9E,$3D,$7C,$9D,$00,$00,$9E,$3D,$7C,$40,$00,$00,$24
	dc.b $3D,$7C,$9B,$58,$00,$24,$3D,$7C,$9B,$58,$00,$24,$4E,$BA,$01,$86
	dc.b $4E,$75,$2F,$08,$4E,$BA,$04,$10,$20,$57,$43,$F9,$00,$07,$89,$4E
	dc.b $30,$3C,$01,$F3,$4E,$BA,$00,$2E,$43,$F9,$00,$07,$91,$32,$30,$3C
	dc.b $01,$F3,$4E,$BA,$00,$20,$43,$F9,$00,$07,$99,$16,$30,$3C,$01,$F3
	dc.b $4E,$BA,$00,$12,$4E,$BA,$04,$14,$4E,$BA,$00,$12,$4E,$BA,$00,$80
	dc.b $20,$5F,$4E,$75,$22,$D8,$51,$C8,$FF,$FC,$4E,$75,$41,$F9,$00,$07
	dc.b $A5,$1C,$30,$3C,$03,$E7,$4E,$BA,$04,$50,$30,$01,$49,$F9,$00,$07
	dc.b $B4,$BC,$4E,$BA,$03,$1C,$28,$81,$4E,$BA,$00,$44,$41,$F9,$00,$07
	dc.b $B4,$E4,$30,$3C,$03,$E7,$4E,$BA,$04,$30,$30,$01,$49,$F9,$00,$07
	dc.b $C4,$84,$4E,$BA,$02,$FC,$28,$81,$4E,$BA,$00,$24,$41,$F9,$00,$07
	dc.b $C4,$AC,$30,$3C,$03,$E7,$4E,$BA,$04,$10,$30,$01,$49,$F9,$00,$07
	dc.b $D4,$4C,$4E,$BA,$02,$DC,$28,$81,$4E,$BA,$00,$04,$4E,$75,$08,$2C
	dc.b $00,$00,$00,$03,$67,$06,$08,$AC,$00,$07,$00,$04,$4E,$75,$4D,$F9
	dc.b $00,$DF,$F0,$00,$4B,$F9,$00,$BF,$E0,$01,$08,$2D,$00,$03,$00,$00
	dc.b $67,$48,$40,$E7,$00,$7C,$07,$00,$4E,$BA,$02,$3E,$3D,$7C,$00,$02
	dc.b $00,$9C,$2D,$7C,$00,$07,$A4,$F8,$00,$20,$3D,$7C,$7F,$00,$00,$9E
	dc.b $30,$3C,$99,$00,$3D,$40,$00,$9E,$3D,$7C,$40,$00,$00,$24,$3D,$7C
	dc.b $D7,$BC,$00,$24,$3D,$7C,$D7,$BC,$00,$24,$4E,$BA,$00,$78,$3D,$7C
	dc.b $40,$00,$00,$24,$46,$DF,$70,$FF,$4E,$75,$70,$00,$4E,$75,$4D,$F9
	dc.b $00,$DF,$F0,$00,$4B,$F9,$00,$BF,$E0,$01,$08,$2D,$00,$03,$00,$00
	dc.b $67,$4E,$40,$E7,$00,$7C,$07,$00,$4E,$BA,$01,$DE,$3D,$7C,$00,$02
	dc.b $00,$9C,$2D,$7C,$00,$07,$A4,$F8,$00,$20,$3D,$7C,$7F,$00,$00,$9E
	dc.b $3D,$7C,$7F,$FF,$00,$9E,$30,$3C,$99,$00,$3D,$40,$00,$9E,$3D,$7C
	dc.b $40,$00,$00,$24,$3D,$7C,$DB,$58,$00,$24,$3D,$7C,$DB,$58,$00,$24
	dc.b $4E,$BA,$00,$12,$3D,$7C,$40,$00,$00,$24,$46,$DF,$70,$FF,$4E,$75
	dc.b $70,$00,$4E,$75
WaitBootDiskDma:
	lea.l _custom.l,a6
PollBootDiskBlockRequest:
	move.w intreqr(a6),d0	; interrupt request state
	andi.w #2,d0
	beq.b PollBootDiskBlockRequest
	move.w #INTF_DSKBLK,intreq(a6)
	rts
    ; D0.W selects side by bit 0 and cylinder by shifting right. Signed values >=160 return after the side write; no global nonnegative track bound is established.
SeekBootLogicalTrack:
	move.w d0,d1
	lea.l _ciaa.l,a5
	lea.l _ciab.l,a4
	bclr.b #CIAB_DSKSIDE,ciaprb(a4)
	btst #0,d1
	beq.b CheckBootSeekTrackLimit
	bset.b #CIAB_DSKSIDE,ciaprb(a4)
CheckBootSeekTrackLimit:
	cmpi.w #160,d1
	bge.b ReturnFromBootLogicalSeek
	move.w d1,d2
	move.w gBootTrackReader_currentLogicalTrack(pc),d0
	lsr.w #1,d0
	lsr.w #1,d1
	sub.w d0,d1
	beq.b StoreBootCurrentLogicalTrack
	bmi.b SetBootSeekTowardTrackZero
	bclr.b #CIAB_DSKDIREC,ciaprb(a4)
	bra.b BeginBootSeekPulses
SetBootSeekTowardTrackZero:
	bset.b #CIAB_DSKDIREC,ciaprb(a4)
	neg.w d1
BeginBootSeekPulses:
	subq.w #1,d1
PulseBootSeekStep:
	bset.b #CIAB_DSKSTEP,ciaprb(a4)
	bclr.b #CIAB_DSKSTEP,ciaprb(a4)
	nop
	nop
	nop
	nop
	bset.b #CIAB_DSKSTEP,ciaprb(a4)
	move.w #$FA0,d0
WaitBootSeekStepDelay:
	dbf.w d0,WaitBootSeekStepDelay
	dbf.w d1,PulseBootSeekStep
StoreBootCurrentLogicalTrack:
	lea.l gBootTrackReader_currentLogicalTrack(pc),a4
	move.w d2,(a4)	; operand 2: BootTrackReadState_currentLogicalTrack at (a4)
ReturnFromBootLogicalSeek:
	rts
AdvanceBootLogicalTrack:
	lea.l _ciab.l,a4
	bclr.b #CIAB_DSKDIREC,ciaprb(a4)
	move.w gBootTrackReader_currentLogicalTrack(pc),d0
	addq.w #1,d0
	cmpi.w #160,d0
	beq.b ReturnFromBootTrackAdvance
	lea.l gBootTrackReader_currentLogicalTrack(pc),a0
	move.w d0,(a0)	; operand 2: BootTrackReadState_currentLogicalTrack at (a0)
	bclr.b #CIAB_DSKSIDE,ciaprb(a4)
	lsr.w #1,d0
	bcc.b PulseBootAdvanceCylinder
	bset.b #CIAB_DSKSIDE,ciaprb(a4)
	bra.b ReturnFromBootTrackAdvance
PulseBootAdvanceCylinder:
	bset.b #CIAB_DSKSTEP,ciaprb(a4)
	bclr.b #CIAB_DSKSTEP,ciaprb(a4)
	nop
	nop
	nop
	nop
	bset.b #CIAB_DSKSTEP,ciaprb(a4)
	move.w #$FA0,d0
WaitBootAdvanceStepDelay:
	dbf.w d0,WaitBootAdvanceStepDelay
ReturnFromBootTrackAdvance:
	rts
    ; After clearing current track, A4 still points at $7889C. BCLR at +$100 changes decoded BYTE +$5A ($7899C), not CIA storage. Recovery leaves sector-seen flags intact.
RecalibrateBootDrive:
	lea.l _ciaa.l,a5
	lea.l _ciab.l,a4
	bset.b #CIAB_DSKDIREC,ciaprb(a4)
WaitForBootTrackZero:
	btst.b #CIAB_DSKTRACK0,ciapra.w(a5)
	beq.b RecordBootTrackZero
	bset.b #CIAB_DSKSTEP,ciaprb(a4)
	bclr.b #CIAB_DSKSTEP,ciaprb(a4)
	nop
	nop
	nop
	nop
	bset.b #CIAB_DSKSTEP,ciaprb(a4)
	move.w #$FA0,d0
WaitBootRecalibrateStepDelay:
	dbf.w d0,WaitBootRecalibrateStepDelay
	bra.b WaitForBootTrackZero
RecordBootTrackZero:
	lea.l gBootTrackReader_currentLogicalTrack(pc),a4
	clr.w (a4)	; operand 1: BootTrackReadState_currentLogicalTrack at (a4)
	bclr.b #2,$0100(a4)
	rts
StopBootDrive0Motor:
	lea.l _ciab.l,a4
	bset.b #CIAB_DSKSEL0,ciaprb(a4)
	bset.b #CIAB_DSKMOTOR,ciaprb(a4)
	nop
	nop
	nop
	bclr.b #CIAB_DSKSEL0,ciaprb(a4)
	nop
	nop
	nop
	nop
	nop
	bset.b #CIAB_DSKSEL0,ciaprb(a4)
	rts
StartBootDrive0Motor:
	lea.l _ciab.l,a4
	bset.b #CIAB_DSKSEL0,ciaprb(a4)
	bclr.b #CIAB_DSKMOTOR,ciaprb(a4)
	bclr.b #CIAB_DSKSEL0,ciaprb(a4)
	jsr WaitBootDriveReady(pc)
	rts
WaitBootDriveReady:
	move.w #$BB8,d0
BootDriveReadyDelayLoop:
	dbf.w d0,BootDriveReadyDelayLoop
	lea.l _ciaa.l,a4
PollBootDriveReady:
	btst.b #CIAB_DSKRDY,ciapra.w(a4)
	bne.b PollBootDriveReady
	rts
WaitBootIndexEvent:
	lea.l _ciab.l,a4
WaitBootIndexFlagLow:
	btst.b #CIAICRB_FLG,ciaicr(a4)
	bne.b WaitBootIndexFlagLow
WaitBootIndexFlagHigh:
	btst.b #CIAICRB_FLG,ciaicr(a4)
	beq.b WaitBootIndexFlagHigh
	rts
    ; D0.W is byte count minus one. Each input WORD contributes eight data bits to one output BYTE; A1 advances two bytes and A0 one. Sector callers pass 1999.
DecodeBootMfmBytes:
	moveq.l #0,d1
	moveq.l #7,d2
	move.w (a1)+,d3
DecodeBootSectorByteBit:
	lsl.w #1,d3
	lsl.l #1,d3
	dbf.w d2,DecodeBootSectorByteBit
	swap.w d3
	move.b d3,(a0)+
	dbf.w d0,DecodeBootMfmBytes
	rts
DecodeBootMfmByte:
	moveq.l #7,d2
DecodeBootHeaderByteBit:
	lsl.w #1,d0
	lsl.l #1,d0
	dbf.w d2,DecodeBootHeaderByteBit
	swap.w d0
	andi.w #255,d0
	rts
	dc.b $74,$00,$76,$FF,$7C,$05,$7E,$02,$14,$18,$72,$07,$E3,$8B,$E3,$12
	dc.b $E3,$93,$3A,$03,$CA,$46,$66,$02,$86,$47,$51,$C9,$FF,$F0,$32,$C3
	dc.b $51,$C8,$FF,$E6,$4E,$75,$38,$00,$74,$00,$26,$2C,$FF,$FC,$7C,$05
	dc.b $7E,$02,$34,$00,$E0,$4A,$72,$07,$E3,$8B,$E3,$12,$E3,$93,$3A,$03
	dc.b $CA,$46,$66,$02,$86,$47,$51,$C9,$FF,$F0,$14,$04,$38,$03,$48,$44
	dc.b $02,$42,$00,$FF,$72,$07,$E3,$8B,$E3,$12,$E3,$93,$3A,$03,$CA,$46
	dc.b $66,$02,$86,$47,$51,$C9,$FF,$F0,$38,$03,$22,$04,$4E,$75,$3F,$00
	dc.b $4E,$BA,$FD,$D0,$4E,$BA,$00,$2E,$4E,$BA,$FD,$4A,$30,$17,$4E,$BA
	dc.b $00,$3C,$4E,$BA,$00,$6C,$4E,$BA,$FC,$6A,$4E,$BA,$FC,$D8,$4A,$40
	dc.b $67,$00,$00,$08,$42,$41,$30,$1F,$4E,$75,$50,$F9,$00,$07,$89,$3A
	dc.b $30,$1F,$4E,$75,$41,$F9,$00,$07,$A4,$F8,$20,$3C,$AA,$AA,$AA,$AA
	dc.b $32,$3C,$0F,$9F,$20,$C0,$51,$C9,$FF,$FC,$4E,$75,$41,$F9,$00,$07
	dc.b $89,$3C,$72,$00,$34,$3C,$06,$D5,$20,$C1,$51,$CA,$FF,$FC,$22,$3C
	dc.b $00,$FF,$00,$00,$41,$F9,$00,$07,$89,$3C,$E1,$48,$82,$40,$21,$41
	dc.b $00,$0E,$52,$41,$21,$41,$07,$F2,$52,$41,$21,$41,$0F,$D6,$4E,$75
	dc.b $41,$F9,$00,$07,$89,$3C,$43,$F9,$00,$07,$A4,$F8,$30,$3C,$18,$69
	dc.b $4E,$BA,$FE,$FE,$43,$F9,$00,$07,$A4,$F8,$33,$7C,$44,$89,$00,$1A
	dc.b $33,$7C,$44,$89,$00,$1C,$33,$7C,$44,$89,$0F,$E2,$33,$7C,$44,$89
	dc.b $0F,$E4,$33,$7C,$44,$89,$1F,$AA,$33,$7C,$44,$89,$1F,$AC,$4E,$75
    ; Recovery keeps sector flags, but recalibration clears bit 2 at decoded byte +$5A. Sector 0 can remain marked seen after that byte changes; a natural occurrence is not established.
RecoverBootTrackPosition:
	move.w gBootTrackReader_currentLogicalTrack(pc),gBootTrackReader_savedTrackForRecovery.l
	jsr RecalibrateBootDrive(pc)
	jsr StopBootDrive0Motor(pc)
	jsr StartBootDrive0Motor(pc)
	move.w gBootTrackReader_savedTrackForRecovery(pc),d0
	jsr SeekBootLogicalTrack(pc)
	rts
ChecksumBootEncodedWords:
	move.w d2,-(a7)
	moveq.l #0,d1
	move.w d1,d2
XorBootEncodedWordPair:
	move.w (a0)+,d2
	eor.w d2,d1
	move.w (a0)+,d2
	eor.w d2,d1
	dbf.w d0,XorBootEncodedWordPair
	move.w (a7)+,d2
	rts
    ; Original resource order 0: title, 1: $800/456000 bytes, 2: $6FD40/33472 bytes; main segments are adjacent.
    ; Copies one 16-byte descriptor, then copies min(6000-offset, remaining) decoded bytes and advances track/destination. Read failure sets a separate BYTE and returns; entry does not test it.
LoadBootResource:
	lea.l bootResourceCatalog(pc),a0
	lea.l bootResourceWork(pc),a1
	movea.l a1,a3
	mulu.w #$10,d0
	lea.l $0(a0,d0.w),a0
	moveq.l #15,d1
    ; Only the recognized entry selectors 0,1,2 are proved here. Copy exactly sixteen catalog bytes into the separate work descriptor; the catalog is not advanced or updated.
CopyBootResourceDescriptorByte:
	move.b (a0)+,(a1)+
	dbf.w d1,CopyBootResourceDescriptorByte
	move.l DiskResourceDescriptor_start_track(a3),d0
	jsr SeekBootLogicalTrack(pc)
    ; A3 retains the work descriptor across the recognized read/recovery callees. D0.L is zero or -1 from the track reader; its complete-seen result is not continuous decoded-data integrity.
ReadNextBootResourceTrack:
	jsr ReadBootDecodedTrack(pc)
	tst.w d0
	bmi.b MarkBootResourceReadError
	move.l #$1770,d0
	sub.l DiskResourceDescriptor_track_offset(a3),d0
	cmp.l DiskResourceDescriptor_remaining_bytes(a3),d0
	ble.b PrepareBootResourceChunkCopy
	move.l DiskResourceDescriptor_remaining_bytes(a3),d0
    ; For the entry-selected descriptors, offset starts at zero and is cleared after each chunk. Positive min(6000-offset,remaining) fits the low-WORD DBF byte-copy counter.
PrepareBootResourceChunkCopy:
	lea.l bootDecodedTrackMemberPrefix.l,a0
	adda.l DiskResourceDescriptor_track_offset(a3),a0
	move.l d0,d1
	subq.w #1,d0
	movea.l DiskResourceDescriptor_destination.w(a3),a1
    ; D1.L retains the chunk length across AdvanceBootLogicalTrack, which preserves D1 while changing D0/A0/A4. Destination and remaining-byte progress use that same length.
CopyBootResourcePayloadByte:
	move.b (a0)+,(a1)+
	dbf.w d0,CopyBootResourcePayloadByte
	move.l a1,DiskResourceDescriptor_destination.w(a3)
	jsr AdvanceBootLogicalTrack(pc)
	addq.l #1,DiskResourceDescriptor_start_track(a3)
	clr.l DiskResourceDescriptor_track_offset(a3)
	sub.l d1,DiskResourceDescriptor_remaining_bytes(a3)
	beq.b ReturnFromBootResourceLoad
	bpl.b ReadNextBootResourceTrack
    ; For the three entry-selected descriptors, success leaves destination/track one past the last chunk, offset zero and bytes remaining zero. The final chunk still advances the drive.
ReturnFromBootResourceLoad:
	rts
    ; A failed track read stops the motor and sets the error BYTE. The recognized caller continues without testing it; earlier copied chunks are not rolled back or validated here.
MarkBootResourceReadError:
	jsr StopBootDrive0Motor(pc)
	st.b bootResourceReadError.l
	rts
gBootTrackReader:
	dc.w $0000	; recoveryBudget
gBootTrackReader_savedTrackForRecovery:
	dc.w $0000	; savedTrackForRecovery
gBootTrackReader_currentLogicalTrack:
	dc.w $0000	; currentLogicalTrack
gBootTrackReader_captureBudget:
	dc.w $0000	; captureBudget
gBootTrackReader_sectorRecordsRemaining:
	dc.w $0000	; sectorRecordsRemaining
    ; Mutable copy of one catalog descriptor. Destination, logical track and remaining bytes advance per successful chunk; no field here certifies untouched decoded-buffer data.
bootResourceWork:
	dc.l $00000000,$00000000,$00000000,$00000000
    ; Eight MOVE pairs set four plane pointers to $70000 + n*8000. Two following WAIT pairs retain their distinct format. Programming the list does not prove active Copper/DMA timing.
bootTitleBitplaneMoves:
	dc.w $00E0	; registerOffset
	dc.w $0007	; value
	dc.w $00E2	; registerOffset
	dc.w $0000	; value
	dc.w $00E4	; registerOffset
	dc.w $0007	; value
	dc.w $00E6	; registerOffset
	dc.w $1F40	; value
	dc.w $00E8	; registerOffset
	dc.w $0007	; value
	dc.w $00EA	; registerOffset
	dc.w $3E80	; value
	dc.w $00EC	; registerOffset
	dc.w $0007	; value
	dc.w $00EE	; registerOffset
	dc.w $5DC0	; value
bootTitleCopperWaits:
	dc.w $F3DF	; beamMatch
	dc.w $FFFE	; beamMask
	dc.w $FFFF	; beamMatch
	dc.w $FFFE	; beamMask
    ; Short sync spacing branches here instead of returning failure. Clear LONGs downward from this entry and upward from entry+$14; the loop has no exit or bounds check.
BootSyncSpacingFailure:
	lea.l BootSyncSpacingFailure(pc),a0
	lea.l $0014(a0),a1
	moveq.l #0,d0
ClearAwayFromBootSyncFailure:
	move.l d0,-(a0)
	move.l d0,(a1)+
	bra.b ClearAwayFromBootSyncFailure
    ; Entry selects 0,1,2: title stages at $58000; the two Main segments join at $6FD40 and end at $78000. No dynamic selector guard or destination-allocation guarantee is added.
bootResourceCatalog:
	dc.l $00058000	; destination
	dc.l $00000055	; start_track
	dc.l $00000000	; track_offset
	dc.l $00007D00	; remaining_bytes
	dc.l $00000800	; destination
	dc.l $00000003	; start_track
	dc.l $00000000	; track_offset
	dc.l $0006F540	; remaining_bytes
	dc.l $0006FD40	; destination
	dc.l $0000004F	; start_track
	dc.l $00000000	; track_offset
	dc.l $000082C0	; remaining_bytes
bootTitlePalette:	; ARRAY BootPaletteColor[16]
	dc.w $0000,$0C02,$0E22,$0E66,$0048,$026A,$0666,$0C00
	dc.w $0A02,$0864,$0CA8,$0AEA,$0888,$0EE0,$0AAA,$0EEE
    ; Set on failed resource reads; the recognized Boot path never clears or reads this BYTE. A later successful load does not make it a fresh per-call result.
bootResourceReadError:	; ARRAY ByteValueCell[1]
	dc.b $00
	dc.b $00,$00,$00,$00,$00,$00,$00
    ; Initial member-backed prefix only: 1630 bytes of the 6000-byte decoded window at $78942. The other 4370 bytes lie beyond Boot. No allocation, continuous preservation or track integrity claim.
bootDecodedTrackMemberPrefix:	; ARRAY ByteValueCell[1630]
	dcb.b $9,$00
	dc.b $01,$00,$01
	dcb.b $13,$00
	dc.b $10,$00,$38,$00,$38
	dcb.b $2D,$00
	dc.b $40,$00,$40,$00,$40
	dcb.b $B,$00
	dc.b $08,$00,$08,$00,$00,$00,$00,$00,$01,$00,$01,$00,$00,$80,$00,$C0
	dc.b $00,$C0,$00,$80,$00,$00,$00,$02,$00,$02
	dcb.b $8,$00
	dc.b $10,$00,$10
	dcb.b $39,$00
	dc.b $38,$00,$38,$00,$38,$00,$10
	dcb.b $3A,$00
	dc.b $40,$08,$40,$08,$00,$00,$00,$01,$00,$01,$00,$01,$00,$01,$C0,$00
	dc.b $C0,$00,$C0,$00,$C0
	dcb.b $B,$00
	dc.b $01,$00,$01
	dcb.b $15,$00
	dc.b $40,$00,$40
	dcb.b $15,$00
	dc.b $08,$40,$08,$40,$00,$40,$00,$00,$00,$02,$00,$02,$00,$00,$00,$10
	dc.b $02,$38,$02,$38
	dcb.b $D,$00
	dc.b $20,$00,$20
	dcb.b $2F,$00
	dc.b $08,$00,$08,$00,$00,$00,$01,$00,$01,$00,$00,$80,$00,$C0,$00,$C0
	dc.b $00,$80
	dcb.b $C,$00
	dc.b $08,$00,$28,$00,$20
	dcb.b $B,$00
	dc.b $02,$00,$02,$00,$00,$00,$00,$04,$00,$04,$00,$00,$00,$00,$00,$04
	dc.b $00,$04
	dcb.b $D,$00
	dc.b $40,$00,$40,$00,$40
	dcb.b $A,$00
	dc.b $01,$00,$01,$00,$01,$00,$01
	dcb.b $A,$00
	dc.b $50,$00,$50,$00,$10
	dcb.b $2C,$00
	dc.b $08,$00,$08
	dcb.b $A,$00
	dc.b $80,$00,$80,$00,$80,$00,$80
	dcb.b $E,$00
	dc.b $01,$00,$01
	dcb.b $C,$00
	dc.b $20,$00,$20,$00,$00,$00,$80,$00,$80,$00,$80,$00,$00,$00,$00,$00
	dc.b $04,$00,$04
	dcb.b $5B,$00
	dc.b $10,$00,$10,$08,$00,$08
	dcb.b $8,$00
	dc.b $80,$00,$80,$00,$80,$00,$80
	dcb.b $29,$00
	dc.b $04,$00,$0E,$00,$0E
	dcb.b $D,$00
	dc.b $02,$00,$02
	dcb.b $26,$00
	dc.b $80,$00,$80,$00,$00,$00,$00,$00,$04,$00,$04,$00,$04
	dcb.b $10,$00
	dc.b $01,$00,$01,$00,$01,$00,$00,$00,$04,$00,$04,$08,$04,$08
	dcb.b $8,$00
	dc.b $40,$00,$80,$00,$80,$00,$80
	dcb.b $10,$00
	dc.b $24,$00,$24,$80,$00,$90,$00,$90,$00,$80,$00,$00,$00,$00,$10,$00
	dc.b $10
	dcb.b $A,$00
	dc.b $0E,$00,$2E,$80,$3F,$80,$15,$00,$00,$00,$00,$02,$00,$02,$00,$00
	dc.b $00,$00,$00,$40,$00,$40,$00,$40
	dcb.b $13,$00
	dc.b $02,$00,$02
	dcb.b $37,$00
	dc.b $08,$00,$08
	dcb.b $8,$00
	dc.b $80,$00,$80,$00,$80,$00,$00,$00,$00,$00,$10,$00,$10
	dcb.b $23,$00
	dc.b $04,$00,$0E,$00,$0E
	dcb.b $D,$00
	dc.b $10,$00,$10
	dcb.b $C,$00
	dc.b $08,$00,$48,$00,$48,$00,$08
	dcb.b $23,$00
	dc.b $04,$00,$04,$00,$00,$00,$00,$40,$00,$40,$00,$00,$00,$00,$00,$40
	dc.b $00,$40,$00,$00,$00,$00,$00,$00,$08,$00,$08
	dcb.b $8,$00
	dc.b $40,$00,$80,$00,$80,$00,$80,$00,$00,$00,$10,$00,$10,$00,$10,$02
	dc.b $50,$02
	dcb.b $C,$00
	dc.b $40,$00,$40,$00,$00,$00,$00,$48,$00,$48,$00,$08
	dcb.b $C,$00
	dc.b $04,$00,$04,$00,$00,$00,$00,$80,$00,$80
	dcb.b $44,$00
	dc.b $02,$00,$02
	dcb.b $D,$00
	dc.b $04,$00,$04,$08,$00,$08,$00,$00,$40,$00,$00,$00,$00,$00,$80,$00
	dc.b $80,$00,$80,$00,$00,$00,$10,$00,$10,$00,$10,$00,$10
	dcb.b $23,$00
	dc.b $04,$00,$04,$00,$00,$00,$00,$01,$00,$01,$00,$01,$00,$01,$00,$00
	dc.b $40,$80,$40,$80
	dcb.b $15,$00
	dc.b $01,$00,$01
	dcb.b $25,$00
	dc.b $40,$00,$40
	dcb.b $F,$00
	dc.b $08,$00,$08,$00,$00,$00,$00,$00,$00,$40,$00,$80,$00,$80,$00,$80
	dc.b $00,$00,$00,$00,$00,$00,$00,$10,$00,$50
	dcb.b $D,$00
	dc.b $04,$00,$04
	dcb.b $31,$00
