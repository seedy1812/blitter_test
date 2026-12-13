#include "FrameWork.h"
#include "video.h"
#include "Kernel.h"

uint8_t FrontBuffer,BackBuffer;


#define  MY_H_BLUE  1
#define  MY_H_GREEN 0
#define  MY_H_RED   0

#define  MY_L_BLUE  0b00000011
#define  MY_L_GREEN 0b00011100
#define  MY_L_RED   0b11100000

uint8_t PalData[] = 
{
    0,0,
    MY_L_BLUE,MY_H_BLUE,
    MY_L_RED,MY_H_RED,
    MY_L_RED|MY_L_BLUE,MY_H_BLUE|MY_H_RED,
    MY_L_GREEN,MY_H_GREEN,
    MY_L_GREEN|MY_L_BLUE,MY_H_BLUE|MY_H_GREEN,
    MY_L_RED|MY_L_GREEN,MY_H_RED|MY_H_GREEN,
    MY_L_RED|MY_L_GREEN|MY_L_BLUE,MY_H_BLUE|MY_H_RED|MY_H_GREEN,
    
    0,0
};

void InitScreens(void)
{
    uint8_t index;

    // as it says ram Bank - which is equal to  Ram Page /2
    FrontBuffer = ReadNextReg(__REG_LAYER_2_RAM_BANK);
    BackBuffer = ReadNextReg(__REG_LAYER_2_SHADOW_RAM_BANK);
 
//    NextRegA(0x68,0b10000000);//   ;ula disable

    // layer 2 256*192
    NextRegA(0x70, 0b00000000);

    //layer 2 clip window to 256 x 192
	NextRegA(0x1c ,0b00000001);
	NextRegA(0x18,0);
	NextRegA(0x18,-1+256);
	NextRegA(0x18,0);
	NextRegA(0x18,-1+192);

    // sprite palette
    NextRegA(0x43,0b00100000)
    NextRegA(0x40,0)
    for(index = 0 ;index<sizeof(PalData);index++)
    {
        NextRegA(0x44,PalData[index+2]);
    }

    // Layer 2 palette
    NextRegA(0x43,0b00010000)
    NextRegA(0x40,0)
    for(index = 0 ;index<sizeof(PalData);index++)
    {
        NextRegA(0x44,PalData[index]);
    }
    // transparent not quite magenta
    NextReg(0x14,0xe2);

    // sprite transparency
    NextReg(0x4B , 1);
}

void FlipScreens(void)
{
    uint8_t temp = FrontBuffer;
    FrontBuffer = BackBuffer;
    BackBuffer = temp;
}

void SetScreens(void)
{
    NextRegA(__REG_LAYER_2_RAM_BANK,FrontBuffer);
    NextRegA(__REG_LAYER_2_SHADOW_RAM_BANK,BackBuffer);
}

