//
// Kernel functions
//
#ifndef __KERNEL_H__
#define __KERNEL_H__

#include "FrameWork.h"

extern struct sprite_info Sprites[];



struct sprite_info
{
    uint16_t offset;
    uint8_t width,height;
    uint8_t page;
    uint8_t hot_x,hot_y;
    uint8_t padding[1];
};

extern void SetUpIRQs(void) __preserves_regs(b,c,d,e,h,l,iyl,iyh);

extern void DMACls_Window(void);

extern uint8 ReadNextReg(uint16 reg)  __z88dk_callee __preserves_regs(h,l);

extern void WaitVbl(void);

// hardware sprite functions

extern int16_t SPR_X,SPR_Y;
extern uint8_t SPR_Slot;

extern void SPR_SelectIndex(void);
extern void SPRDraw2x2(void);
extern void SPR_TransferDMASprite(void);


// Ddma blitting functions

extern void ZXN_DmaBlitSprite_WIN(void);
extern void ZXN_DmaBlitSprite_BG(void);
extern void ZXN_DmaConvertPhysicalAddr_CLS(void);
extern void ZXN_DmaConvertPhysicalAddr_COPY_BG(void);
extern void ZXN_DmaConvertPhysicalAddr_COPY_WIN(void);

#endif	//__KERNEL_H__



