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

// ************************************************************************************************************************
//  Main program start
// ************************************************************************************************************************

 uint8_t WalkSprite = 0;
 uint8_t delay = 0;

// #define WINDOW_PAGE 28

struct ZXN_DmaSource source;
struct ZXN_DmaSource Layer2;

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

        FlipSprite(30,91);        // inverse texture for masking

        SPR_Slot = 0;
        SPR_SelectIndex();

        SPR_X = 100;
        SPR_Y = 60;
        SPRDraw2x2();

        ZXN_UseHidden(&Layer2,256,192);
        ZXN_UseWindow(&source,32,32,WINDOW_PAGE,(uint16_t)ZXN_Window);

        Layer2.flags |= SF_Transparent;
        Layer2.transparentIndex = 1;

        source.flags |= SF_Transparent;
        source.transparentIndex = 1;

        struct ZXN_Rect  win1 =
        {
                24,0,8,24
        };

        struct ZXN_Rect  win2 =
        {
                0,24,32,8
        };


        NextRegA(0x4b,1);  // sprite transparent colour
 
        while(1)
        {
                z80_outp(254,1);

                SPR_SelectIndex();
                NextRegA(0x35,SPR_X);
                NextRegA(0x36,SPR_Y);

                ZXN_Clear(&Layer2,1);

                z80_outp(254,7);

                // check for Space being pressed
                if((z80_inp(0x7FFE) &1) == 0 )
                {
                        if(++SPR_X == 255)
                        {
                                SPR_X = 0;
                        }

                        
                        if(--SPR_Y == -1)
                        {
                                SPR_Y = 190;
                        }
                }
                else
                {
                        SPR_X = 90 +32;
                        SPR_Y = 50 +32+50;
                }

                // draw heels and the door direftly to the screen
                z80_outp(254,2);
                ZXN_BlitSprite(30,WalkSprite,0,200,80,&Layer2);
                ZXN_BlitSprite(30,6,0,200+16,80-10,&Layer2);

                // clear then draw into region heels, door then all to screen
                z80_outp(254,3);
                ZXN_Clear(&source,3);
                ZXN_BlitSprite(30,WalkSprite,0,0,0,&source);
                ZXN_BlitSprite(30,6,0,16,-10,&source);
                ZXN_BlitSpriteSource(&source,0,90,50,&Layer2);

                // clear region then draw door and copy region to screen
                z80_outp(254,4);
                ZXN_Clear(&source,6);
                ZXN_BlitSprite(30,6,0,16,-10,&source);
                ZXN_BlitSpriteSource(&source,0,90,50+50,&Layer2);
#if 0
                // draw heels and then mosk off the door
                z80_outp(254,7);
                ZXN_ClearRegion(&Layer2,Layer2.transparentIndex,&win1);
                ZXN_ClearRegion(&Layer2,Layer2.transparentIndex,&win2);
                Layer2.flags &= ~SF_Transparent;
                ZXN_BlitSprite(30,WalkSprite,0,0,0,&Layer2);
                Layer2.flags |= SF_Transparent;
                Layer2.transparentIndex = 0;
                ZXN_BlitSprite(30,91,0,16,-10,&Layer2);
                Layer2.transparentIndex = 1;
#endif
#if 1
                // draw heels and then mosk off the door
                z80_outp(254,5);
                // dont clear all the window , just the area where the srpite will not fit
                source.transparentIndex = 1;
                ZXN_ClearRemaining(&source,24,24);
                source.flags &= ~SF_Transparent;
                ZXN_BlitSprite(30,WalkSprite,0,0,0,&source);
                source.flags |= SF_Transparent;
                source.transparentIndex = 0;
                ZXN_BlitSprite(30,91,0,16,-10,&source);
                source.transparentIndex = 1;
#else
                // draw heels and then mosk off the door
                z80_outp(254,5);
                ZXN_Clear(&source,1);
                ZXN_BlitSprite(30,WalkSprite,0,0,0,&source);
                source.transparentIndex = 0;
                ZXN_BlitSprite(30,91,0,16,-10,&source);
                source.transparentIndex = 1;
#endif

                z80_outp(254,6);

                // transfer masked heels to sprite
                SPR_TransferDMASprite();

                
                if(++delay == 4)
                {
                        delay = 0;
                        if(++WalkSprite == 3)
                        {
                                WalkSprite = 0;
                        }
                }

                WaitVbl();

                FlipScreens();
                SetScreens();
        }

    return 0;
}
