#include <arch/zxn.h>           // ZX Spectrum Next architecture specfic functions
#include <z80.h>
#include <im2.h>
#include <intrinsic.h>

#include "Kernel.h"
#include "FrameWork.h"

#include "video.h"
#include "ddma_sprite.h"

void video_setup(void)
{
    NextReg(0x69,0x80);       // Layer 2 on

    NextReg(0x15,0b00000011);
    NextReg(0x1c,0b00000100);
    NextReg(0x0a,0);
    NextReg(0x0a,255);
    NextReg(0x0a,0);
    NextReg(0x0a,192);

//    NextReg(0x68,0x80)//   ;ula disable
}

uint16_t clearCol = 1;

#define TILE_WIDTH 32
#define TILE_HEIGHT 16

#define ISO_X(x,y) (x-y) *TILE_WIDTH/2 +256/2-32+8
#define ISO_Y(x,y) (x+y) *TILE_HEIGHT/2 +128 -16

void DrawFloor(uint8_t width,uint8_t depth, uint8_t tile)
{
        tile+= 33; // floor tile
        int8 x,y;

        depth = 8;
        width = 8;

        for(y = -depth/2;y< depth/2;y++)
        {
            for(x = -width/2;x< width/2;x++)
            {
                ZXN_BlitSprite(30,tile,0,ISO_X(x,y) , ISO_Y(x,y));
            }
        }

}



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

    ZXN_Dma_UseBackBuffer();

    while(1)
    {
        clearCol = 0;
        
        z80_outp(254,(++clearCol & 7));

        DMAClsProg_FillColor = clearCol;
        DMACls();
//        clearCol =(clearCol+1)&7;

        if(++delay == 4)
        {
            delay = 0;
            if(++WalkSprite == 3)
            {
                WalkSprite = 0;
            }
        }

        #define D_Y -15


        z80_outp(254,(++clearCol & 7));
#if 0
        ZXN_BlitSprite(30, 69, 0, -8, -8);
        ZXN_BlitSprite(30, 69, 1, 256-8, -8);

        ZXN_BlitSprite(30, 69, 1, 256-8, 100);
        ZXN_BlitSprite(30, 69, 0, -8, 100);

        ZXN_BlitSprite(30, 69, 1, -8, 192-16);
        ZXN_BlitSprite(30, 69, 0, 256-8, 192-16);
#else


        ZXN_BlitSprite(30, 69, 1, -8, 60);
        ZXN_BlitSprite(30, 69, 0, 256-24, 60);

        ZXN_BlitSprite(30, 69, 1, 128, 60);


        ZXN_BlitSprite(30, 69, 0, 128, 120);

        ZXN_BlitSprite(30, 69, 1, 256-24, 120);
        ZXN_BlitSprite(30, 69, 0, -8, 120);


        ZXN_BlitSprite(30, 22, 1, -4, -4);
        ZXN_BlitSprite(30, 22, 1, -4, 192-20);

        ZXN_BlitSprite(30, 22, 0, 256-20, -4);
        ZXN_BlitSprite(30, 22, 0, 256-20, 192-20);

#endif

//        ZXN_BlitSprite(30, 10, 0, 256-8, 20);
#if 0


        ZXN_BlitSprite(30, 45, 0, 128, 140);
        ZXN_BlitSprite(30, 47, 1,  150, 160);

        ZXN_BlitSprite(30, 45, 0, 190, 192-8);


        z80_outp(254,(++clearCol & 7));

        ZXN_BlitSprite(30,44+WalkSprite,1,200,10);
        z80_outp(254,(++clearCol & 7));

        COPYDMA_TRANSPARENT_COLOUR = 255;


        ZXN_BlitSprite(30,78,0,80,D_Y+30);
        ZXN_BlitSprite(30,78,0,80+16,D_Y+30-8);
        ZXN_BlitSprite(30,78,0,80+32,D_Y+30-16);

        COPYDMA_TRANSPARENT_COLOUR = 1;
        ZXN_BlitSprite(30,7,0,80-24,D_Y+30+8);
        ZXN_BlitSprite(30,6,0,80-24-16,D_Y+30+8*2);

        COPYDMA_TRANSPARENT_COLOUR = 255;

        ZXN_BlitSprite(30,78,0,80-40-8,D_Y+54);
        ZXN_BlitSprite(30,78,0,80-40-8-16,D_Y+54+8);
        ZXN_BlitSprite(30,78,0,80-40-8-16*2,D_Y+54+8*2);

        ZXN_BlitSprite(30,78,1,128+16*0,D_Y+30-16+8*0);
        ZXN_BlitSprite(30,78,1,128+16*1,D_Y+30-16+8*1);
        ZXN_BlitSprite(30,78,1,128+16*2,D_Y+30-16+8*2);
        ZXN_BlitSprite(30,78,1,128+16*3,D_Y+30-16+8*3);
        ZXN_BlitSprite(30,78,1,128+16*4,D_Y+30-16+8*4);
        ZXN_BlitSprite(30,78,1,128+16*5,D_Y+30-16+8*5);
        ZXN_BlitSprite(30,78,1,128+16*6,D_Y+30-16+8*6);
        ZXN_BlitSprite(30,78,1,128+16*7,D_Y+30-16+8*7);

        COPYDMA_TRANSPARENT_COLOUR = 1;

//        DrawFloor(8,8,1);

        z80_outp(254,(++clearCol & 7));

        DrawSpriteFlipped(7,60,100-8);
        DrawSpriteFlipped(WalkSprite,50+16,120);
        DrawSpriteFlipped(6,60+16,100);
        
        z80_outp(254,(++clearCol & 7));

   #endif
        
        WaitVbl();


        FlipScreens();
        SetScreens();

   }

    return 0;
}
