        SECTION PAGE_02_KERNEL_CODE
        PUBLIC  _SPR_SelectIndex
        PUBLIC  _SPRDraw2x2
        PUBLIC  _SPR_TransferDMASprite

        PUBLIC _SPR_X,_SPR_Y,_SPR_Pal,_SPR_Slot


        EXTERN _ZXN_Window
        EXTERN convert_page_to_physical

        include "includes/zx_next.asm"

_SPR_X: dw 0
_SPR_Y: dw 0
_SPR_Pal: db 0
_SPR_Slot: db 0

SPRITE_STATUS_SLOT_SELECT      	equ $303B

_SPR_SelectIndex:
        ld a,(_SPR_Slot)
        nextreg SPRITE_NUMBER,a
        ld bc,SPRITE_STATUS_SLOT_SELECT 
        out(c),a

        ret

_SPRDraw2x2:
;;; TL
        ld hl,(_SPR_X)

        ld a,l
        nextreg $35,a

        ld a,0
        ld a,(_SPR_Pal)
        and $0f
        swapnib
        ld b,a
        ld a,1
        and h
        or b
        nextreg $37,a

        ld a,(_SPR_Y)
        nextreg $36,a

        ld a,(_SPR_Slot)
;        rrc a                  ; fpr 4 bit sprites
        ld l,a
        or %11000000
        nextreg $38,a

        ld a,l
        and %01000000
        ld l,a
        ld a,1
        and h
        or l
        nextreg $79,a
;TR
        nextreg $35,16
        nextreg $36,0
        nextreg $37,1
        nextreg $38,%11000010
        nextreg $79,%01000001
;BL
        nextreg $35,0
        nextreg $36,16
        nextreg $37,1
        nextreg $38,%11000001
        nextreg $79,%01000001

;BR
        nextreg $35,16
        nextreg $36,16
        nextreg $37,1
        nextreg $38,%11000011
        nextreg $79,%01000001

        ret

;------------------------------------------------------------------------------
; hl = source
; a = page
;------------------------------------------------------------------------------
_SPR_TransferDMASprite:
    di
        ld a, 40
        ld hl, _ZXN_Window

        push hl
        push af

        call convert_page_to_physical

        ld (COPYDMA_ADDR_A15_0),hl
        ld (COPYDMA_ADDR_A23_16),a
        
        ld hl,DMACodeS
        ld b,DMACode_End-DMACodeS
        ld c,ZXN_DMA_PORT
        otir

        pop af
        pop hl
        add hl,16

        call convert_page_to_physical

        ld (COPYDMA_ADDR_A15_0),hl
        ld (COPYDMA_ADDR_A23_16),a
        ld hl,DMACodeS
        ld b,DMACode_End-DMACodeS
        ld c,ZXN_DMA_PORT
        otir


    ei
    ret

DMACodeS:
        db 0x83,0xc3
//        db $83                          ; DMA_DISABLE

        db $1D                          ; WR0: A to B, port A address, no length
COPYDMA_ADDR_A15_0:
        dw $c002                        ; bits 15:0 of $090000

        db $D7
COPYDMA_ADDR_A23_16:
        db $07                          ; port address A bits 23:16: $0B8000 + ...

        db $54                          ; R1-read A time byte, increment, to memory
        db 2                            ; R1-Cycle length port A

        db $68                          ; R2-write B time byte, I/O fixed
        db 2                            ; R2-Cycle length port B

        db $e3
        dw 16                       ; length

        db $eb
        dw 32                       ; port A stride: how wide is the image

        db $e7
        dw 32                       ; number of rows to copy

        db $82                          ; R5-Stop on end of block, RDY active LOW

        db $DF,_DMA_PHYSICAL|_DMA_TWO_D ; mode flags, then X and Y

        db %10101101                    ; R4-Continuous mode (use this for block
                                        ; transfer), write dest adress
        dw SPRITE_IMAGE_PORT            ; R4-Dest address (destination address)
 
 
        db $cf                          ; R6-Load
        db $87                          ; R6-Enable DMA
DMACode_End:


