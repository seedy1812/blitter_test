
                SECTION KERNEL_IRQ
                PUBLIC _SetUpIRQs
                PUBLIC _VBlank
                PUBLIC _WaitVbl


; ******************************************************************************************************************************
;   Main IRQ vector - org'd at $FCFC  (as per sepctrum IM2 rules of Lo/Hi need to be the same value)
; ******************************************************************************************************************************
                
VectorTable:            
        dw      linehandler      ; 0 - line interrupt
        dw      inthandler      ; 1 - uart0 rx
        dw      inthandler      ; 2 - uart1 rx
        dw      ctc0handler1     ; 3 - ctc 0
        dw      inthandler      ; 4 - ctc 1
        dw      inthandler      ; 5 - ctc 2
        dw      inthandler      ; 6 - ctc 3
        dw      inthandler      ; 7 - ctc 4
        dw      inthandler      ; 8 - ctc 5
        dw      inthandler      ; 9 - ctc 6
        dw      inthandler      ; 10 - ctc 7
        dw      vbl             ; 11 - ula
        dw      inthandler      ; 12 - uart0 tx
        dw      inthandler      ; 13 - uart1 tx
        dw      inthandler      ; 14
        dw      inthandler      ; 15


; ******************************************************************************************************************************
;   Setup IRQ function - 512 bytes left at this point
; ******************************************************************************************************************************
_SetUpIRQs:      
        di
        ld      a,VectorTable>>8
        ld      i,a    
        im      2                       ; Setup IM2 mode

        nextreg $22,%000
        nextreg $23,128

        nextreg $c0, 1+(VectorTable & %11100000) ;low byte IRQ table  | base vector = 0xa0, im2 hardware mode

        nextreg $c4,1				; ULA interrupt
        nextreg $c5,0               ; enable CTC channel 0 interrupts, disable CTC channel 1-7 interrupts
        nextreg $c6,0

        nextreg $cc,%10000001   ;  ula will inetrrupt dma
        nextreg $cd,1            ; ct 0 will interrupt dma              

        ei    

        ret

linehandler:
    NextReg $c8,2
    ei
    reti

inthandler:
    ei
    reti

ctc0handler1:
    NextReg $c9,1
    ei
    reti
; ******************************************************************************************************************************
;   Main IRQ function - 512 bytes left at this point
; ******************************************************************************************************************************
vbl:
        push    af 
        push    hl               

        ld hl,_VBlank
        inc    (hl)

        pop     hl
        pop     af
        NextReg $c8,1
        ei
        reti

_WaitVbl:
        push af
        push hl

        ld a,0
        out (254),a

        ld hl,_VBlank
        ld a,(hl)
waitvbl_loop:
        cp (hl)
        jr z, waitvbl_loop

        pop hl
        pop af
        ret

; ******************************************************************************************************************************
; IRQ Data
; ******************************************************************************************************************************
_VBlank:        db      0



; ******************************************************************************************************************************
; write this so that we can detect overruns from the IRQ segment
; ******************************************************************************************************************************
SECTION KERNEL_END
ENDIRQ:         ret     





