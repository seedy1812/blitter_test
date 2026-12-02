
    SECTION PAGE_02_KERNEL_CODE

    PUBLIC  _InitKernel
    PUBLIC  _ReadNextReg
    PUBLIC  _DMACls

    PUBLIC _DrawSprite
    PUBLIC _DrawSpriteFlipped
    PUBLIC _ZXN_Break
    PUBLIC convert_page_to_physical
    PUBLIC convert_bank_to_physical

    EXTERN _Sprites

    include "includes/zx_next.asm"





_ZXN_Break:
    db 0xFD,0x00
    ret

; ******************************************************************************************************************************
;   Init the Kernel
; ******************************************************************************************************************************
_InitKernel:
    ld a, 0
        nextreg $69,%10000000       ; Layer 2 on


    ret


; ******************************************************************************
; ******************************************************************************
_DMACls:
    pop     hl          ; get return address
    pop bc              ; get colour
    ld a,c
    ld      (DMAClsProg_Fill),a
    push    hl          ; push return address back
DoDMACls:
    ld  hl,DMAClsProg

 	ld      b,ENDDMACls - DMAClsProg
	ld      c,Z80DMAPORT
    otir
    ret


DMAClsProg:
	db 0x83,0xc3

	db $05                      ; WR0: A to B (fill mode never reads port A)
    db $14,$10                  ; WR1, WR2: memory, increment
    db $A1                      ; WR4: continuous, port B address follows

	db $82                      ; WR5: stop at the end


	db 0xe3						; row length all 256 bytes across
DMAClsProg_Width:
	dw 256

	db 0xe7						; num rows = 192
DMAClsProg_Height:
	dw 192

	db 0xf7
DMAClsProg_Fill:
    db  1					; set fill colour

	db 0xdf,_DMA_PHYSICAL|_DMA_TWO_D|_DMA_FILL|_DMA_XY|_DMA_HIDDEN
DMAClsProg_X:
	dw 0
DMAClsProg_Y:
	db 0

	db      0xcf                 ; R6 - Load
	db      0x87  				; R6 - enable DMA;
ENDDMACls:




; ******************************************************************************************************************************
; ******************************************************************************************************************************
; ******************************************************************************************************************************
;       Kernel Data
; ******************************************************************************************************************************
; ******************************************************************************************************************************
; ******************************************************************************************************************************
DMASpriteCopyProg:
        db 0xC3          ; R6-RESET DMA
        db 0xC7          ; R6-RESET PORT A Timing
        db 0xCB          ; R6-SET PORT B Timing same as PORT A

        db 0x7D          ; R0-Transfer mode, A -> B
DMASpSrc:
        dw 0x1234        ; R0-Port A, Start address               (source address)
DMASpLen:    
        dw 240          ; R0-Block length                        (length in bytes)

        db 0x54          ; R1-Port A address incrementing, variable timing
        db 0x02          ; R1-Cycle length port A
      
        db 0x78          ; R2-Port B address fixed, variable timing Write to a "PORT"
        db 0x02          ; R2-Cycle length (2) port B
      
        db 0xAD          ; R4-Continuous mode  (use this for block tansfer)
DMASpDest:
        dw 0x0057        ; R4-Dest address (Sprite DATA)          (destination port)
          
        db 0x82          ; R5-Restart on end of block, RDY active LOW
     
        db 0xCF          ; R6-Load
        db 0xB3          ; R6-Force Ready
        db 0x87          ; R6-Enable DMA
ENDSPDMA:
        defc    DMASPCOPYSIZE   = ENDSPDMA-DMASpriteCopyProg





; ******************************************************************************
; Writable DMA Program
; ******************************************************************************
DMACopyProg:
            db  0xC3             ; R6-RESET DMA
            db  0xC7             ; R6-RESET PORT A Timing
            db  0xCB             ; R6-SET PORT B Timing same as PORT A
        
            db  0x7D             ; R0-Transfer mode, A -> B
DMASrc:     dw  0x0000           ; R0-Port A, Start address      (source address)
DMALen:     dw  6912            ; R0-Block length           (length in bytes)
        
            db  0x54             ; R1-Port A address incrementing, variable timing
            db  0x02             ; R1-Cycle length port A
                
            db  0x50             ; R2-Port B address fixed, variable timing
            db  0x02             ; R2-Cycle length port B
                
            db  0xAD             ; R4-Continuous mode  (use this for block tansfer)
DMADest:    dw  0x4000           ; R4-Dest address           (destination address)
                
            db  0x82             ; R5-Restart on end of block, RDY active LOW
            
            db  0xCF             ; R6-Load
            db  0xB3             ; R6-Force Ready
            db  0x87             ; R6-Enable DMA
ENDDMA:

            defc DMASIZE = ENDDMA-DMACopyProg



_ReadNextReg:
    pop hl
    pop bc
    ld a,c
    push hl
    call ReadNextReg
    ld l,a
    ret

ReadNextReg:
    push bc
    ld      bc,0x243b    ; select NEXT register
    out     (c),a
    inc     b           ; 0x253b to access (read or write) value
    in      a,(c)
    pop     bc
    ret



_DrawSprite:
    pop     hl          ; get return address
    pop     bc          ; get sprite index
    pop     de          ; get X

    ld      (COPYDMA_WindowX),de
    pop     de          ; get Y
    ld      a,e
    ld      (COPYDMA_WindowY),a

    push    hl          ; push return address back

    push de

    ld a, MMU_0
    call ReadNextReg
    push af

    ld a, MMU_1
    call ReadNextReg
    push af

    NextReg MMU_0,INCBIN_PAGE
    NextReg MMU_1,INCBIN_PAGE+1

    ld hl,_Sprites

    ld d,c
    ld e,4
    mul d,e
    add hl,de

    ; get the address of the sprite innfo
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl

    ; save offset 64k
    push de

    ; get width
    ld d,0
    ld e,(hl)
    inc hl

    ld (COPYDMA_ROW_LENGTH),de
    ld (COPYDMA_A_STRIDE),de

    ; height
    ld e,(hl)
    inc hl
    ld (COPYDMA_NUM_ROWS),de

    pop hl

    pop af
    NextReg MMU_1,a

    pop af
    NextReg MMU_0,a

    ; if 16 k pag ethen all is fine ?

    ld a, INCBIN_PAGE
	call convert_page_to_physical
	ld (COPYDMA_ADDR_A23_16),a
	ld (COPYDMA_ADDR_A15_0),hl

    pop de
quick_exit:
    ld a, _DMA_WR1_INC_MEMORY
    ld (COPYDMA_INC_DEC),a

DoDrawSprite:
    ld  hl,DMASprite                  
    ld  bc,+(DMASpriteEnd-DMASprite)*256 + Z80DMAPORT 
    otir


    ret

DMASprite:

    db $83,$C3               ; stop, reset

COPYDMA_INC_DEC:
    db $54                  ; WR1: memory, increment  $04 for decrement
    db $50                  ; WR2: memory, increment

    db $A1                  ; WR4: continuous, no address (X,Y gives it)
    db $82                  ; WR5: stop at the end

    db $F3
COPYDMA_TRANSPARENT_COLOUR:
    db $1                  ; transparent byte

    db $1D                  ; WR0: A to B, port A address, no length
COPYDMA_ADDR_A15_0:
    dw $c002                ;   bits 15:0 of $090000

    db $D7
COPYDMA_ADDR_A23_16:
    db $07                  ; port address A bits 23:16: $0B8000 + ...

    db $e3
COPYDMA_ROW_LENGTH:
    dw 16                   ; row length: how wide to draw

    db $EB
COPYDMA_A_STRIDE:  
    dw 16                  ; port A stride: how wide is the image

    db $e7
COPYDMA_NUM_ROWS:
    dw 32                   ; number of rows to copy

    db $DF  ,_DMA_PHYSICAL|_DMA_TWO_D|_DMA_TRANSPARENT|_DMA_XY |_DMA_HIDDEN                   ; mode flags, then X and Y
COPYDMA_WindowX:
    dw 64
COPYDMA_WindowY:
    db 32
    
	db $cf             ; R6 - Load
	db $87             ; R6 - enable DMA;

DMASpriteEnd:

; The physical address is {extended bits 5:0, start address 15:0}, 22
;  bits. Bits 7:6 of the extended byte are dropped. How much of the range
;  is there depends on the board's SRAM:
;
;    Issue 5  4 MB  $000000-$3FFFFF
;    Issue 4  2 MB  $000000-$1FFFFF (bit 21 is dropped: higher addresses
;                   wrap)
;    Issue 2  1 MB  $000000-$0FFFFF, or $1FFFFF with the 2 MB expansion
;
;  A 16K RAM bank is at $40000 + bank x $4000 (bank 0 at $40000). Banks 5
;  and 7 are in block RAM, so a physical transfer to their SRAM addresses
;  does not reach the ULA screen. Use ordinary (MMU) addresses for them.


;   - 16K bank n is at physical address $40000 + n * $4000, and 8K page n at
;     $40000 + n * $2000.

; a is page
; hl is offset from page
convert_page_to_physical:

	ld d,a 
	ld e,$20
	mul de

    ld a,h
    add de,a

	ld a,$04
	add a,d

    ld h,e

	ret

; a is bank
; hl is offset from bank
convert_bank_to_physical:
	ld d,a 
	ld e,$40
	mul de

    ld a,h
    add de,a

	ld a,$04
	add a,d

	ld h,e
	ret

_DrawSpriteFlipped:
    pop     hl          ; get return address
    pop     bc          ; get sprite index
    ld a,c
    ld (temp_index),a
    pop     bc          ; get X
    pop     de          ; get Y
    ld      a,e
    ld      (COPYDMA_WindowY),a

    push    hl          ; push return address back

    push de

    ld a, MMU_0
    call ReadNextReg
    push af

    ld a, MMU_1
    call ReadNextReg
    push af

    NextReg MMU_0,INCBIN_PAGE
    NextReg MMU_1,INCBIN_PAGE+1

    ld a,(temp_index)
    ld hl,_Sprites
temp_index: equ $+1
    ld d,0
    ld e,4
    mul d,e
    add hl,de

    ; get the address of the sprite info
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl

    push de

    ; get width
    ld d,0
    ld e,(hl)
    inc hl

    ld a,e
    add bc,a
    ld (COPYDMA_WindowX),bc

    ld (COPYDMA_ROW_LENGTH),de
    ld (COPYDMA_A_STRIDE),de

    ; point to last pixel on the line
    ld a,e
    dec a

    ; height
    ld e,(hl)
    inc hl
    ld (COPYDMA_NUM_ROWS),de

    pop hl
    add hl,a

    pop af
    NextReg MMU_1,a
    pop af
    NextReg MMU_0,a


    ld a, INCBIN_PAGE
	call convert_page_to_physical
	ld (COPYDMA_ADDR_A23_16),a
	ld (COPYDMA_ADDR_A15_0),hl

    pop de
flip_quick_exit:

    ld a, _DMA_WR1_DEC_MEMORY              ;WR0 :decrement , memory
    ld (COPYDMA_INC_DEC),a

    jp DoDrawSprite


_EndKernel:


