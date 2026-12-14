!dp = $0000
!addr = $0000
!bank = $800000
!sa1 = 0
if read1($00FFD5) == $23
	sa1rom
	!dp = $3000
	!addr = $6000
	!bank = $000000
	!sa1 = 1
endif

macro define_sprite_table(name, addr, addr_sa1)
	if !sa1 == 0
		!<name> = <addr>
	else
		!<name> = <addr_sa1>
	endif
endmacro
;sprite tool / pixi defines
%define_sprite_table("D8", $D8, $3216)
%define_sprite_table("14D4", $14D4, $3258)

!Scratchram_YPos16Bit = $04
	;^[2 bytes] A scratch RAM containing the 16-bit Y position relative to the screen.
	; Must be an 8-bit address ($00-$FF). Most likely you don't need to change this.

org $01BEE7
	autoclean JML WandWrapFix
	
freecode

WandWrapFix:
	.Get16BitYPos
		LDA !D8,x		;Get 16-bit Y pos
		SEC
		SBC $1C
		STA.b !Scratchram_YPos16Bit
		LDA !14D4,x
		SBC $1D
		STA.b !Scratchram_YPos16Bit+1
	.CheckOffScrnVertically
		REP #$20		;Place wand where the Magikoopa's hand is at
		LDA.b !Scratchram_YPos16Bit	;\If wand is offscreen vertically, simply don't draw
		CLC
		ADC #$0010
		CMP #$FFF8
		BMI .NoDraw
		CMP.w #$00E0-1
		BPL .NoDraw
	.SetGFXYPos
		SEP #$20
		STA $0309|!addr,y
	.NoDraw
	.Done
		SEP #$20
		JML $01BEF2|!bank