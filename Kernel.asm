
    SECTION PAGE_02_KERNEL_CODE

    PUBLIC  _ReadNextReg
    PUBLIC  _DMACls

    PUBLIC _ZXN_Break
    PUBLIC convert_page_to_physical
    PUBLIC convert_bank_to_physical


    PUBLIC _COPYDMA_INC_DEC
    PUBLIC _COPYDMA_TRANSPARENT_COLOUR
    PUBLIC _COPYDMA_ADDR_A15_0
    PUBLIC _COPYDMA_ADDR_A23_16
    PUBLIC _COPYDMA_ROW_LENGTH
    PUBLIC _COPYDMA_A_STRIDE
    PUBLIC _COPYDMA_NUM_ROWS
    PUBLIC _COPYDMA_Flags
    PUBLIC _COPYDMA_WindowX
    PUBLIC _COPYDMA_WindowY

    PUBLIC _WINDOWDMA_ADDR_A15_0
    PUBLIC _WINDOWDMA_ADDR_A23_16
    PUBLIC _WINDOWDMA_B_STRIDE

    PUBLIC _DMAClsProg_Width
    PUBLIC _DMAClsProg_Height
    PUBLIC _DMAClsProg_FillColor
    PUBLIC _DMAClsProg_X
    PUBLIC _DMAClsProg_Y

    PUBLIC  _ZXN_DmaBlitSprite
    PUBLIC  _ZXN_DmaConvertPhysicalAddr
    PUBLIC  _ZXN_Dma_UseBackBuffer
    PUBLIC  _ZXN_Dma_UseWindow

    EXTERN _Sprites

    include "includes/zx_next.asm"

_ZXN_Break:
    db 0xFD,0x00
    ret

; ******************************************************************************
; ******************************************************************************
_DMACls:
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
_DMAClsProg_Width:
	dw 256

	db 0xe7						; num rows = 192
_DMAClsProg_Height:
	dw 192

	db 0xf7
_DMAClsProg_FillColor:
    db  1					; set fill colour

	db 0xdf,_DMA_PHYSICAL|_DMA_TWO_D|_DMA_FILL|_DMA_XY|_DMA_HIDDEN
_DMAClsProg_X:
	dw 0
_DMAClsProg_Y:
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

_ZXN_DmaBlitSprite:
    ld  hl,DMASprite                  
    ld  bc,+(DMASpriteEnd-DMASprite)*256 + Z80DMAPORT 
    otir
    ret

DMASprite:

    db $83,$C3               ; stop, reset

_COPYDMA_INC_DEC:
    db $54                  ; WR1: memory, increment  $04 for decrement
    db $50                  ; WR2: memory, increment

    db $A1                  ; WR4: continuous, no address (X,Y gives it)
    db $82                  ; WR5: stop at the end

    db $F3
_COPYDMA_TRANSPARENT_COLOUR:
    db $1                  ; transparent byte

    db $1D                  ; WR0: A to B, port A address, no length
_COPYDMA_ADDR_A15_0:
    dw $c002                ;   bits 15:0 of $090000

    db $D7
_COPYDMA_ADDR_A23_16:
    db $07                  ; port address A bits 23:16: $0B8000 + ...

    db $e3
_COPYDMA_ROW_LENGTH:
    dw 16                   ; row length: how wide to draw

    db $EB
_COPYDMA_A_STRIDE:  
    dw 16                  ; port A stride: how wide is the image

    db $e7
_COPYDMA_NUM_ROWS:
    dw 32                   ; number of rows to copy

    db $DF  
_COPYDMA_Flags:
    db _DMA_PHYSICAL|_DMA_TWO_D|_DMA_TRANSPARENT|_DMA_XY |_DMA_HIDDEN                   ; mode flags, then X and Y
_COPYDMA_WindowX:
    dw 64
_COPYDMA_WindowY:
    db 32
    
	db $cf             ; R6 - Load
	db $87             ; R6 - enable DMA;

DMASpriteEnd:


_ZXN_Dma_UseBackBuffer:
    push hl
    ld hl, _COPYDMA_Flags
    set _DMA_BIT_TRANSPARENT,(hl)
    pop hl
    ret

_ZXN_Dma_UseWindow:

    push hl
    ld hl, _COPYDMA_Flags
    res _DMA_BIT_TRANSPARENT,(hl)
 
	ld a,(_WINDOWDMA_ADDR_A23_16)
	ld hl,(_WINDOWDMA_ADDR_A15_0)
 	call convert_page_to_physical
	ld (_WINDOWDMA_ADDR_A23_16),a
	ld (_WINDOWDMA_ADDR_A15_0),hl

    ld  hl,WINDOWSprite                  
    ld  bc,+(WINDOWSpriteEnd-WINDOWSprite)*256 + Z80DMAPORT 
    otir
    pop hl

    ret


WINDOWSprite:
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
;??????????????????????????????????????????????????????????
    db $83               ; stop

    db $1D                  ; WR0: ABto B, port A address, no length
_WINDOWDMA_ADDR_A15_0:
    dw $c002                ;   bits 15:0 of $090000

    db %10101101
_WINDOWDMA_ADDR_A23_16:
    db $07                  ; port address B bits 23:16: $0B8000 + ...

    db $EF
_WINDOWDMA_B_STRIDE:  
    dw 16                  ; port B stride: how wide is the image

	db $cf             ; R6 - Load

WINDOWSpriteEnd:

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


_ZXN_DmaConvertPhysicalAddr:
	ld a,(_COPYDMA_ADDR_A23_16)
	ld hl,(_COPYDMA_ADDR_A15_0)
 	call convert_page_to_physical
	ld (_COPYDMA_ADDR_A23_16),a
	ld (_COPYDMA_ADDR_A15_0),hl
    ret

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


_EndKernel:


