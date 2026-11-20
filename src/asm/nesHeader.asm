;-----------------------------------------------------------------------------------------------------------------------------------------------------
; ines header
;-----------------------------------------------------------------------------------------------------------------------------------------------------

	org inesHeader			; header is 16 bytes before the program rom

	inesMapper = 0			; 0 = nrom
	inesMirror = 0			; 0 = horizontal, 1 = vertical
	inesSram = 0			; 0 = no battery backed SRAM at $6000-7FFF

	equb "NES", &1A			; ID 
	equb 2				; 2*16K prg 8000-ffff
	equb 1				; 1*8K chr
	equb inesMirror or (inesSram << 1) or ((inesMapper and &f) << 4)
	equb (inesMapper and %11110000)

	equb 0, 0, 0, 0, 0, 0, 0, 0	; padding


