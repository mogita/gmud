;;******************************************************************
;;	talk.s - mud dialog (man to all item)
;;
;;	written by lian
;;	begin on
;;	finish on
;;
;; ┏━━━━━━━━━━━━━━━━━━┓
;; ┃	在造墙之前,我必须设法弄清楚 	 ┃
;; ┃	该把什么放在墙内,什么放在墙外	 ┃
;; ┃	最需要防御的是什么		 ┃
;; ┃	确实有些东西不喜欢墙		 ┃
;; ┃	总希望它倒下来			 ┃
;; ┗━━━━━━━━━━━━━━━━━━┛
;;
;;*******************************************************************
	include	h/gmud.h
	include	h/id.h
	include	h/func.mac
	include	h/mud_funcs.h

	public	object_say
	public	show_talk_msg
	public	show_talk_msg0
	public	check_stat
	public	set_live_stat
	public	set_die_stat

	extrn	npc_action

	extrn	show_string
	extrn	show_one_line
	extrn	message_box_for_pyh
	extrn	scroll_to_lcd
	extrn	find_goods
	extrn	message_box
	extrn	find_quest_id
	extrn	format_string
	extrn	exit_game

	extrn	block_draw
	extrn	square_draw
	extrn	bank_serve
	extrn	saodi
	extrn	tiaoshui
	extrn	pichai
	extrn	fishing
	extrn	refresh_scroll
	extrn	add_goods
	extrn	init_npc
	extrn	set_small_font
	extrn	wait_key

;----------------------------------------------------------------------
; input: located_class located_id located_off
; output:
;----------------------------------------------------------------------
object_say:
	jsr	check_stat
	bcc	say_rts

	cmp2	G_Curr_Id,#NPC_OFF
	bcs	$+3
	rts

	cmp1	located_id,#200
	bcs	item_action
	jmp	npc_action
say_rts:
	rts

;---------------------------------------------------------------
;物件动作模块子程序
;---------------------------------------------------------------
item_action:
	lda	located_id
	sec
	sbc	#200
	SWITCH	#item_action_len,item_action_tbl
	rts

item_action_tbl:
	db	0		;STAGE_ID
	db	1		;HILL2_ID
	db	2		;BROOM_ID
	db	3		;PAIL_ID
	db	4		;WOOD_ID
	db	5		;WELL_ID
	db	6		;FISH_ID
	db	7		;SUICIDE_ID
	db	8		;BOARD_ID
	db	9		;BED_ID
	db	10		;MAGIC_ID
	db	11		;BOOK_ID
	db	12		;绳子
item_action_len	equ	$-item_action_tbl
	dw	do_netfight	;联线
	dw	do_panyan	;game
	dw	do_saodi	;扫地
	dw	do_tiaoshui	;挑水
	dw	do_pichai	;劈材
	dw	do_drink	;喝水
	dw	do_fish		;钓鱼
	dw	do_suicide	;自杀
	dw	look_board	;告示牌
	dw	sleep		;睡觉
	dw	final_fight	;最终决战
	dw	baodian		;菜花宝典
	dw	find_rope	;找到绳子

;---------------------------------
do_panyan:
	BK2_FUN	_Fpanyan
	jsr	refresh_scroll
	rts

;---------------------------------
	public	do_netfight
do_netfight:
	smb7	net_flag
	smb7	busy_flag
	BK2_FUN	_Fnetfight
	jsr	refresh_scroll
	lm	npc_flag,#0ffh
	rmb7	busy_flag
	rmb7	net_flag
	rts

;---------------------------------
;home_buf: 1: 扫地 2: 挑水 3: 劈柴
do_saodi:
	cmp1	home_buf,#1
	bne	saodi_rts
	lm	home_buf,#0
	jsr	saodi
saodi_rts:
	rts
;---------------------------------
do_tiaoshui:
	cmp1	home_buf,#2
	bne	tiaoshui_rts
	lm	home_buf,#0
	jsr	tiaoshui
tiaoshui_rts:
	rts
;---------------------------------
do_pichai:
	cmp1	home_buf,#3
	bne	pichai_rts
	lm	home_buf,#0
	jsr	pichai
pichai_rts:
	rts

;---------------------------------
do_drink:
	lm2	string_ptr,#drink_fail_msg
	cmp2	man_water,man_maxwater
	bcs	show_drink
	lm2	string_ptr,#drink_succ_msg
	lda	#20
	adda2	man_water
show_drink:
	jmp	show_tell_msg

	if	scode
drink_fail_msg:
	db	'你已经再也喝不下一滴水了',0
drink_succ_msg:
	db	'你在井边用杯子舀起井水喝了几口',0
	else
drink_fail_msg:
	db	'竒耻ぃ簑',0
drink_succ_msg:
	db	'か娩ノ狹癬か耻',0
	endif

;---------------------------------
find_rope:
	lda	#ROPE
	jsr	find_goods
	bcs	not_find
	lm2	string_ptr,#find_rope_msg
	jsr	show_tell_msg
	lm	goods_id,#ROPE
	jmp	add_goods
not_find:
	rts

sleep:
	lda	#MEIJIU
	jsr	find_goods
	bcc	not_sleep
	dec	man_goods+1,x
	lm2	string_ptr,#sleep_msg
	jsr	show_tell_msg
	add42	mud_age,month3
not_sleep:	
	rts

month3:
	dw	3600*3

	if	scode
find_rope_msg:
	db	'发现麻绳',0
sleep_msg:	
	db	'好困啊...ZZZ...',0
	else
find_rope_msg:
	db	'祇瞷陈梅',0
sleep_msg:
	db	'祎摆...ZZZ...',0
	endif

;---------------------------------
baodian:
	lda	man_gender
	cmp	#1
	beq	bao_rts
	lda	man_daode
	bmi	bao_rts
	lda	man_age
	cmp	#18
	bcs	bao_rts
	lda	#GLASSES|80h
	jsr	find_goods
	bcc	bao_rts
	lm2	string_ptr,#find_bao_msg
	jsr	show_tell_msg
	lm	goods_id,#BAODIAN
	jmp	add_goods
bao_rts:
	rts
	
	if	scode
find_bao_msg:
	db	'发现菜花宝典',0
	else
find_bao_msg:
	db	'祇瞷垫腳ㄥ',0
	endif
	
;---------------------------------
do_fish:
	smb7	busy_flag
	jsr	fishing
	rmb7	busy_flag
	rts

;---------------------------------
do_suicide:
	lm	x0,#6
	lm	y0,#3
	lm	x1,#6+12*12
	lm	y1,#3+12*5
	lda	#ROPE
	jsr	find_goods
	bcc	to_rope

	lm2	string_ptr,#suicide_msg
	jsr	message_box_for_pyh
	bcs	suicide_rts

	BK2_FUN	_Fdelete_file
	jmp	exit_game
to_rope:
	lm2	string_ptr,#rope_msg
	jsr	message_box
suicide_rts:
	jsr	scroll_to_lcd
	rts

	if	scode
rope_msg:
	db	'活得太没意思了',0
	db	'真想找根绳子上吊自杀',0
	db	0
suicide_msg:
	db	'如果您选择上吊自杀',0
	db	'您的资料就永远删除了',0
	db	'请务必考虑清楚!!',0,0
	else
rope_msg:
	db	'眔び⊿種',0
	db	'痷稱т梅炳',0
	db	0
suicide_msg:
	db	'狦眤匡拒炳',0
	db	'眤戈碞ッ环埃',0
	db	'叫叭ゲσ納睲贰!!',0,0
	endif

;---------------------------------
final_fight:
	lda	shiban
	and	#3fh
	cmp	#3fh
	bne	fight_rts

	lm	located_id,#DAODE_NPC
	lm	located_class,#NPC_CLASS
	jsr	check_stat
	ldx	#BOSS3_NPC
	lda	man_daode
	bcs	final_0
	cmp	#BADMAN
	bcc	final_1
final_0:	
	dex
	cmp	#GOODMAN
	bcs	final_1
	dex
final_1:	
	stx	located_id
	txa
	sec
	sbc	#BOSS1_NPC
	sta	endx
	asl	a
	tax
	lm20x	G_id_item,boss_img_tbl
	jsr	init_npc
	BK2_FUN	_Ffinal_fight
	cmp	#0
	bne	final_2
	jmp	exit_game
final_2:	
	cmp	#2
	bne	final_3
	jmp	refresh_scroll
final_3:
	BK2_FUN	_Fending
	jsr	set_small_font
	lm	walking,#1	;不闪烁光标
	BK2_FUN	_Frank
	jmp	exit_game
fight_rts:
	rts
	
boss_img_tbl:
	dw	479
	dw	467
	dw	478
;---------------------------------
look_board:
	lda	man_daode
	bpl	tongji_man
	lm2	string_ptr,#board1_msg
	
	lm	quest_type,#QUEST_GHOST
	jsr	find_quest_id
	cmp	#KILLER_NPC
	bne	to_show_board

	ldx	#0
ghost_l:
	lda	quest_temp-4,y
	sta	varbuf,x
	inx
	iny
	cpx	#4
	bcc	ghost_l
	lda	#0
	sta	varbuf,x
	
	sta	quest_id
to_show:
	lm2	string_ptr,#board2_msg
	jsr	format_string
to_show_board:
	jmp	show_tell_msg
tongji_man:
	ldx	#0
tongji_man1:	
	lda	man_name,x
	sta	varbuf,x
	inx
	cpx	#MAX_NAME+1
	bcc	tongji_man1
	jmp	to_show

	if	scode
board1_msg:
	db	'本镇治安良好',0
board2_msg:
	db	'悬赏缉拿人犯『',7
	dw	varbuf,10
	db	'』',0
	db	0
	else
board1_msg:
	db	'セ马獀▆',0
board2_msg:
	db	'腶洁絩デ',7
	dw	varbuf,10
	db	'',0
	db	0
	endif

;---------------------------------------------------------------
;	show general message at screen bottom(oneline)
; input: string_ptr
; output:
;---------------------------------------------------------------
show_tell_msg:
	lm	x0,#1
	sub1	#79,char_height,y0
	dec	y0
	dec	y0
	lm	x1,#159
	lm	y1,#79
	lm	lcmd,#0
	jsr	block_draw
	lm	lcmd,#1
	jsr	square_draw

	;;show at last line
	ldx	#1
	sec
	lda	#79
	sbc	char_height
	tay
	jsr	show_one_line
	jsr	wait_key
	jmp	refresh_scroll

;------------------------------------------------
;	show message at top 2 lines
; input: string_ptr
;------------------------------------------------
show_talk_msg0:
	lm	key,#CR_KEY|80h
show_talk_msg:
	lda	char_height
	asl	a
	clc
	adc	#2
	sta	a1
	lm	lcmd,#0
	block	#1,#0,#159,a1
	lm	lcmd,#1
	jsr	square_draw

	ldx	#1
	ldy	#2
	lda	#2
	jsr	show_string
	bcc	show_talk_rts

	lm	cursor_posx,#19
	clc
	lda	char_height
	adc	#4
	sta	cursor_posy
	lm	cursor_mode,#FLASH_FLAG
	WAIT_TALK_KEY
	jmp	show_talk_msg

show_talk_rts:
	lm	cursor_mode,#0
	jmp	wait_key

;--------------------------------------------------
; input: located_class located_id
; output: cy (sec: stat=1 clc: stat=0)
; destroy: a1 a1h Xreg Yreg
;--------------------------------------------------
check_stat:
	cmp1	located_id,#KILLER_NPC
	beq	is_live_stat		;杀手总是活的(只要图上有)
	lm2	a1,#npc_stat_buf
to_check_stat:
	lda	located_id
	and	#7
	tax
	lda	located_id
	mlsr	a,3
	tay
	lda	(a1),y
	and	msktbl,x
	bne	is_live_stat

	clc
	rts
is_live_stat:
	sec
	rts

set_live_stat:
	jsr	check_stat
	bcs	stat_rts
	lda	(a1),y
	ora	msktbl,x
	sta	(a1),y
	rts

set_die_stat:
	jsr	check_stat
	bcc	stat_rts
	lda	msktbl,x
	eor	#0ffh
	and	(a1),y
	sta	(a1),y
	lm	npc_flag,#0ffh
	rts

stat_rts:
	rts

msktbl: 	db	80h,40h,20h,10h,08h,04h,02h,01h

;---------------------------------------------------------------
	end
