


;-------------------------------------------------------------------------------------------------------------------------------
; sound - sound functions
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " sound.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; psgWrite 					write to sound chip
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			data to be written to 76489 psg
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		stack			1 byte used for delay
;-------------------------------------------------------------------------------------------------------------------------------

.psgWrite

;	sta via1PortA				; place psg data on port a slow bus

;	lda #sbPsg + sbLow			; slow bus psg -we low
;	sta via1PortB

;	pha					; 5uS delay
;	pla
;	nop
;	nop

;	lda #sbPsg + sbHigh			; slow bus psg -we high
;	sta via1PortB

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; processSound					process sound effect/music tables and send data to psg
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		none
;-------------------------------------------------------------------------------------------------------------------------------


.processSound

	ldy #soundChannels - 1			; process from soundChannels - 1 to 0
	ldx #2 * (soundChannels - 1)		; offset to pointers

.processSoundLoop				; repeat

	lda soundTimers, y			; if soundTimer = 0 then skip it
	beq processSoundNext

	sec					; timer = timer - 1
	sbc #1
	sta soundTimers, y

	bne processSoundNext			; if timer != 0 then skip it

.processSoundGetData

	lda (soundAddrPtr, x)			; get byte from sound table

	and #&c0				; if its timer data then do the timer stuff
	cmp #&40
	beq processSoundGetTimer

;	lda optionSound				; if sound mode = 0 (off) then skip write to psg
	beq processSoundNextByte

	cmp #2					; if sound mode = 2 (demo on) then write to psg
	beq processSoundWritePsg

	lda demoMode				; sound mode = 1 (demo off) if demo mode then skip write to psg
	bne processSoundNextByte

.processSoundWritePsg

	lda (soundAddrPtr, x)			; write data to psg chip
	jsr psgWrite

.processSoundNextByte

	inc soundAddrPtr, x			; inc pointer and get another byte from table
	bne processSoundGetData
	inc soundAddrPtr + 1, x
	bne processSoundGetData			; bne used here as branch always

.processSoundGetTimer

	lda (soundAddrPtr, x)			; get new timer value
	and #&3f

	sta soundTimers, y			; store new timer value

	inc soundAddrPtr, x			; inc pointer
	bne processSoundNext
	inc soundAddrPtr + 1, x

.processSoundNext

	dex					; goto next sound effect
	dex
	dey

	bpl processSoundLoop			; until all channels processed

.processSoundExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; playSoundSilence				shut down all sound effect types and psg channels
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		none
;-------------------------------------------------------------------------------------------------------------------------------

.playSoundSilence

	lda #0					; shut down all sound effect types
	sta soundTimers + 0
	sta soundTimers + 1
	sta soundTimers + 2
	sta soundTimers + 3
	sta soundTimers + 4
	sta soundTimers + 5

	lda #&9f				; start with psg first channel zero volume (silence)

.playSoundSilenceLoop				; repeat

	pha					; save current channel

	jsr psgWrite				; silence channel

	pla					; get current channel

	clc					; bump value to next channel
	adc #&20

	bmi playSoundSilenceLoop		; until all channels done

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; .playSoundTimer				play the enemy timer sound at the selected volume
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		none
;-------------------------------------------------------------------------------------------------------------------------------


.playSoundTimer

;	lda optionTimerVolume			; if optionTimerVolume = 0
	bne playSoundTimerVolume

	rts					; then return

.playSoundTimerVolume

	clc					; else add optionTimerVolume to #sfxTimerLow - 1 to select the required volume Low/Medium/High
	adc #sfxTimerLow - 1

	; contine down to play sound		; play timer sound effect and return



;-------------------------------------------------------------------------------------------------------------------------------
; playSound					send sound data to soundEffect to trigger sound
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		playSoundAddr		1st entry to sound data
;-------------------------------------------------------------------------------------------------------------------------------

.playSound

;-------------------------------------------------------------------------------------------------------------------------------


	; save registers
;-------------------------------------------------------------------------------------------------------------------------------



	sta playSoundSaveA			; save sound number

	stx playSoundSaveX			; save registers
	sty playSoundSaveY

;-------------------------------------------------------------------------------------------------------------------------------


	; create table address from sound number and get sound effect information
;-------------------------------------------------------------------------------------------------------------------------------



	asl a					; make table offset
	tay

	lda sfxAddrTable, y			; get sound effect data address from table
	sta playSoundAddr
	lda sfxAddrTable + 1, y
	sta playSoundAddr + 1

	ldy #0					; get sound effect type from table
	lda (playSoundAddr), y

	tay					; y = effect type

	asl a					; x = effect type index
	tax

;-------------------------------------------------------------------------------------------------------------------------------


	; type 0 high priority (music)
;-------------------------------------------------------------------------------------------------------------------------------



	cpy #0					; if type = 0 (music)
	bne playSoundLowPriority

	jsr playSoundSilence			; kill any current sounds

	jmp playSoundNow			; play the music

;-------------------------------------------------------------------------------------------------------------------------------


	; type 1 to 5 low priorty (sound effects)
;-------------------------------------------------------------------------------------------------------------------------------



.playSoundLowPriority

	lda soundTimers + 0			; if type 0 (music) is currently active
	beq playSoundCheckType3

	lda playSoundSaveA			; then only allow sfxMunch
	cmp #sfxMunch
	beq playSoundNow
	bne playSoundExit

;-------------------------------------------------------------------------------------------------------------------------------


	; check if type 3 is active (sfxObject/sfxSkull) and if so then skip playing turnstile or timer sounds if requested
;-------------------------------------------------------------------------------------------------------------------------------



.playSoundCheckType3

	lda soundTimers + 3			; if sound type 3 active (sfxObject/sfxSkull)
	beq playSoundCheckObjectSkull

	lda playSoundSaveA			; then get sound number

	cmp #sfxTurnstile			; if sfxTurnstile then skip it
	beq playSoundExit

	cmp #sfxTimerLow			; if sfxTimerLow then skip it
	beq playSoundExit

	cmp #sfxTimerMedium			; if sfxTimerMedium then skip it
	beq playSoundExit

	cmp #sfxTimerHigh			; if sfxTimerHigh then skip it
	beq playSoundExit

;-------------------------------------------------------------------------------------------------------------------------------


	; check for sfxObject and sfxSkull
;-------------------------------------------------------------------------------------------------------------------------------



.playSoundCheckObjectSkull

	lda playSoundSaveA			; get sound number

	cmp #sfxObject				; if sfxObject then shut down types 1 and 4 (sfxTimer, sfxTurnstile)
	beq playSoundDisable14

	cmp #sfxSkull				; if sfxSkull then shut down types 1 and 4 (sfxTimer, sfxTurnstile)
	beq playSoundDisable14

;-------------------------------------------------------------------------------------------------------------------------------


	; copy sound data address and set timer to 1 to instantly trigger start of sound
;-------------------------------------------------------------------------------------------------------------------------------



.playSoundNow

	clc					; copy sound data address to channel soundPtr
	lda playSoundAddr
	adc #1
	sta soundAddrPtr, x
	lda playSoundAddr + 1
	adc #0
	sta soundAddrPtr + 1, x

	lda #1					; set sound type soundTimer to 1 to trigger sound on the next game loop
	sta soundTimers, y

;-------------------------------------------------------------------------------------------------------------------------------


	; restore registers and exit
;-------------------------------------------------------------------------------------------------------------------------------



.playSoundExit

	ldy playSoundSaveY			; restore registers
	ldx playSoundSaveX

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------


	; disable sound types 1 and 4 (sfxTimer, sfxTurnstile)
;-------------------------------------------------------------------------------------------------------------------------------



.playSoundDisable14

	lda #0

	sta soundTimers + 1			; disable type 1 (sfxTimer)
	sta soundTimers + 4			; disable type 4 (sfxTurnstile)

	beq playSoundNow			; play sound and return



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
