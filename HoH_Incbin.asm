
					SECTION INCBIN_SEG
					PUBLIC _Sprites
					PUBLIC _SPR_Data
					EXTERN NEXT_PAGE

Sprite_Entry macro label ,width , height , hotspot_x ,hotspot_y
	dw label
	db width , height
	db NEXT_PAGE
	db hotspot_x  ;;future use
	db hotspot_y  ;;future use
	db 0 ;padding
endm	

_Sprites:
	Sprite_Entry	heels0,24,24,0,0		;0
	Sprite_Entry	heels1,24,24,0,0		;1
	Sprite_Entry	heels2,24,24,0,0		;2
	Sprite_Entry	heels3,24,24,0,0		;3
	Sprite_Entry	heels4,24,24,0,0		;4
	Sprite_Entry	heels5,24,24,0,0		;5
	Sprite_Entry	d1,24,56,0,0			;6
	Sprite_Entry	d2,24,56,0,0			;7
	Sprite_Entry	ba10,24,24,0,0		;8
	Sprite_Entry	ba20,24,24,0,0		;9
	Sprite_Entry	ba30,24,24,0,0		;10
	Sprite_Entry	ba40,24,24,0,0        ;11
	Sprite_Entry	ba41,24,24,0,0        ;12
	Sprite_Entry	ba50,24,32,0,0        ;13
	Sprite_Entry	ba51,24,32,0,0        ;14
	Sprite_Entry	ba60,24,24,0,0        ;15
	Sprite_Entry	ba61,24,24,0,0        ;16
	Sprite_Entry	ba70,24,24,0,0        ;17
	Sprite_Entry	ba71,24,24,0,0        ;18
	Sprite_Entry	ba80,24,24,0,0        ;19
	Sprite_Entry	ba81,24,24,0,0		  ;20
	Sprite_Entry	ba90,24,24,0,0        ;21
	Sprite_Entry	ba91,24,24,0,0        ;22
	Sprite_Entry	baa0,24,24,0,0        ;23
	Sprite_Entry	baa1,24,24,0,0        ;24
	Sprite_Entry	bab0,24,24,0,0        ;25
	Sprite_Entry	co1,24,24,0,0         ;26
	Sprite_Entry	co2,24,24,0,0         ;27
	Sprite_Entry	co3,24,24,0,0         ;28
	Sprite_Entry	co4,24,24,0,0         ;29
	Sprite_Entry	co5,24,24,0,0		  ;30
	Sprite_Entry	co6,24,24,0,0         ;31
	Sprite_Entry	co7,24,24,0,0         ;32
	Sprite_Entry	f1,32,16,0,0          ;33
	Sprite_Entry	f2,32,16,0,0          ;34
	Sprite_Entry	f3,32,16,0,0          ;35
	Sprite_Entry	f4,32,16,0,0          ;36
	Sprite_Entry	f5,32,16,0,0          ;37
	Sprite_Entry	f6,32,16,0,0          ;38
	Sprite_Entry	f7,32,16,0,0          ;39
	Sprite_Entry	ha1,32,28,0,0		  ;40
	Sprite_Entry	ha2,32,28,0,0         ;41
	Sprite_Entry	ha3,32,28,0,0         ;42
	Sprite_Entry	ha4,24,24,0,0         ;43
	Sprite_Entry	head0,24,24,0,0       ;44
	Sprite_Entry	head1,24,24,0,0       ;45
	Sprite_Entry	head2,24,24,0,0       ;46
	Sprite_Entry	head3,24,24,0,0       ;47
	Sprite_Entry	head4,24,24,0,0       ;48
	Sprite_Entry	head5,24,24,0,0       ;49
	Sprite_Entry	head6,24,24,0,0		  ;50
	Sprite_Entry	head7,24,24,0,0       ;51
	Sprite_Entry	head8,24,24,0,0       ;52
	Sprite_Entry	mo1,32,28,0,0         ;53
	Sprite_Entry	mo2,32,28,0,0         ;54
	Sprite_Entry	mo3,32,28,0,0         ;55
	Sprite_Entry	mo4,32,28,0,0         ;56
	Sprite_Entry	mo5,24,24,0,0         ;57
	Sprite_Entry	mo6,24,24,0,0         ;58
	Sprite_Entry	mo7,24,24,0,0         ;59
	Sprite_Entry	mo8,24,24,0,0		  ;60
	Sprite_Entry	mo9,24,24,0,0         ;61
	Sprite_Entry	un1,32,28,0,0         ;62
	Sprite_Entry	un2,32,28,0,0         ;63
	Sprite_Entry	un20,24,24,0,0        ;64
	Sprite_Entry	un21,24,24,0,0        ;65
	Sprite_Entry	un22,24,24,0,0        ;66
	Sprite_Entry	un23,24,24,0,0        ;67
	Sprite_Entry	un3,32,29,0,0         ;68
	Sprite_Entry	un4,32,28,0,0         ;69
	Sprite_Entry	un5,24,24,0,0		  ;70
	Sprite_Entry	un6,24,24,0,0         ;71
	Sprite_Entry	un7,24,24,0,0         ;72
	Sprite_Entry	un8,24,24,0,0         ;73
	Sprite_Entry	un9,24,24,0,0         ;74
	Sprite_Entry	w11,16,56,0,0         ;75
	Sprite_Entry	w12,16,56,0,0         ;76
	Sprite_Entry	w13,16,56,0,0         ;77
	Sprite_Entry	w14,16,56,0,0         ;78
	Sprite_Entry	w21,16,56,0,0         ;79
	Sprite_Entry	w22,16,56,0,0		  ;80
	Sprite_Entry	w23,16,56,0,0         ;81
	Sprite_Entry	w24,16,56,0,0         ;82
	Sprite_Entry	w31,16,56,0,0         ;83
	Sprite_Entry	w32,16,56,0,0         ;84
	Sprite_Entry	w41,16,56,0,0         ;85
	Sprite_Entry	w42,16,56,0,0         ;86
	Sprite_Entry	w43,16,56,0,0         ;87
	Sprite_Entry	w51,16,56,0,0         ;88
	Sprite_Entry	w52,16,56,0,0         ;89
	Sprite_Entry	w53,16,56,0,0		  ;90
	Sprite_Entry	i_d1,24,56,0,0			;91
	Sprite_Entry	i_d2,24,56,0,0			;92

;	Sprite_Entry	w54,16,56,0,0         ;91
;	Sprite_Entry	w61,16,56,0,0         ;92
;	Sprite_Entry	w62,16,56,0,0         ;93
;	Sprite_Entry	w71,16,56,0,0
;	Sprite_Entry	w72,16,56,0,0




_SPR_Data:

un1:	incbin "gfx\hoh_graphics\un1.nxi"
un2:	incbin "gfx\hoh_graphics\un2.nxi"
un20:	incbin "gfx\hoh_graphics\un20.nxi"
un21:	incbin "gfx\hoh_graphics\un21.nxi"
un22:	incbin "gfx\hoh_graphics\un22.nxi"
un23:	incbin "gfx\hoh_graphics\un23.nxi"
un3:	incbin "gfx\hoh_graphics\un3.nxi"
un4:	incbin "gfx\hoh_graphics\un4.nxi"
un5:	incbin "gfx\hoh_graphics\un5.nxi"
un6:	incbin "gfx\hoh_graphics\un6.nxi"
un7:	incbin "gfx\hoh_graphics\un7.nxi"
un8:	incbin "gfx\hoh_graphics\un8.nxi"
un9:	incbin "gfx\hoh_graphics\un9.nxi"

heels0:	incbin "gfx\hoh_graphics\heels0.nxi"
heels1:	incbin "gfx\hoh_graphics\heels1.nxi"
heels2:	incbin "gfx\hoh_graphics\heels2.nxi"
heels3:	incbin "gfx\hoh_graphics\heels3.nxi"
heels4:	incbin "gfx\hoh_graphics\heels4.nxi"
heels5:	incbin "gfx\hoh_graphics\heels5.nxi"
d1:		incbin "gfx\hoh_graphics\d1.nxi"
d2:		incbin "gfx\hoh_graphics\d2.nxi"
i_d1:	incbin "gfx\hoh_graphics\i_d1.nxi"
i_d2:	incbin "gfx\hoh_graphics\i_d2.nxi"
ba10:	incbin "gfx\hoh_graphics\ba10.nxi"
ba20:	incbin "gfx\hoh_graphics\ba20.nxi"
ba30:	incbin "gfx\hoh_graphics\ba30.nxi"
ba40:	incbin "gfx\hoh_graphics\ba40.nxi"
ba41:	incbin "gfx\hoh_graphics\ba41.nxi"
ba50:	incbin "gfx\hoh_graphics\ba50.nxi"
ba51:	incbin "gfx\hoh_graphics\ba51.nxi"
ba60:	incbin "gfx\hoh_graphics\ba60.nxi"
ba61:	incbin "gfx\hoh_graphics\ba61.nxi"
ba70:	incbin "gfx\hoh_graphics\ba70.nxi"
ba71:	incbin "gfx\hoh_graphics\ba71.nxi"
ba80:	incbin "gfx\hoh_graphics\ba80.nxi"
ba81:	incbin "gfx\hoh_graphics\ba81.nxi"
ba90:	incbin "gfx\hoh_graphics\ba90.nxi"
ba91:	incbin "gfx\hoh_graphics\ba91.nxi"
baa0:	incbin "gfx\hoh_graphics\baa0.nxi"
baa1:	incbin "gfx\hoh_graphics\baa1.nxi"
bab0:	incbin "gfx\hoh_graphics\bab0.nxi"
co1:	incbin "gfx\hoh_graphics\co1.nxi"
co2:	incbin "gfx\hoh_graphics\co2.nxi"
co3:	incbin "gfx\hoh_graphics\co3.nxi"
co4:	incbin "gfx\hoh_graphics\co4.nxi"
co5:	incbin "gfx\hoh_graphics\co5.nxi"
co6:	incbin "gfx\hoh_graphics\co6.nxi"
co7:	incbin "gfx\hoh_graphics\co7.nxi"
f1:		incbin "gfx\hoh_graphics\f1.nxi"
f2:		incbin "gfx\hoh_graphics\f2.nxi"
f3:		incbin "gfx\hoh_graphics\f3.nxi"
f4:		incbin "gfx\hoh_graphics\f4.nxi"
f5:		incbin "gfx\hoh_graphics\f5.nxi"
f6:		incbin "gfx\hoh_graphics\f6.nxi"
f7:		incbin "gfx\hoh_graphics\f7.nxi"
ha1:	incbin "gfx\hoh_graphics\ha1.nxi"
ha2:	incbin "gfx\hoh_graphics\ha2.nxi"
ha3:	incbin "gfx\hoh_graphics\ha3.nxi"
ha4:	incbin "gfx\hoh_graphics\ha4.nxi"
head0:	incbin "gfx\hoh_graphics\head0.nxi"
head1:	incbin "gfx\hoh_graphics\head1.nxi"
head2:	incbin "gfx\hoh_graphics\head2.nxi"
head3:	incbin "gfx\hoh_graphics\head3.nxi"
head4:	incbin "gfx\hoh_graphics\head4.nxi"
head5:	incbin "gfx\hoh_graphics\head5.nxi"
head6:	incbin "gfx\hoh_graphics\head6.nxi"
head7:	incbin "gfx\hoh_graphics\head7.nxi"
head8:	incbin "gfx\hoh_graphics\head8.nxi"
mo1:	incbin "gfx\hoh_graphics\mo1.nxi"
mo2:	incbin "gfx\hoh_graphics\mo2.nxi"
mo3:	incbin "gfx\hoh_graphics\mo3.nxi"
mo4:	incbin "gfx\hoh_graphics\mo4.nxi"
mo5:	incbin "gfx\hoh_graphics\mo5.nxi"
mo6:	incbin "gfx\hoh_graphics\mo6.nxi"
mo7:	incbin "gfx\hoh_graphics\mo7.nxi"
mo8:	incbin "gfx\hoh_graphics\mo8.nxi"
mo9:	incbin "gfx\hoh_graphics\mo9.nxi"




w11:	incbin "gfx\hoh_graphics\w11.nxi"
w12:	incbin "gfx\hoh_graphics\w12.nxi"
w13:	incbin "gfx\hoh_graphics\w13.nxi"
w14:	incbin "gfx\hoh_graphics\w14.nxi"
w21:	incbin "gfx\hoh_graphics\w21.nxi"
w22:	incbin "gfx\hoh_graphics\w22.nxi"
w23:	incbin "gfx\hoh_graphics\w23.nxi"
w24:	incbin "gfx\hoh_graphics\w24.nxi"
w31:	incbin "gfx\hoh_graphics\w31.nxi"
w32:	incbin "gfx\hoh_graphics\w32.nxi"
w41:	incbin "gfx\hoh_graphics\w41.nxi"
w42:	incbin "gfx\hoh_graphics\w42.nxi"
w43:	incbin "gfx\hoh_graphics\w43.nxi"
w51:	incbin "gfx\hoh_graphics\w51.nxi"
w52:	incbin "gfx\hoh_graphics\w52.nxi"
w53:	incbin "gfx\hoh_graphics\w53.nxi"
;w54:	incbin "gfx\hoh_graphics\w54.nxi"
;w61:	incbin "gfx\hoh_graphics\w61.nxi"
;w62:	incbin "gfx\hoh_graphics\w62.nxi"
;w71:	incbin "gfx\hoh_graphics\w71.nxi"
;w72:	incbin "gfx\hoh_graphics\w72.nxi"