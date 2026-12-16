


;-------------------------------------------------------------------------------------------------------------------------------
; ines header - 16 byte ines header just before the program
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " nesHeader.asm "
	print "----------------------------------------------------"
	print

	org inesHeader				; header is 16 bytes before the program rom

	inesMapper = 3				; 3 = ncrom
	inesMirror = 0				; 0 = horizontal, 1 = vertical
	inesSram = 0				; 0 = no battery backed SRAM at $6000-7FFF

	equb 'N','E','S',&1A			; NES ID note: cannot use "NES" here because it will be remapped by mapchar
	equb 1					; 1*16K prg 8000-ffff
	equb 4					; 4*8K chr

	equb inesMirror or (inesSram << 1) or ((inesMapper and &f) << 4)
	equb (inesMapper and %11110000)

	equb 0, 0, 0, 0, 0, 0, 0, 0		; padding

;-------------------------------------------------------------------------------------------------------------------------------
; program rom follows after the header
;-------------------------------------------------------------------------------------------------------------------------------

	org prgRom

.romStart



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
