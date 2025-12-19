;******************************************************************
;
;	pyh.s - skill practice
;
;	written by:  pyh		2001/06/25
;
;				modify:	2001/08/20
;
;;*******************************************************************


	include	h/gmud.h
	include	h/id.h
	include	h/mud_funcs.h

	public	penalty

	extrn	clear_nline
	extrn	show_string
	extrn	delay_1_sec
	extrn	waittime


__base	equ	game_buf
	define	1,tmp1
;-----------------
DIE_DELAY	equ	5
START_LINE	equ	30

__base	equ	game_buf+200
 	define	1,learn_flag	
	define	2,add_point
	define	2,learn_score
	define	2,skill_score
	define	2,learn_time
	define	2,learn_pot	
	define	1,learn_force_lvl
	define	1,my_skill
	define	1,master_skill
	define	2,learn_temp1
	define	2,learn_temp2
	define	2,learn_temp3
	define	2,learn_temp4


;====================================================
;
;	死亡时调用的子程序
;
;	writen by : 	pyh		2001/8/27
;
;	本程序需要跨bank调用
;
;====================================================
;这个程序中on_off键还在起作用,要想办法屏蔽掉.
penalty:
	jsr	black_screen
	jsr	talk_to_pan
	lm	key,#0
	rts

black_screen:
	BREAK_FUN	_Bclrscreen
	ldy	#0
	lm2	a9,#die_msg
move_to_banktext:
	lda	(a9),y
	sta	bank_text,y
	iny
	cpy	#100
	bcc	move_to_banktext
	lm2	string_ptr,#bank_text
	ldx	#0
	ldy	#34
	jsr	show_string
	lm	a9,#0
black_screen_loop:
	lm	lcmd,#1
	lm	x0,#1
	lm	x1,#159
	lm	y0,a9
	sta	y1
	BREAK_FUN	_Bline_draw
	lm	x0,#1
	lm	x1,#159
	lda	#79
	sec
	sbc	a9
	sta	y0
	sta	y1
	BREAK_FUN	_Bline_draw
	ldx	#80
	jsr	waittime
	inc	a9
	cmp1	a9,#40
	bcc	black_screen_loop
	rts

;---------------
;	input:a9
;---------------
show_die_msg:
	lm2	lcmd,#1
	lm	x0,#1
	lm	x1,#159
	lm	y0,#START_LINE
	lm	y1,#START_LINE+4*12-1
	BREAK_FUN	_Bblock_draw
	ldy	#0
move_msg_loop:
	lda	(a9),y
	sta	bank_text,y
	iny
	cpy	#100
	bcc	move_msg_loop
	lm2	string_ptr,#bank_text
	ldx	#1
	ldy	#START_LINE
	lda	#6
	jsr	show_string

	lm	tmp1,#DIE_DELAY
delay_loop:
	jsr	delay_1_sec
	dbne	tmp1,delay_loop
	rts
talk_to_pan:
	lda	char_mode
	ora	#80h
	sta	char_mode
	lm2	a9,#die_msg1
	jsr	show_die_msg
	if	1
	lm2	a9,#die_msg2
	jsr	show_die_msg
	lm2	a9,#die_msg3
	jsr	show_die_msg
	lm2	a9,#die_msg4
	jsr	show_die_msg
	lm2	a9,#pan_msg
	jsr	show_die_msg
	lm2	a9,#pan_msg1
	jsr	show_die_msg
	lm2	a9,#pan_msg2
	jsr	show_die_msg
	lm2	a9,#pan_msg3
	jsr	show_die_msg
	lm2	a9,#pan_msg4
	jsr	show_die_msg
	lm2	a9,#back_msg
	jsr	show_die_msg
	lda	char_mode
	and	#7fh
	sta	char_mode
	endif
	rts


;----------------------------------------msg data
	if	scode
die_msg:
	db	'你的眼前一黑,接著什么也不知道了!',0,0
die_msg1:
	db	'你死了!',0,0
	if	1
die_msg2:
	db	'隐约北方现出一座黑色城楼，光线太暗，看不大清楚。许多亡魂正哭哭啼啼地列队前进',0,0
	
die_msg3:
	db	'周围尺高的野草随风摇摆，草中发出呼呼的风声。',0,0
die_msg4:
	db	'你忽然发现前面多了一个人影，不过那人影又好像已经在那里很久了，只是你一直没发觉。',0,0
pan_msg:
	db	'你揉了揉眼睛,仔细一看,原来那人是判官.',0,0

pan_msg1:
        db	'判官向你招招手，说道：新来的，你莫乱跑，画了生死簿，我好送你还阳。',0,0
pan_msg2:
        db	'判官看著你笑了笑，说道：生死有命，你也不要太难过了。',0,0
pan_msg3:
        db	'判官从怀中拿出一个黑底白字的册子翻看著。。。',0,0
pan_msg4:
        db	'判官合上册子，说道：命不该死，多留无益，我这便送你还阳去吧！',0,0
back_msg:
        db	'判官伸手向你一指，你的魂魄又回到了自己身上。。。一股阴冷的浓雾突然出现，很快地包围了你。',0,0
	endif

;----------------------------------------msg
basic_kf_msg:
	db	'基本功夫不能练习,只能通过学习提高.',0,0
no_basic_msg:
	db	'想一步登天,可是你基本功夫还没学会呢',0,0
no_weapon_msg:
	db	'趁手的兵器都没有一把,瞎比划什么',0,0
exp_msg:
	db	'你的武学经验不足,无法领会更深的功夫',0,0
up_msg:
	db	'你的功夫进步了',0,0
basic_low_msg:
	db	'你的功夫很难再有所提高了,还是向师傅请教一下吧',0,0
maxfp_msg:
	db	'你的内力修为不足,要勤修内功',0,0
hurt_msg:
	db	'你受伤了,还是先治疗要紧.',0,0
learn_pot_msg:
	db	'你的潜能已经发挥到极限了',0,0
learn_money_msg:
	db	'没钱读什么书啊,回去准备够学费再来吧',0,0
skill_high_msg:
	db	'你的功夫已经不输为师了,真是可喜可贺呀',0,0
pra_lvl_msg:
	db	'你的技能很难再提高了,还是向师傅请教请教吧.',0,0

learn_confirm_msg	db	'      继续学习吗?',0,0
	else
die_msg:
	db	'泊玡堵,钡帝ぐぃ笵!',0,0
die_msg1:
	db	'!',0,0
die_msg2:
	db	'留よ瞷畒堵︹加絬び穞ぃ睲贰砛活タ弛弛钉玡秈',0,0
	
die_msg3:
	db	'㏄瞅へ蔼偿繦穘耚い祇㊣㊣羘',0,0
die_msg4:
	db	'┛礛祇瞷玡紇ぃ筁ê紇钩竒êń琌⊿祇谋',0,0
pan_msg:
	db	'磡磡泊氟,灿,ㄓê琌﹛.',0,0

pan_msg1:
        db	'﹛┷┷も弧笵穝ㄓ馋睹禲礶ネ茂и癳临锭',0,0
pan_msg2:
        db	'﹛帝弧笵ネΤ㏑ぃ璶び螟筁',0,0
pan_msg3:
        db	'﹛眖胔い堵┏フ陆帝',0,0
pan_msg4:
        db	'﹛弧笵㏑ぃ赣痙礚痲и硂獽癳临锭',0,0
back_msg:
        db	'﹛も活緕ō潮緻铭礛瞷е瞅',0,0

;----------------------------------------msg
basic_kf_msg:
	db	'膀セひぃ絤策,硄筁厩策矗蔼.',0,0
no_basic_msg:
	db	'稱˙祅ぱ,琌膀セひ临⊿厩穦㎡',0,0
no_weapon_msg:
	db	'禭も竟常⊿Τр,組ゑぐ',0,0
exp_msg:
	db	'猌厩竒喷ぃì,礚猭烩穦瞏ひ',0,0
up_msg:
	db	'ひ秈˙',0,0
basic_low_msg:
	db	'ひ螟Τ┮矗蔼,临琌畍撑叫毙',0,0
maxfp_msg:
	db	'ずぃì,璶对ず',0,0
hurt_msg:
	db	'端,临琌獀励璶候.',0,0
learn_pot_msg:
	db	'肩竒祇揣伐',0,0
learn_money_msg:
	db	'⊿窥弄ぐ摆,称镑厩禣ㄓ',0,0
skill_high_msg:
	db	'ひ竒ぃ块畍,痷琌尺禤',0,0
pra_lvl_msg:
	db	'м螟矗蔼,临琌畍撑叫毙叫毙',0,0

learn_confirm_msg	db	'      膥尿厩策盾?',0,0
	endif

;---------------------------------------	;pyh 6-25
	end
