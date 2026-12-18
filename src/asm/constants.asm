


;-------------------------------------------------------------------------------------------------------------------------------
; game constants
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " constants.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; x and y scroll offsets			amount to scroll the screen to center it, also amount to offset spites to align with this
;-------------------------------------------------------------------------------------------------------------------------------

	xscroll = -36
	yscroll = 8



;-------------------------------------------------------------------------------------------------------------------------------
; default settings
;-------------------------------------------------------------------------------------------------------------------------------

	defaultLives		= 3		; default game settings, also used for demo game
	defaultDifficulty	= 1



;-------------------------------------------------------------------------------------------------------------------------------
; bonus constants (bcd)
;-------------------------------------------------------------------------------------------------------------------------------

	bonusSpecialScore	= 2		; special bonus score 2 * 100,000
	bonusSpecialShield	= 6		; special bonus skull shield lasts 6 levels
	bonusExtraLives		= 2		; extra bonus 2 extra lives
	bonusDiamondLevel	= 6		; level for releasing the diamond (if diamond bonus is enabled)
	bonusDiamondScore	= &10		; diamond bonus score value 10 * 100,000

;-------------------------------------------------------------------------------------------------------------------------------

	;magicNumber		= &6955		; used to detect warm boot

	magicNumber		= 'N' - 'A'

	frame			= 60		; 1 second = 60 * 60Hz vsync frames
	pause			= frame / 2	; 1 second pause = frame / 2
	idle			= frame / 8	; 1 second idle = frame / 8

	spritesTotal		= 5		; total number of sprites in game, 1 for lady bug and 4 for enemies (its probably a bad idea to change this value)

	spritesAnimationTime	= frame * 0.16	; 0.16 seconds time betweeen sprite animation frames

	aiCollisionRange	= 6		; if enemy is this close to ladybug then thats a hit and ladybug must die
	aiRandomRange		= 12		; if enemy is this close to ladybug then choose a random direction instead of the target direction
						; (this will give the player a chance to escape when an enemy is on ladybugs tail)

	escTime			= frame * 2.00	; hold esc for 2.00 seconds to quit game and return back to menu

	levelIntroTime		= pause * 3.00	; 3.00 seconds level intro screen time

	ladybugEntryTime	= pause * 2.40	; 2.40 seconds timer pause while ladybug enters the game

	ladybugDeathTime	= 255		; maximum pause time, ladybug is unpaused at end of death sequence/intro
	ladybugDeathFlashTime	= frame * 0.50	; ladybug flashes for 0.50 seconds during death
	ladybugDeathWaitTime	= frame * 0.80	; ladybug waits as an angel 0.80 seconds before floating

	endLevelTime		= pause * 1.00	; 1.00 seconds pause during end of level sound

	vegetableLadybugTime	= pause * 0.60	; 0.60 second ladybug pause when ladybug collects vegetable
	vegetableEnemyTime	= pause * 6.50	; 6.50 second enemy pause when ladybug collects vegetable

	objectTime		= pause * 0.64	; 0.64 second ladybug and enemy pause while collecting letter and heart object

	gameOverTime		= pause * 3.00	; 3.00 seconds game over screen

	nameRegTimer		= frame * 1.00	; 1.00 second timer tick speed during name entry

	letterBonusTime		= pause * 1.50	; 1.50 seconds pause during letter bonus sound

	bonusTime		= pause * 7.00	; 7.00 seconds special/extra/diamond bonus screen time

	objectModeBlueTime	= pause * 7.00	; 7.00 second blue objects
	objectModeRedTime	= pause * 0.60	; 0.60 second red objects
	objectModeYellowTime	= pause * 2.50	; 2.50 second yellow objects

	objectModeBlue		= 0		; object modes
	objectModeRed		= 1
	objectModeYellow	= 2

	enemyTimerMax		= 87		; enemy timer border tiles 0 to 87 full cycle
	enemyTimerTopLeft	= 78		; enemy timer top left tile for triggering enemy release warning

	enemyTimerSlow		= frame * 0.16	; 0.16 second slow enemy timer tick
	enemyTimerMedium	= frame * 0.10	; 0.10 second medium enemy timer tick
	enemyTimerFast		= frame * 0.06	; 0.06 second fast enemy timer tick

	idleTimeMainMenu	= idle * 22	; main menu on screen 22 seconds before highscores or demo game
	idleTimeScoreTable	= idle * 12	; high scores on screen 12 seconds before returning to main menu

;-------------------------------------------------------------------------------------------------------------------------------
; object positions
;-------------------------------------------------------------------------------------------------------------------------------

	ladybugStartX		= 88		; sprite coordinates for ladybug starting position
	ladybugStartY		= 136

	lowerDiamondX		= 20		; sprite coordinates for diamond available indicator
	lowerDiamondY		= 197

	centerScoreX		= 10		; tile coordinates for vegetable score
	centerScoreY		= 12

	centerBoxX		= 88		; sprite coordinates for center box
	centerBoxY		= 88

	centerBoxUp		= 10 * 23 + 11	; map coordinate for above box center
	centerBoxDown		= 12 * 23 + 11	; map coordinate for below box center
	centerBoxLeft		= 11 * 23 + 10	; map coordinate for left of box center
	centerBoxRight		= 11 * 23 + 12	; map coordinate for right of box center
	centerBoxCenter		= 11 * 23 + 11	; map coordinate for box center

;-------------------------------------------------------------------------------------------------------------------------------
; playerInput bit assignments
;-------------------------------------------------------------------------------------------------------------------------------

	keyBitStart		= %00000001	; internal player control bit
	keyBitLeft		= %00000010
	keyBitDown		= %00000100
	keyBitUp		= %00001000
	keyBitRight		= %00010000
	keyBitEsc		= %00100000



;-------------------------------------------------------------------------------------------------------------------------------
; sprite control bits
;-------------------------------------------------------------------------------------------------------------------------------

	moveUp			= %0000		; bits 0 and 1 control the direction
	moveDown		= %0001
	moveLeft		= %0010
	moveRight		= %0011

	moveStop		= %0100		; bit 2 when set stops the sprite moving
	spriteBlanking		= %1000		; bit 3 when set prevents the sprite being drawn (movement is still processed unless moveStop is also set)



;-------------------------------------------------------------------------------------------------------------------------------
; center bonus vegetable and diamond image tiles
;-------------------------------------------------------------------------------------------------------------------------------

	centerCucumber		= 0
	centerEggplant		= 1
	centerCarrot		= 2
	centerRadish		= 3
	centerParsley		= 4
	centerTomato		= 5
	centerPumpkin		= 6
	centerBambooShoot	= 7
	centerJapaneseRadish	= 8
	centerMushroom		= 9
	centerPotato		= 10
	centerOnion		= 11
	centerChineseCabbage	= 12
	centerTurnip		= 13
	centerGreenChilli	= 14
	centerCelery		= 15
	centerSweetPotato	= 16
	centerHorseradish	= 17
	centerDiamond		= 18



;-------------------------------------------------------------------------------------------------------------------------------
; maze tile codes
;-------------------------------------------------------------------------------------------------------------------------------

	wallSolid		= %11000000	; bits 7,6 = 1,1 solid tile to enemy and ladybug (timer blocks and maze walls)
	wallTurnstile		= %10000000	; bits 7,6 = 1,0 solid tile to enemy only (turnstiles)

	mapTileBlank		= 0		; blank space

	mapTileDot		= 1		; dot

	mapTileTimerTopLeft	= 2		; timer top left
	mapTileTimerTop		= 4		; timer top horizontal
	mapTileTimerTopRight	= 6		; timer top right
	mapTileTimerLeft	= 8		; timer left vertical
	mapTileTimerRight	= 10		; timer right vertical
	mapTileTimerBottomLeft	= 12		; timer bottom left
	mapTileTimerBottom	= 14		; timer bottom horizontal
	mapTileTimerBottomRight	= 16		; timer bottom right

	mapTileTopLeft		= 18		; solid wall top left
	mapTileTopRight		= 19		; solid wall top right
	mapTileBottomLeft	= 20		; solid wall bottom left
	mapTileBottomRight	= 21		; solid wall bottom right
	mapTileVertical		= 22		; solid wall vertical
	mapTileHorizontal	= 23		; solid wall horizontal
	mapTileVerticalD	= 24		; solid wall end down
	mapTileVerticalU	= 25		; solid wall end up
	mapTileHorizontalR	= 26		; solid wall end right
	mapTileHorizontalL	= 27		; solid wall end left

	mapTileTurnstileCV	= 28		; turnstile center vertical
	mapTileTurnstileCH	= 29		; turnstile center horizontal
	mapTileTurnstileV	= 30		; turnstile vertical
	mapTileTurnstileH	= 31		; turnstile horizontal



;-------------------------------------------------------------------------------------------------------------------------------
; main text and special characters
;-------------------------------------------------------------------------------------------------------------------------------

	chrSpace		= &00		; space

	chr0			= &20		; digits
	chr1			= &21
	chr2			= &22
	chr3			= &23
	chr4			= &24
	chr5			= &25
	chr6			= &26
	chr7			= &27
	chr8			= &28
	chr9			= &29

	chrA			= &2a		; letters
	chrB			= &2b
	chrC			= &2d
	chrD			= &2d
	chrE			= &2e
	chrF			= &2f
	chrG			= &30
	chrH			= &31
	chrI			= &32
	chrJ			= &33
	chrK			= &34
	chrL			= &35
	chrM			= &36
	chrN			= &37
	chrO			= &38
	chrP			= &39
	chrQ			= &3a
	chrR			= &3b
	chrS			= &3c
	chrT			= &3d
	chrU			= &3e
	chrV			= &3f
	chrW			= &40
	chrX			= &41
	chrY			= &42
	chrZ			= &43

	chrCopyright		= &44		; copyright
	chrPoint		= &45		; .
	chrPling		= &46		; !
	chrHeart		= &47		; heart

	end			= &ff		; string terminator

;-------------------------------------------------------------------------------------------------------------------------------
; remap ascii to ladybugs custom font
;-------------------------------------------------------------------------------------------------------------------------------

	mapchar ' ', chrSpace
	mapchar '0', '9', chr0
	mapchar 'A', 'Z', chrA
	mapchar '.', chrPoint
	mapchar '!', chrPling
	mapchar 'h', chrHeart
	mapchar 'c', chrCopyright
	mapchar '#', end

;-------------------------------------------------------------------------------------------------------------------------------
; color changing maze objects
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileHeart	= chrHeart		; heart

	mapTileSkull	= mapTileHeart + 1	; skull

	objectTileIndex	= mapTileSkull + 1	; letter object tiles start here

	mapTileS	= objectTileIndex + 0	; S
	mapTileP	= objectTileIndex + 1	; P
	mapTileE	= objectTileIndex + 2	; E
	mapTileC	= objectTileIndex + 3	; C
	mapTileI	= objectTileIndex + 4	; I
	mapTileA	= objectTileIndex + 5	; A
	mapTileL	= objectTileIndex + 6	; L
	mapTileX	= objectTileIndex + 7	; X
	mapTileT	= objectTileIndex + 8	; T
	mapTileR	= objectTileIndex + 9	; R

;-------------------------------------------------------------------------------------------------------------------------------
; top info bonus special and highlighted special
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileSs	= objectTileIndex + 10	; S top info panel SPECIAL
	mapTileSp	= objectTileIndex + 11	; P
	mapTileSe	= objectTileIndex + 12	; E
	mapTileSc	= objectTileIndex + 13	; C
	mapTileSi	= objectTileIndex + 14	; I
	mapTileSa	= objectTileIndex + 15	; A
	mapTileSl	= objectTileIndex + 16	; L

	mapTileSS	= objectTileIndex + 0	; S top info panel highlighted SPECIAL
	mapTileSP	= objectTileIndex + 1	; P
	mapTileSE	= objectTileIndex + 2	; E
	mapTileSC	= objectTileIndex + 3	; C
	mapTileSI	= objectTileIndex + 4	; I
	mapTileSA	= objectTileIndex + 5	; A
	mapTileSL	= objectTileIndex + 6	; L

;-------------------------------------------------------------------------------------------------------------------------------
; top info bonus extra and highlighted extra
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileEe	= objectTileIndex + 17	; E top info panel EXTRA	
	mapTileEx	= objectTileIndex + 18	; X
	mapTileEt	= objectTileIndex + 19	; T
	mapTileEr	= objectTileIndex + 20	; R
	mapTileEa	= objectTileIndex + 21	; A

	mapTileEE	= objectTileIndex + 22	; E top info panel highlighted EXTRA
	mapTileEX	= objectTileIndex + 23	; X
	mapTileET	= objectTileIndex + 24	; T
	mapTileER	= objectTileIndex + 25	; R
	mapTileEA	= objectTileIndex + 26	; A

;-------------------------------------------------------------------------------------------------------------------------------
; top info bonus multiplier and highlighted multiplier
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileMh	= objectTileIndex + 27	; multiplier heart

	mapTileMC1	= objectTileIndex + 28	; multiplier 1
	mapTileMC2	= objectTileIndex + 29	; multiplier 2
	mapTileMC3	= objectTileIndex + 30	; multiplier 3
	mapTileMC5	= objectTileIndex + 31	; multiplier 5
	mapTileMH1	= objectTileIndex + 32	; multiplier highlighted 1
	mapTileMH2	= objectTileIndex + 33	; multiplier highlighted 2
	mapTileMH3	= objectTileIndex + 34	; multiplier highlighted 3
	mapTileMH5	= objectTileIndex + 35	; multiplier highlighted 5

;-------------------------------------------------------------------------------------------------------------------------------
; top info background graphics
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileBonusRL	= objectTileIndex + 36	; bonus red top left
	mapTileBonusRT	= objectTileIndex + 37	; bonus red top
	mapTileBonusRYM	= objectTileIndex + 38	; bonus red yellow top middle
	mapTileBonusYT	= objectTileIndex + 39	; bonus yellow top
	mapTileBonusYCM	= objectTileIndex + 40	; bonus yellow cyan top middle
	mapTileBonusCT	= objectTileIndex + 41	; bonus cyan top
	mapTileBonusCR	= objectTileIndex + 42	; bonus cyan top right

	mapTileBonusRP	= objectTileIndex + 43	; bonus red post left
	mapTileBonusRYP	= objectTileIndex + 44	; bonus red yellow post
	mapTileBonusYCP	= objectTileIndex + 45	; bonus yellow cyan post
	mapTileBonusCP	= objectTileIndex + 46	; bonus cyan post right

	heartAttr	= %00000001
	letterAttr	= %00000001
	skullAttr	= %00000010

;-------------------------------------------------------------------------------------------------------------------------------
; heart and letters with fixed color (used on level intro screen)
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileBlueHeart= objectTileIndex + 12	; blue heart
	mapTileYellowE	= objectTileIndex + 13	; yellow E
	mapTileYellowX	= objectTileIndex + 14	; yellow X
	mapTileYellowT	= objectTileIndex + 15	; yellow T
	mapTileYellowR	= objectTileIndex + 16	; yellow R
	mapTileYellowA	= objectTileIndex + 17	; yellow A

;-------------------------------------------------------------------------------------------------------------------------------

	mapTileBlankObj	= objectTileIndex + 18	; blank object tile used to erase objects from screen



;-------------------------------------------------------------------------------------------------------------------------------
; extra tiles codes
;-------------------------------------------------------------------------------------------------------------------------------

	extraTileDigits		= 0		; digits 0-9 use for score and highscore in lower info panel
	extraTileBlank		= 10		; blank tile (used for leading zero blanking and ladybug logo)
	extraTileDiamond	= 11		; first tile of large diamond (diamond bonus screen)
	extraTileLogo		= 27		; first tile of ladybug logo
	extraTileUpper		= 63		; first tile of upper playfield bonus holders

	extraTileLeafL		= 72		; leaf tiles common to all flowers
	extraTileLeafR		= 73

	extraTileFlower0TL	= 74		; 4 types of flowers
	extraTileFlower0TR	= 75
	extraTileFlower0BL	= 76
	extraTileFlower0BR	= 77

	extraTileFlower1TL	= 78
	extraTileFlower1TR	= 79
	extraTileFlower1BL	= 80
	extraTileFlower1BR	= 81

	extraTileFlower2TL	= 82
	extraTileFlower2TR	= 83
	extraTileFlower2BL	= 84
	extraTileFlower2BR	= 85

	extraTileFlower3TL	= 86
	extraTileFlower3TR	= 87
	extraTileFlower3BL	= 88
	extraTileFlower3BR	= 89



;-------------------------------------------------------------------------------------------------------------------------------
; name registration cursor box tile codes
;-------------------------------------------------------------------------------------------------------------------------------

	registrationTL		= 90		; top left
	registrationTR		= 91		; top right
	registrationBL		= 92		; bottom left
	registrationBR		= 93		; bottom right
	registrationVL		= 94		; vertical left
	registrationVR		= 95		; vertical rigfht
	registrationTH		= 96		; top horizontal
	registrationBH		= 97		; bottom horizontal



;-------------------------------------------------------------------------------------------------------------------------------
; sprite base codes
;-------------------------------------------------------------------------------------------------------------------------------

	spriteVegetables	= 0		; vegetables 0-17
	spriteDiamond		= 18		; diamond 18
	spritePoints		= 19		; object points 19-30
	spriteLadybug		= 31		; ladybug 31-45
	spriteEnemy1		= 46		; enemy1 46-60
	spriteEnemy2		= 61		; enemy2 61-75
	spriteEnemy3		= 76		; enemy3 76-90
	spriteEnemy4		= 91		; enemy4 91-105
	spriteEnemy5		= 106		; enemy5 106-120
	spriteEnemy6		= 121		; enemy6 121-135
	spriteEnemy7		= 136		; enemy7 136-150
	spriteEnemy8		= 151		; enemy8 151-165
	spriteAngel0		= 166		; angel0 166-167
	spriteLowerDiamond	= 168		; lower diamond 168-169
	spriteAngel1		= 170		; angel1 170-171



;-------------------------------------------------------------------------------------------------------------------------------
; tile/sprite sizes and bytes
;-------------------------------------------------------------------------------------------------------------------------------

	mapTileWidth		= 6
	mapTileHeight		= 8
	mapTileBytes		= mapTileHeight * mapTileWidth / 2



;-------------------------------------------------------------------------------------------------------------------------------

	diamondTileWidth	= 8
	diamondTileHeight	= 6
	diamondTileBytes	= diamondTileHeight * diamondTileWidth / 2



;-------------------------------------------------------------------------------------------------------------------------------

	spriteTileWidth		= 10
	spriteTileHeight	= 14
	spriteTileBytes		= spriteTileHeight * spriteTileWidth / 2



;-------------------------------------------------------------------------------------------------------------------------------

	objectTileWidth		= 8
	objectTileHeight	= 8
	objectTileBytes		= objectTileHeight * objectTileWidth / 2



;-------------------------------------------------------------------------------------------------------------------------------

	sprite10x10Width	= 10
	sprite10x10Height	= 10
	sprite10x10Bytes	= sprite10x10Height * sprite10x10Width / 2



;-------------------------------------------------------------------------------------------------------------------------------

	miniFontWidth		= 4
	miniFontHeight		= 8
	miniFontBytes		= miniFontHeight * miniFontWidth / 2



;-------------------------------------------------------------------------------------------------------------------------------
; image base (index) for ladybug, enemies and angel
;-------------------------------------------------------------------------------------------------------------------------------

	imgLadybug		= 0
	imgEnemies		= 1
	imgAngel		= 9


;-------------------------------------------------------------------------------------------------------------------------------
; screen constants
;-------------------------------------------------------------------------------------------------------------------------------

	screenWidth		= 69		; screen is 69 bytes wide (138 pixels)
	screenHeight		= 26		; screen is 26 rows of 8 lines high (208 raster lines)

	screenAddr		= &2000		; screen name table address

						; screen attribute table address
	attributeAddr		= screenAddr + &3c0
	paletteAddr		= &3f00		; palette address

	spriteMin		= 8 * 1		; sprite minimum xy value to keep floating angel within playfield
	spriteMax		= 8 * 21	; sprite maximum xy value to keep floating angel within playfield



;-------------------------------------------------------------------------------------------------------------------------------
; screen character sizes
;-------------------------------------------------------------------------------------------------------------------------------

	column			= 8		; 8 bytes to next column
	chrColumn		= 3 * column	; 24 bytes to next chr column
	chrRow			= 32		; 32 bytes to next chr row



;-------------------------------------------------------------------------------------------------------------------------------
; ula palette color values
;-------------------------------------------------------------------------------------------------------------------------------

	palBlack		= 0 eor 7	; palette color values
	palRed			= 1 eor 7
	palGreen		= 2 eor 7
	palYellow		= 3 eor 7
	palBlue			= 4 eor 7
	palMagenta		= 5 eor 7
	palCyan			= 6 eor 7
	palWhite		= 7 eor 7



;-------------------------------------------------------------------------------------------------------------------------------
; ula palette register index
;-------------------------------------------------------------------------------------------------------------------------------

	pal0			= &00		; palette register index for regular colors
	pal1			= &10
	pal2			= &20
	pal3			= &30
	pal4			= &40
	pal5			= &50
	pal6			= &60
	pal7			= &70

	palMultiplier0		= &80		; palette register index for flashing colors
	palMultiplier1		= &90
	palSpecial0		= &a0
	palSpecial1		= &b0
	palExtra0		= &c0
	palExtra1		= &d0
	palSkull		= &e0
	palObject		= &f0



;-------------------------------------------------------------------------------------------------------------------------------
; draw chr color index
;-------------------------------------------------------------------------------------------------------------------------------

	colorBlack		= 0
	colorRed		= 1
	colorGreen		= 2
	colorYellow		= 3
	colorBlue		= 4
	colorMagenta		= 5
	colorCyan		= 6
	colorWhite		= 7
	colorMultiplier0	= 8
	colorMultiplier1	= 9
	colorSpecial0		= 10
	colorSpecial1		= 11
	colorExtra0		= 12
	colorExtra1		= 13
	colorSkull		= 14
	colorObject		= 15



;-------------------------------------------------------------------------------------------------------------------------------
; pixel mask values for chr colors
;-------------------------------------------------------------------------------------------------------------------------------

	pixelsBlack		= &00		; pixel mask color values used for text drawing and screen erase
	pixelsRed		= &03
	pixelsGreen		= &0c
	pixelsYellow		= &0f
	pixelsBlue		= &30
	pixelsMagenta		= &33
	pixelsCyan		= &3c
	pixelsWhite		= &3f
	pixelsMultiplier0	= &c0
	pixelsMultiplier1	= &c3
	pixelsSpecial0		= &cc
	pixelsSpecial1		= &cf
	pixelsExtra0		= &f0
	pixelsExtra1		= &f3
	pixelsSkull		= &fc
	pixelsObject		= &ff



;-------------------------------------------------------------------------------------------------------------------------------
; define important program areas
;-------------------------------------------------------------------------------------------------------------------------------

	pageZero		= &0000		; variables
	spriteTable		= &0200		; ram copy of sprite data (transferred to ppu via nmi interrupt)
	pageStorage		= &0300		; storage for high score table and user adjustable game settings
	prgRom			= &c000		; nes program rom c000-ffff
	inesHeader		= prgRom - 16	; ines header for emulators
	cpuVectors		= &fffa		; 6502 vectors



;-------------------------------------------------------------------------------------------------------------------------------
; generate image index for sprite sets
;-------------------------------------------------------------------------------------------------------------------------------

	imgVegetables		= 0		; todo
	ImgPoints		= 0		; todo
	ImgLadybugEnemiesAngel	= 0		; todo



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
