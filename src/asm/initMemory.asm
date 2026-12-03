


;-------------------------------------------------------------------------------------------------------------------------------
; initMemory - run once at nes reset to initialize memory to sensible values
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " initMemory.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; initial variable values
;-------------------------------------------------------------------------------------------------------------------------------

.initMemoryVar
	skip 0

	copyblock pageZero, endOfInitializedVariables, initMemoryVar
	org initMemoryVar + endOfInitializedVariables

;-------------------------------------------------------------------------------------------------------------------------------
; initial high score table
;-------------------------------------------------------------------------------------------------------------------------------

.initMemoryHighScoreTable

	equb &00,&45,&00			; 45000
	equs "UNIVERSAL",chrHeart,end

	equb &00,&40,&00			; 40000
	equs "ASTEROIDS ",end

	equb &00,&35,&00			; 35000
	equs "CENTIPEDE ",end

	equb &00,&30,&00			; 30000
	equs "GALAXIAN  ",end

	equb &00,&25,&00			; 25000
	equs "DEFENDER  ",end

	equb &00,&20,&00			; 20000
	equs "ROBOTRON  ",end

	equb &00,&15,&00			; 15000
	equs "SCRAMBLE  ",end

	equb &00,&10,&00			; 10000
	equs "GAUNTLET  ",end

.initMemoryHighScoreTableEnd

;-------------------------------------------------------------------------------------------------------------------------------
; default settings
;-------------------------------------------------------------------------------------------------------------------------------

defaultLives		= 3			; these values are also used for a demo game instead of the player configured values
defaultDifficulty	= 1

;-------------------------------------------------------------------------------------------------------------------------------

	;~ equb defaultLives			; lady bug lives	1-9
	;~ equb defaultDifficulty			; enemy speed		0-3 (0=easy, 1=normal, 2=hard, 3=max)
	;~ equb defaultDifficulty			; enemy skill		0-3 (0=easy, 1=normal, 2=hard, 3=max)
	;~ equb 1					; timer volume		0-3 (0=off, 1=low, 2=medium, 3=high)
	;~ equb 1					; sound enable		0-2 (0=off, 1=game sound on, 2=game and demo sound on)
						;~ ; it is calculated in game and by menu.bas, reset.bas
;~ .initialConfigDataEnd



;-------------------------------------------------------------------------------------------------------------------------------
; initMemory
;-------------------------------------------------------------------------------------------------------------------------------

.initMemory					; copy the initial values to page zero veriables

	ldx #endOfInitializedVariables - 1
	
.initMemoryCopyVar

	lda initMemoryVar, x
	sta pageZero, x

	dex
	bpl initMemoryCopyVar

						; copy initial high score table to memory

	ldx #initMemoryHighScoreTableEnd - initMemoryHighScoreTable - 1

.initMemoryCopyHighScoreTable

	lda initMemoryHighScoreTable, x
	sta highScoreTable, x
	
	dex
	bpl initMemoryCopyHighScoreTable
	
	rts



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
	
