#if !defined(VIDEO_H_DEFINED)

#define VIDEO_H_DEFINED

extern void InitScreens(void);
extern void FlipScreens(void);
extern void SetScreens(void);

extern void WaitVbl(void);

extern uint8_t FrontBuffer,BackBuffer;

#endif
