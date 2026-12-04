#ifndef _DDMA_SPRITE_H_DEFINED

#define _DDMA_SPRITE_H_DEFINED

#define _DMA_WR1_INC_MEMORY 0x54
#define _DMA_WR1_DEC_MEMORY _DMA_WR1_INC_MEMORY ^ 0x10


extern void ZXN_BlitSprite(uint8_t PageMMU, uint16_t index, uint8_t flipped,  int16_t x, int16_t y);

#endif
