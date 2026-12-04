//
// Kernel functions
//
#ifndef __KERNEL_H__
#define __KERNEL_H__

#include "FrameWork.h"

extern struct sprite_info Sprites[];

extern uint8_t  COPYDMA_INC_DEC;
extern uint8_t  COPYDMA_TRANSPARENT_COLOUR;
extern uint16_t COPYDMA_ADDR_A15_0;
extern uint8_t  COPYDMA_ADDR_A23_16;
extern int16_t  COPYDMA_ROW_LENGTH;
extern uint16_t COPYDMA_A_STRIDE;  
extern int16_t  COPYDMA_NUM_ROWS;
extern uint8_t  COPYDMA_Flags;
extern uint16_t COPYDMA_WindowX;
extern uint8_t  COPYDMA_WindowY;

extern uint16_t  DMAClsProg_Width;
extern uint16_t  DMAClsProg_Height;
extern uint8_t   DMAClsProg_FillColor;
extern uint16_t  DMAClsProg_X;
extern uint8_t   DMAClsProg_Y;

extern uint16_t WINDOWDMA_ADDR_A15_0;
extern uint8_t  WINDOWDMA_ADDR_A23_16;
extern uint16_t WINDOWDMA_B_STRIDE;

struct sprite_info
{
    uint16_t offset;
    uint8_t width,height;
    uint8_t page;
    uint8_t hot_x,hot_y;
    uint8_t padding[1];
};

extern void SetUpIRQs(void) __preserves_regs(b,c,d,e,h,l,iyl,iyh);

extern void DMACls(void);

extern uint8 ReadNextReg(uint16 reg)  __z88dk_callee __preserves_regs(h,l);

extern void WaitVbl(void);

// hardware sprite functions

extern int16_t SPR_X,SPR_Y;
extern uint8_t SPR_Slot;

extern void SPR_SelectIndex(void);
extern void SPRDraw2x2(void);
extern void SPR_TransferDMASprite(void);


// Ddma blitting functions

extern void ZXN_DmaBlitSprite(void);
extern void ZXN_DmaConvertPhysicalAddr(void);

extern void ZXN_Make_Physical(struct sprite_info *ptr);

extern void ZXN_Dma_UseBackBuffer(void);
extern void ZXN_Dma_UseWindow(void);


#endif	//__KERNEL_H__



