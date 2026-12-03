//
// Kernel functions
//
#ifndef __KERNEL_H__
#define __KERNEL_H__

#include "FrameWork.h"


// half row 1
#define VK_CAPS		0
#define VK_Z		1
#define VK_X		2
#define VK_C		3
#define VK_V		4
// half row 2
#define VK_A		5
#define VK_S		6
#define VK_D		7
#define VK_F		8
#define VK_G		9
// half row 3
#define VK_Q		10
#define VK_W		11
#define VK_E		12
#define VK_R		13
#define VK_T		14
// half row 4
#define VK_1		15
#define VK_2		16
#define VK_3		17
#define VK_4		18
#define VK_5		19
// half row 5
#define VK_0		20
#define VK_9		21
#define VK_8		22
#define VK_7		23
#define VK_6		24
// half row 6
#define VK_P		25
#define VK_O		26
#define VK_I		27
#define VK_U		28
#define VK_Y		29
// half row 7
#define VK_ENTER	30
#define VK_L		31
#define VK_K		32
#define VK_J		33
#define VK_H		34
// half row 8
#define VK_SPACE	35
#define VK_SYM		36
#define VK_M		37
#define VK_N		38
#define VK_B		39

extern struct sprite_info Sprites[];

extern uint8_t  COPYDMA_INC_DEC;
extern uint8_t  COPYDMA_TRANSPARENT_COLOUR;
extern uint16_t COPYDMA_ADDR_A15_0;
extern uint8_t  COPYDMA_ADDR_A23_16;
extern int16_t COPYDMA_ROW_LENGTH;
extern uint16_t COPYDMA_A_STRIDE;  
extern  int16_t COPYDMA_NUM_ROWS;
extern uint16_t COPYDMA_WindowX;
extern uint8_t  COPYDMA_WindowY;

struct sprite_info
{
    uint16_t offset;
    uint8_t width,height;
    uint8_t page;
    uint8_t hot_x,hot_y;
    uint8_t padding[1];
};

extern void InitKernel(void);
extern void SetUpIRQs(void) __preserves_regs(b,c,d,e,h,l,iyl,iyh);

extern void DMACls(uint16 index) __z88dk_callee __preserves_regs(a,d,e,iyl,iyh);

extern uint8 ReadNextReg(uint16 reg)  __z88dk_callee __preserves_regs(h,l);

extern void WaitVbl(void);

extern int16_t SPR_X,SPR_Y;
extern uint8_t SPR_Slot;
extern void SPR_SelectIndex(void);
extern void SPRDraw2x2(void);
extern void SPR_TransferDMASprite(void);

extern  void ZXN_DmaBlitSprite(void);
extern void  ZXN_Make_Physical(struct sprite_info *ptr);




#endif	//__KERNEL_H__



