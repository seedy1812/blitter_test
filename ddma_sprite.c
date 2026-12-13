#include <arch/zxn.h>           // ZX Spectrum Next architecture specfic functions
#include <z80.h>
#include <im2.h>
#include <intrinsic.h>

#include "Kernel.h"
#include "ddma_sprite.h"
#include "video.h"

void ZXN_Clear(struct ZXN_DmaSource *dest , uint8_t clearCol)
{
    if(dest->flags & SF_Layer2)
    {
        dest->offset = 0 ;
        dest->page  =  2* ((dest->flags & SF_Hidden) ?  BackBuffer : FrontBuffer);
    }

    DMAClsProg_Win_Width    = dest->width;
    DMAClsProg_Win_Height = dest->height;
    DMAClsProg_Win_FillColor = clearCol;

    DMAClsProg_Win_B15_0  = dest->offset;
    DMAClsProg_Win_B23_16 = dest->page;
    DMAClsProg_Win_B_STRIDE = dest->width;
    DMACls_Window();
}

void ZXN_ClearRegion(struct ZXN_DmaSource *dest , uint8_t value, struct ZXN_Rect *window )
{
    if(dest->flags & SF_Layer2)
    {
        dest->offset = 0 ;
        dest->page  =  2* ((dest->flags & SF_Hidden) ?  BackBuffer : FrontBuffer);
    }


    DMAClsProg_Win_FillColor = value;
    DMAClsProg_Win_Width    = window->w;
    DMAClsProg_Win_Height = window->h;
    DMAClsProg_Win_B_STRIDE = dest->width;

    DMAClsProg_Win_B15_0  = dest->offset + dest->width * window->y + window->x;
    DMAClsProg_Win_B23_16 = dest->page;
    DMACls_Window();
}

void ZXN_ClearRemaining(struct ZXN_DmaSource *dest,uint16 width , uint16 height)
{
    if(dest->flags & SF_Layer2)
    {
        dest->offset = 0 ;
        dest->page  =  2* ((dest->flags & SF_Hidden) ?  BackBuffer : FrontBuffer);
    } 

/*

    0-----d---- D
    |     |     |
    h-----+-----|
    |     |     |
    H-----|-----|
*/
    if(dest->width-width)
    {
        DMAClsProg_Win_FillColor = dest->transparentIndex;
        DMAClsProg_Win_B_STRIDE = dest->width;

        DMAClsProg_Win_Width   = dest->width-width;
        DMAClsProg_Win_Height  = height;

        DMAClsProg_Win_B15_0  = dest->offset + width ;
        DMAClsProg_Win_B23_16 = dest->page;
        DMACls_Window();
    }

    if(dest->height  - height)
    {
        DMAClsProg_Win_Width  = dest->width;
        DMAClsProg_Win_Height = dest->height  - height;

        DMAClsProg_Win_B15_0  = dest->offset + dest->width * height;
        DMAClsProg_Win_B23_16 = dest->page;
        DMACls_Window();
    }

}



void ZXN_BlitSprite(uint8_t PageMMU, uint16_t index, uint8_t flipped,  int16_t x, int16_t y, struct ZXN_DmaSource *dest)
{
    if(dest->flags & SF_Layer2)
    {
        dest->offset = 0 ;
        dest->page  =  2 * ((dest->flags & SF_Hidden) ?  BackBuffer : FrontBuffer);
    }

    static int16_t overflow;

    NextRegA(0x50,PageMMU);

    struct sprite_info *source = &Sprites[index];

    x -= source->hot_x;
    y -= source->hot_y;

    uint16_t source_offset = source->offset;

    COPYDMA_WIN_A_STRIDE = COPYDMA_WIN_ROW_LENGTH = source->width;

    if(flipped)
    {
        COPYDMA_WIN_INC_DEC = _DMA_WR1_DEC_MEMORY;
        source_offset += source->width-1;

        // handle off sides of the screen
        if(x < 0)
        {
            source_offset += x;
            COPYDMA_WIN_ROW_LENGTH += x;
            if(COPYDMA_WIN_ROW_LENGTH<=0)
            {
                return;
            }
            x =0;           
        }
        overflow = x+ COPYDMA_WIN_ROW_LENGTH - dest->width;
        if (overflow > 0)
        {
            COPYDMA_WIN_ROW_LENGTH -= overflow;
            if(COPYDMA_WIN_ROW_LENGTH < 0)
            {
                return;
            }
//            ZXN_Break();
        }
    }
    else
    {
        COPYDMA_WIN_INC_DEC = _DMA_WR1_INC_MEMORY;


        // handle off sides of the screen
        if(x < 0)
        {
            source_offset -= x;
            COPYDMA_WIN_ROW_LENGTH += x;
            if(COPYDMA_WIN_ROW_LENGTH<=0)
            {
                return;
            }
            x =0;           
        }
        overflow = x+ source->width - dest->width;
        if (overflow >= 0)
        {
            COPYDMA_WIN_ROW_LENGTH -= overflow;
            if(COPYDMA_WIN_ROW_LENGTH < 0)
            {
                return;
            }
        }
    }

    COPYDMA_WIN_NUM_ROWS = source->height;
    if(y < 0)
    {
        // handle off top of the screen

        source_offset += -y * source->width;
        COPYDMA_WIN_NUM_ROWS += y;
        if(COPYDMA_WIN_NUM_ROWS < 0) 
        {
            return;
        }
        y  =0;
    }
    overflow = y+ COPYDMA_WIN_NUM_ROWS - dest->height;
    if (overflow >= 0)
    {
        // handle off bottom of the screen
        COPYDMA_WIN_NUM_ROWS -= overflow;
        if(COPYDMA_WIN_NUM_ROWS < 0)
        {
            return;
        }
    }
 
    if(dest->flags & SF_Transparent)
    {
        COPYDMA_WIN_FLAGS |= ZXN_DMA_FLAGS_TRANSPARENT;
        COPYDMA_WIN_TRANSPARENT_COLOUR = dest->transparentIndex;
    }
    else
    {
        COPYDMA_WIN_FLAGS &= ~ ZXN_DMA_FLAGS_TRANSPARENT;
    }

    COPYDMA_WIN_ADDR_A15_0 = source_offset;  // routine to fill this in
    COPYDMA_WIN_ADDR_A23_16 = source->page;

    COPYDMA_WIN_B_STRIDE = dest->width;
    COPYDMA_WIN_ADDR_B15_0 = dest->offset + x + y * COPYDMA_WIN_B_STRIDE;  // routine to fill this in
    COPYDMA_WIN_ADDR_B23_16 = dest->page;


    NextReg(0x50,0xff);

    ZXN_DmaConvertPhysicalAddr_COPY_WIN();

    ZXN_DmaBlitSprite_WIN();
}

void ZXN_UseHidden(struct ZXN_DmaSource *source, uint16_t width, uint16_t height)
{
    source->width = width;
    source->height = height;
    source->flags = SF_Layer2|SF_Hidden;
}

void ZXN_UseWindow(struct ZXN_DmaSource *source,uint16_t width ,uint16_t height , uint8_t page , uint16_t offset)
{
    source->width = width;
    source->height = height;
    source->flags = 0;
    source->offset = offset;
    source->page  = page;
}

void ZXN_BlitSpriteSource(struct ZXN_DmaSource *source, uint8_t flipped,  int16_t x, int16_t y, struct ZXN_DmaSource *dest)
{

    if(dest->flags & SF_Layer2)
    {
        dest->offset = 0 ;
        dest->page  =  2* ((dest->flags & SF_Hidden) ?  BackBuffer : FrontBuffer);
    }

    static int16_t overflow;

    uint16_t offset = source->offset;

    COPYDMA_WIN_A_STRIDE = COPYDMA_WIN_ROW_LENGTH = source->width;

    if(flipped)
    {
        COPYDMA_WIN_INC_DEC = _DMA_WR1_DEC_MEMORY;
        offset += source->width-1;

        // handle off sides of the screen
        if(x < 0)
        {
            offset += x;
            COPYDMA_WIN_ROW_LENGTH += x;
            if(COPYDMA_WIN_ROW_LENGTH<=0)
            {
                return;
            }
            x =0;           
        }
        overflow = x+ source->width - dest->width;
        if (overflow >= 0)
        {
            COPYDMA_WIN_ROW_LENGTH -= overflow;
            if(COPYDMA_WIN_ROW_LENGTH < 0)
            {
                return;
            }
        }
    }
    else
    {
        COPYDMA_WIN_INC_DEC = _DMA_WR1_INC_MEMORY;

        // handle off sides of the screen
        if(x < 0)
        {
            offset -= x;
            COPYDMA_WIN_ROW_LENGTH += x;
            if(COPYDMA_WIN_ROW_LENGTH<=0)
            {
                return;
            }
            x =0;           
        }
        overflow = x+ COPYDMA_WIN_ROW_LENGTH - dest->width;
        if (overflow >= 0)
        {
            COPYDMA_WIN_ROW_LENGTH -= overflow;
            if(COPYDMA_WIN_ROW_LENGTH < 0)
            {
                return;
            }
        }
    }

    COPYDMA_WIN_NUM_ROWS = source->height;
    if(y < 0)
    {
        // handle off top of the screen

        offset += -y * source->width;
        COPYDMA_WIN_NUM_ROWS += y;
        if(COPYDMA_WIN_NUM_ROWS < 0) 
        {
            return;
        }
        y  =0;
    }
    overflow = y+ COPYDMA_WIN_NUM_ROWS - dest->height;
    if (overflow >= 0)
    {
        // handle off bottom of the screen
        COPYDMA_WIN_NUM_ROWS -= overflow;
        if(COPYDMA_WIN_NUM_ROWS < 0)
        {
            return;
        }
    }

    if(dest->flags & SF_Transparent)
    {
        COPYDMA_WIN_FLAGS |= ZXN_DMA_FLAGS_TRANSPARENT;
        COPYDMA_WIN_TRANSPARENT_COLOUR = dest->transparentIndex;
    }
    else
    {
        COPYDMA_WIN_FLAGS &= ~ ZXN_DMA_FLAGS_TRANSPARENT;
    }

    COPYDMA_WIN_ADDR_A15_0 = offset;  // routine to fill this in
    COPYDMA_WIN_ADDR_A23_16 = source->page;

    COPYDMA_WIN_B_STRIDE = dest->width;
    COPYDMA_WIN_ADDR_B15_0 = dest->offset + x + y* COPYDMA_WIN_B_STRIDE;  // routine to fill this in
    COPYDMA_WIN_ADDR_B23_16 = dest->page;


    ZXN_DmaConvertPhysicalAddr_COPY_WIN();

    ZXN_DmaBlitSprite_WIN();
}


void FlipSprite(uint8_t MMUpage,uint16_t index)
{
    NextRegA(0x50,MMUpage);

    struct sprite_info *source = &Sprites[index];

    uint8_t PageOffset = source->offset / ( 8*1024);

    uint8_t *ImageOffset =  ( uint8_t *)(source->offset & 0x1fff);

    uint16 volume =  source->width * source->height +8;

    NextRegA(0x50,MMUpage+PageOffset);
    NextRegA(0x51,MMUpage+PageOffset+1);

    while(volume--)
    {
        *ImageOffset ^= 1;
        ImageOffset++;
    }

    NextRegA(0x50,0xff);
    NextRegA(0x51,0xff);
}

