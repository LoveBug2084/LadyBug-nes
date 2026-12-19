


;-------------------------------------------------------------------------------------------------------------------------------
; hardware registers
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " nesHardware.asm "
	print "----------------------------------------------------"
	print

	ppu = &2000				; picture processor

	ppuCtrl = &2000				; 7654 3210 (write)
						; VPHB SINN
						; |||| ||||
						; |||| ||++- Base nametable address
						; |||| ||    (0 = &2000; 1 = &2400; 2 = &2800; 3 = &2C00)
						; |||| |+--- VRAM address increment per CPU read/write of PPUDATA
						; |||| |     (0: add 1, going across; 1: add 32, going down)
						; |||| +---- Sprite pattern table address for 8x8 sprites
						; ||||       (0: &0000; 1: &1000; ignored in 8x16 mode)
						; |||+------ Background pattern table address (0: &0000; 1: &1000)
						; ||+------- Sprite size (0: 8x8 pixels; 1: 8x16 pixels – see PPU OAM#Byte 1)
						; |+-------- PPU master/slave select (always use slave mode on real nes hardware to prevent damage)
						; |          (0: read backdrop from EXT pins; 1: output color on EXT pins)
						; +--------- Vblank NMI enable (0: off, 1: on)

	ppuMask = &2001				; 7654 3210 (write)

						; BGRs bMmG
						; |||| ||||
						; |||| |||+- Greyscale (0: normal color, 1: greyscale)
						; |||| ||+-- 1: Show background in leftmost 8 pixels of screen, 0: Hide
						; |||| |+--- 1: Show sprites in leftmost 8 pixels of screen, 0: Hide
						; |||| +---- 1: Enable background rendering
						; |||+------ 1: Enable sprite rendering
						; ||+------- Emphasize red (green on PAL/Dendy)
						; |+-------- Emphasize green (red on PAL/Dendy)
						; +--------- Emphasize blue

	ppuStatus = &2002			; 7654 3210 (read)

						; VSOx xxxx
						; |||| ||||
						; |||+-++++- (PPU open bus or 2C05 PPU identifier)
						; ||+------- Sprite overflow flag
						; |+-------- Sprite 0 hit flag
						; +--------- Vblank flag, cleared on read

	ppuOamAddr = &2003			; (write) start destination address for sprite data
	ppuOamData = &2004			; (read/write)

	ppuScroll = &2005			; (write)
						; 1st write
						; XXXX XXXX
						; |||| ||||
						; ++++-++++- X scroll bits 7-0 (bit 8 in PPUCTRL bit 0)

						; 2nd write
						; YYYY YYYY
						; |||| ||||
						; ++++-++++- Y scroll bits 7-0 (bit 8 in PPUCTRL bit 1)

	ppuAddr = &2006				; (write)
						; 1st write  2nd write
						; FEDC BA98  7654 3210
						; ..AA AAAA  AAAA AAAA
						;   || ||||  |||| ||||
						;   ++-++++--++++-++++- VRAM address

	ppuData = &2007				; (read/write)

	ppuOamDma = &4014			; (write)
						; FEDC BA98
						; |||| ||||
						; ++++-++++- High byte address of sprite data, write starts 256 byte dma transfer

	apu = &4000				; audio processor

	apuSquare1 = &4000			; todo
	apuSquare2 = &4004
	apuTriangle = &4008
	apuNoise = &400c
	apuDelta = &4010
	apuCtrl = &4015

;-------------------------------------------------------------------------------------------------------------------------------
; joypads
;-------------------------------------------------------------------------------------------------------------------------------

	joypad1 = &4016
	joypad2 = &4017

	joyBtnA			= %10000000
	joyBtnB			= %01000000
	joySelect		= %00100000
	joyStart		= %00010000
	joyUp			= %00001000
	joyDown			= %00000100
	joyLeft			= %00000010
	joyRight		= %00000001


;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
