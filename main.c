#include <arch/zxn.h>           // ZX Spectrum Next architecture specfic functions
#include <z80.h>
#include <im2.h>
#include <intrinsic.h>

#include "Kernel.h"
#include "FrameWork.h"

#include "video.h"

void video_setup(void)
{
    NextReg(0x15,0b00000011);
    NextReg(0x1c,0b00000100);
    NextReg(0x0a,0);
    NextReg(0x0a,255);
    NextReg(0x0a,0);
    NextReg(0x0a,192);

//    NextReg(0x68,0x80)//   ;ula disable
}

uint16_t clearCol = 1;


// ************************************************************************************************************************
//  Main program start
// ************************************************************************************************************************

 uint8_t WalkSprite = 0;
 uint8_t delay = 0;

int  main(void)
{
      // turn layer 2 - not bot bothered about read/write page in to bank 0
    z80_outp(0x123b,0b10);

    NextReg(7,0b11)            // 28mhz
  
    NextReg(0x57,2);          // page in kernel

    InitKernel();
    InitScreens();

    video_setup();
    SetScreens();

    SetUpIRQs();

    SPR_Slot = 4;
    SPR_SelectIndex();
    SPR_TransferDMASprite();

    SPR_X = 100;
    SPR_Y = 60;
    SPRDraw2x2();

    while(1)
    {
        clearCol = 0;
        
        z80_outp(254,(++clearCol & 7));

        DMACls( clearCol);
//        clearCol =(clearCol+1)&7;

        if(++delay == 4)
        {
            delay = 0;
            if(++WalkSprite == 3)
            {
                WalkSprite = 0;
            }
        }

        z80_outp(254,(++clearCol & 7));

        DrawSprite(7,160+16,100-8);
        DrawSprite(6,160,100);
        z80_outp(254,(++clearCol & 7));

        DrawSprite(30,170,10);
        z80_outp(254,(++clearCol & 7));

        DrawSprite(79,180,30);
        DrawSprite(79+1,180+16,30-8);
        DrawSprite(79+2,180+32,30-16);
        DrawSprite(79+3,180+48,30-24);

        z80_outp(254,(++clearCol & 7));

        DrawSpriteFlipped(7,60-16,100-8);
        DrawSpriteFlipped(WalkSprite,50,120);
        DrawSpriteFlipped(6,60,100);
        


        WaitVbl();


        FlipScreens();
        SetScreens();

   }

    return 0;
}
