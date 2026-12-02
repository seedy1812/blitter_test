//
//	Mainn Framework definitions
//
#ifndef __FRAMEWORK_H__
#define __FRAMEWORK_H__

#include <arch/zxn.h>

typedef	uint8_t		uint8;
typedef	int8_t		int8;
typedef	uint16_t	uint16;
typedef	int16_t		int16;
typedef	uint32_t	uint32;
typedef	int32_t		int32;

extern void ZXN_Break(void);
#define BREAK  { __asm defb 0xFD,0x00 __endasm; }
#define EXIT   { __asm defb 0xDD,0x00 __endasm; }
#define NextReg(r,v)	ZXN_NEXTREG_helper(r,v)
#define NextRegA(r,var)	ZXN_NEXTREGA(r,var)


#endif // __FRAMEWORK_H__


