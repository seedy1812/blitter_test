#include <arch/zxn.h>           // ZX Spectrum Next architecture specfic functions
#include <z80.h>
#include <im2.h>
#include <intrinsic.h>

#include "Kernel.h"
#include "ddma_sprite.h"



void ZXN_BlitSprite(uint8_t PageMMU, uint16_t index, uint8_t flipped,  int16_t x, int16_t y)
{

    static int16_t overflow;

    NextRegA(0x50,PageMMU);

    struct sprite_info *ptr = &Sprites[index];

    x -= ptr->hot_x;
    y -= ptr->hot_y;

    uint16_t offset = ptr->offset;

    COPYDMA_A_STRIDE = COPYDMA_ROW_LENGTH = ptr->width;

    if(flipped)
    {
        COPYDMA_INC_DEC = _DMA_WR1_DEC_MEMORY;
        offset += ptr->width-1;

        if(x < 0)
        {
            offset += x;
            COPYDMA_ROW_LENGTH += x;
            if(COPYDMA_ROW_LENGTH<=0)
            {
                return;
            }
            x =0;           
        }
        else
        {
            overflow = x+ ptr->width - 256;
            if (overflow >= 0)
            {
                COPYDMA_ROW_LENGTH -= overflow;
                if(COPYDMA_ROW_LENGTH < 0)
                {
                    return;
                }
            }
        }
    }
    else
    {
        COPYDMA_INC_DEC = _DMA_WR1_INC_MEMORY;

        if(x < 0)
        {
            offset -= x;
            COPYDMA_ROW_LENGTH += x;
            if(COPYDMA_ROW_LENGTH<=0)
            {
                return;
            }
            x =0;           
        }
        else
        {
            overflow = x+ ptr->width - 256;
            if (overflow >= 0)
            {
                COPYDMA_ROW_LENGTH -= overflow;
                if(COPYDMA_ROW_LENGTH < 0)
                {
                    return;
                }
            }
        }
    }

    COPYDMA_NUM_ROWS = ptr->height;
    if(y < 0)
    {
        offset += -y * ptr->width;
        COPYDMA_NUM_ROWS += y;
        if(COPYDMA_NUM_ROWS < 0) 
        {
            return;
        }
        y  =0;
    }
    else
    {
        overflow = y+ ptr->height - 192;
        if (overflow >= 0)
        {
            COPYDMA_NUM_ROWS -= overflow;
            if(COPYDMA_NUM_ROWS < 0)
            {
                return;
            }
        }
    }



    COPYDMA_WindowX = x;
    COPYDMA_WindowY = y;

    COPYDMA_ADDR_A15_0 = offset;  // routine to fill this in
    COPYDMA_ADDR_A23_16 = ptr->page;

    NextReg(0x50,0xff);

    ZXN_DmaConvertPhysicalAddr();

    ZXN_DmaBlitSprite();
}

void ZXN_UseWindow(uint16_t stride , uint8_t page , uint16_t offset)
{
    WINDOWDMA_B_STRIDE = stride;

    WINDOWDMA_ADDR_A15_0 = offset;  // routine to fill this in
    WINDOWDMA_ADDR_A23_16 = page;

    ZXN_Dma_UseWindow();
}
