#ifndef _DDMA_SPRITE_H_DEFINED

#define _DDMA_SPRITE_H_DEFINED

#include "Kernel.h"

extern uint8_t  COPYDMA_WIN_INC_DEC;
extern uint8_t  COPYDMA_WIN_TRANSPARENT_COLOUR;
extern uint16_t COPYDMA_WIN_ADDR_A15_0;
extern uint8_t  COPYDMA_WIN_ADDR_A23_16;
extern uint16_t COPYDMA_WIN_ADDR_B15_0;
extern uint8_t  COPYDMA_WIN_ADDR_B23_16;
extern int16_t  COPYDMA_WIN_ROW_LENGTH;
extern uint16_t COPYDMA_WIN_A_STRIDE;  
extern uint16_t COPYDMA_WIN_B_STRIDE;  
extern int16_t  COPYDMA_WIN_NUM_ROWS;
extern uint8_t  COPYDMA_WIN_FLAGS;

extern uint16_t  DMAClsProg_Win_Width;
extern uint16_t  DMAClsProg_Win_Height;
extern uint8_t   DMAClsProg_Win_FillColor;
extern uint16_t  DMAClsProg_Win_X;
extern uint8_t   DMAClsProg_Win_Y;
extern uint16_t  DMAClsProg_Win_B15_0;
extern uint8_t   DMAClsProg_Win_B23_16;
extern uint16_t  DMAClsProg_Win_B_STRIDE;

extern uint8_t ZXN_Window[];


#define SF_Layer2       (1<<0)
#define SF_Transparent  (1<<1)
#define SF_Hidden       (1<<2)

struct ZXN_DmaSource
{
    uint16_t    offset;
    uint8_t     page;
    uint16_t    width,height;
    uint8_t     flags;
    uint8_t     transparentIndex;
} ;

struct ZXN_Rect
{
    uint8_t x,y;
    uint8_t w,h;
};

#define ZXN_DMA_FLAGS_PHYSICAL    (1<<0)            // 24-bit physical addresses, no paging
#define ZXN_DMA_FLAGS_TWO_D       (1<<1)            // rows, with a stride on each side
#define ZXN_DMA_FLAGS_TRANSPARENT (1<<2)            // don't write the transparent byte (0xF3)
#define ZXN_DMA_FLAGS_FILL        (1<<3)            // write the fill value (0xF7), read nothing
#define ZXN_DMA_FLAGS_XY          (1<<4)            // Layer 2 X,Y destination follows
#define ZXN_DMA_FLAGS_HIDDEN      (1<<5)            // with XY: the screen in NextReg 0x13

#define _DMA_WR1_INC_MEMORY 0x54
#define _DMA_WR1_DEC_MEMORY _DMA_WR1_INC_MEMORY ^ 0x10

extern void ZXN_BlitSprite(uint8_t PageMMU, uint16_t index, uint8_t flipped,  int16_t x, int16_t y,struct ZXN_DmaSource *dest);

extern void ZXN_Clear(struct ZXN_DmaSource *dest , uint8_t value);
extern void ZXN_ClearRegion(struct ZXN_DmaSource *dest , uint8_t value, struct ZXN_Rect *window );
extern void ZXN_ClearRemaining(struct ZXN_DmaSource *dest,uint16 width , uint16 height);


extern void ZXN_BlitSpriteSource(struct ZXN_DmaSource *source,uint8_t flipped, int16_t x , int16_t y,struct ZXN_DmaSource *dest );

extern void ZXN_UseHidden(struct ZXN_DmaSource *source, uint16_t width, uint16_t height);
extern void ZXN_UseWindow(struct ZXN_DmaSource *source,uint16_t width ,uint16_t height , uint8_t page , uint16_t offset);



extern void FlipSprite(uint8_t MMUpage,uint16_t spriteIndex);

#endif
