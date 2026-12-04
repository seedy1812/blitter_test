
    defc MMU_0              = 0x50
    defc MMU_1              = 0x51
    defc Z80DMAPORT  		= 107				; DMA port

    defc _DMA_BIT_PHYSICAL    = 0       ; 24-bit physical addresses, no paging
    defc _DMA_BIT_TWO_D       = 1       ; rows, with a stride on each side
    defc _DMA_BIT_TRANSPARENT = 2       ; don't write the transparent byte (0xF3)
    defc _DMA_BIT_FILL        = 3       ; write the fill value (0xF7), read nothing
    defc _DMA_BIT_XY          = 4       ; Layer 2 X,Y destination follows
    defc _DMA_BIT_HIDDEN      = 5       ; with XY: the screen in NextReg 0x13

    defc _DMA_PHYSICAL    = 1<<_DMA_BIT_PHYSICAL          ; 24-bit physical addresses, no paging
    defc _DMA_TWO_D       = 1<<_DMA_BIT_TWO_D             ; rows, with a stride on each side
    defc _DMA_TRANSPARENT = 1<<_DMA_BIT_TRANSPARENT       ; don't write the transparent byte (0xF3)
    defc _DMA_FILL        = 1<<_DMA_BIT_FILL              ; write the fill value (0xF7), read nothing
    defc _DMA_XY          = 1<<_DMA_BIT_XY                ; Layer 2 X,Y destination follows
    defc _DMA_HIDDEN      = 1<<_DMA_BIT_HIDDEN            ; with XY: the screen in NextReg 0x13

    defc _DMA_WR1_INC_MEMORY = $54
    defc _DMA_WR1_DEC_MEMORY = _DMA_WR1_INC_MEMORY ^ 0x10


    defc INCBIN_PAGE = 30


SPRITE_IMAGE_PORT              equ $5b
ZXN_DMA_PORT                   equ $6B         ; ZXN DMA native mode port
SPRITE_NUMBER		 	       equ $34



;
