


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
	
	include "asm/todo.asm"			; these functions are yet to be written

;-------------------------------------------------------------------------------------------------------------------------------

.programEnd					; end of program
	skip 0					; show this address in listing



;-------------------------------------------------------------------------------------------------------------------------------
; add the final cpu vectors to the rom image
;-------------------------------------------------------------------------------------------------------------------------------

	assert programEnd <= cpuVectors		; show error if program rom exceeds maximum available space
	include "asm/vectors.asm"		; add the nmi, reset, irq/brk vectors



;-------------------------------------------------------------------------------------------------------------------------------
; save the complete rom (header + prg + chr)
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " saving project"
	print "----------------------------------------------------"
	print

	save projectName, inesHeader, romEnd



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
