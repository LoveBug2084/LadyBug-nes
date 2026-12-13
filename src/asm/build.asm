


;-------------------------------------------------------------------------------------------------------------------------------
; build - build everything needed for the nes version of LadyBug
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " build.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------

	include "asm/stats.asm"			; show memory usage details
	include "asm/hardware.asm"		; memory mapped registers
	include "asm/constants.asm"		; game constants
	include "asm/memory.asm"		; zero page variables, counters, flags, storage etc
	include "asm/inesHeader.asm"		; ines header
	include "asm/support.asm"		; various support functions and macros
	include "asm/ladybug.asm"		; game code
	include	"asm/demo.asm"			; demo game code
	include "asm/draw.asm"			; graphic functions
	include "asm/sound.asm"			; sound/music functions
	include "asm/soundTables.asm"		; sound effects and music data
	include "asm/initMemory.asm"		; first run (cold boot) initialize memory to sensible values
	include "asm/initScreen.asm"		; initialize palette, hide all sprites, clear the name tables

; test code - sprite tile lookup
.spriteTileTable
	include "img/sprite.asm"		; test code - sprite
; test code end

;-------------------------------------------------------------------------------------------------------------------------------

.programEnd					; end of program
	skip 0					; show this address in listing



;-------------------------------------------------------------------------------------------------------------------------------
; check for memory overrun
;-------------------------------------------------------------------------------------------------------------------------------

	assert programEnd <= &10000		; show error if program rom exceeds 32K



;-------------------------------------------------------------------------------------------------------------------------------
; add the final cpu vectors to the rom image
;-------------------------------------------------------------------------------------------------------------------------------

	include "asm/vectors.asm"		; nmi, reset, irq/brk vectors



;-------------------------------------------------------------------------------------------------------------------------------
; shift everything down 8K to make room for the graphics data
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " shifting prg rom down 8K to make room for chr rom"
	print "----------------------------------------------------"

	copyblock inesHeader, romEnd, inesHeader - 8192
	clear programEnd - 8192, cpuVectors - 8192
	clear romEnd - 8192, romEnd

	print
	print
	print



;-------------------------------------------------------------------------------------------------------------------------------
; append the graphics data
;-------------------------------------------------------------------------------------------------------------------------------

	org romEnd - 8192
	incbin "img/sprite.bin"			; load test sprite pattern table
	incbin "img/background.bin"		; load test background pattern table

	print
	print
	print



;-------------------------------------------------------------------------------------------------------------------------------
; save the complete rom (header + prg + chr)
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " saving project"
	print "----------------------------------------------------"
	print

	save projectName, inesHeader - 8192, romEnd



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
