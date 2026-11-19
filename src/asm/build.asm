;-----------------------------------------------------------------------------------------------------------------------------------------------------
; LadyBug for nes - build everything
;-----------------------------------------------------------------------------------------------------------------------------------------------------

	include "asm/memoryUsage.asm"		; show memory usage details

	include "asm/constants.asm"		; game constants

	include "asm/variables.asm"		; zero page variables, counters, flags etc

	include "asm/config.asm"		; default game configs and high score table

;	include "asm/loader.asm"		; graphics, utils, sideways ram and maingame loader

	include "asm/ladybug.asm"		; main game

;	include "asm/relocate.asm"		; initialization and game relocation



;-----------------------------------------------------------------------------------------------------------------------------------------------------
; create disk files, keep them in loading order as far as possible to reduce floppy seek time
;-----------------------------------------------------------------------------------------------------------------------------------------------------

	putfile		"maps/map1.bin", "_Map1", 0, &ffffff
	putfile		"maps/map2.bin", "_Map2", 0, &ffffff
	putfile		"maps/map3.bin", "_Map3", 0, &ffffff

;	save		"Loader", swramStart, loaderEnd, &ff0000 + loaderStartReloc, &ff0000 + loaderPage

	save		"LadyBug", romStart, romEnd

;-----------------------------------------------------------------------------------------------------------------------------------------------------
; check for memory overrun
;-----------------------------------------------------------------------------------------------------------------------------------------------------

	assert programEnd <= &10000		; program rom exceeds 32K



;-----------------------------------------------------------------------------------------------------------------------------------------------------
; done
;-----------------------------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print


