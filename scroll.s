;;******************************************************************
;;	scroll.s - scroll text for 5 lines screen
;;
;;	written by lian
;;******************************************************************
	include	h/gmud.h
	include	h/mud_funcs.h

	public	scroll
	public	ending
	
	extrn	divid2

DELAY_TIME	equ	30h
show_ptr	equ	a8
__base	equ	ScreenBuffer+160
        define  1,total_scr_line
        define  1,curr_scr_line
        define  1,count

;---------------------------------------------------------------------
; input: XregYreg
; output: cy (clc: 正常结束 sec: 按键中断)
;---------------------------------------------------------------------
ending:
	lda	#0eah
	sta	if_esc
	sta	if_esc+1	;禁止跳出
	lda	endx
	asl	a
	tax
	lda	end_tbl,x
	sta	HelpPtr
	lda	end_tbl+1,x
	sta	HelpPtr+1
	jmp	scroll1

scroll:
	ldxy	#theme_text	;!!!!!!
	stxy	HelpPtr
scroll1:
	lm	large_size_flag,#1
	jsr	get_disp_msg
	sta	total_scr_line
	dec	total_scr_line

	jsr	show_head
	UPDATELCD			;显示前5行及
	ldx	#0
write_loop1:	
	lda	lcdbuf,x
	sta	scroll_buf+320,x
	lda	lcdbuf+160,x
	sta	scroll_buf+480,x
	inx
	cpx	#160
	bne	write_loop1
	jsr	to_scroll
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;	calc total line
; input: HelpPtr
; output: Areg(lines)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
get_disp_msg:
	push	HelpPtr+1
	ldy	#0
	sty	a1h
send_loop:
	lda	(HelpPtr),y
	beq	send_end
	iny
	bne	send_loop
	inc	a1h
	inc	HelpPtr+1
	jmp	send_loop
send_end:
	sty	a1
	pull	HelpPtr+1

	lm2	a2,#CPR
	jsr	divid2
	lda	a1
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;初始化,显示头两行
;Input: none
;Output:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
show_head:
	ldx	#0
	ldy	#0
show_head_loop:
	lda	(HelpPtr),y
	sta	scrbuf,x
	iny
	inx
	cpx	#CPR
	bcc	show_head_loop

	ldx	#2*CPR
show_head_loop1:
	lda	(HelpPtr),y
	sta	scrbuf,x
	iny
	inx
	cpx	#CPR*5
	bcc	show_head_loop1
	move	#0,scrbuf+CPR,#CPR

	add	HelpPtr,#CPR
	lm	curr_scr_line,#3
	lm2	show_ptr,HelpPtr
	add	show_ptr,#3*CPR
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;	一段文章自动向上滚动
;Input:  A <= total_scr_line
;Output: Lcdbuf, 直接写屏
;Destory: scroll_buf
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
to_scroll:
	;
data_scroll_loop:
	jsr	write_line		;写一行

	lm	count,#0		;
scr_scroll_loop:
	lda	#VDPR
	jsr	do_scroll		;滚动一象素行
	jsr	do_delay
if_esc:	
	bcc	scr_scroll_end		;
	inc	count
	cmp1	count,#VDPR		;是否一整行完毕
	bcc	scr_scroll_loop

	inc	curr_scr_line
	cmp1	curr_scr_line,total_scr_line	;是否结束
	bcc	data_scroll_loop

	lm	curr_scr_line,#0
	lm2	show_ptr,HelpPtr
	;jmp	data_scroll_loop	;不循环
scr_scroll_end:
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;	将屏幕上内容整个向上移一像素行
;Input:  Areg (start line)
;Output: scroll_lcd
;Destory: a3 -- line number
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
do_scroll:
	sta	a3

scroll_loop:
	lda	a3
	asl	a
	tax
	ldy	#0
addr_loop:
	lda	scroll_lcd_addr,x
	sta	a1,y
	inx
	iny
	cpy	#4
	bcc	addr_loop

	ldy	#0
line_loop:
	lda	(a2),y
	sta	(a1),y
	iny
	cpy	#CPR
	bcc	line_loop

	inc	a3
	lda	a3
	cmp	#VDPR*(RPS+1)
	bcc	scroll_loop
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;将屏幕下一行搬到scrbuf 的第一行
;Input:  show_ptr
;Output: scroll_buf 第一行 show_ptr
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
write_line:
	ldy	#0
write_line_loop:
	lda	(show_ptr),y
	sta	scrbuf,y
	iny
	cpy	#CPR
	bcc	write_line_loop
	add	show_ptr,#CPR

	lm	lcdcv,#0
	BREAK_FUN	_Bupdate_one_line
	
	ldx	#0
write_loop2:	
	lda	lcdbuf,x
	sta	scroll_buf,x
	lda	lcdbuf+160,x
	sta	scroll_buf+160,x
	inx
	cpx	#160
	bne	write_loop2

	ldx	#0
write_loop3:
	lda	scroll_buf+320,x
	sta	lcdbuf,x
	lda	scroll_buf+480,x
	sta	lcdbuf+160,x
	inx
	cpx	#160
	bne	write_loop3
	
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;延时,并判断是否有ESC键按下
;Input: NONE
;Output: CLC 有Key press  SEC 正常结束
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
do_delay:
	lm	down_time,#DELAY_TIME
delay_loop:
	lda	down_time
	beq	delay_rts

	lm	watch_dog_timer_flag,#0
	lm	idlesec,#0		;dont auto shut

	lda	key
	bpl	delay_loop
	and	#7fh
	sta	key
	clc
	rts
delay_rts:
	sec
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
scroll_lcd_addr:
l	=	lcdbuf
	rept	80
	dw	l
l	=	l+CPR
	endr
l	=	scroll_buf
	rept	16
	dw	l
l	=	l+CPR
	endr

	if	scode
theme_text:
	db	'=====白金英雄坛====='
	db	'    在这件事没发生之'
	db	'前，我一直在平静地生'
	db	'活著；如果这件事没有'
	db	'发生，那么我会依然这'
	db	'样平静甚至有点单调地'
	db	'继续生活下去。可是最'
	db	'终它还是发生了，就是'
	db	'现在，在我按下按钮的'
	db	'时候，我启动了远古大'
	db	'陆英雄坛的时空转换装'
	db	'置。当我从时空扭曲的'
	db	'强大力场中恢复知觉的'
	db	'时候，我已经来到了这'
	db	'片传说中神秘的土地。'
	db	'这里无法考证年代，我'
	db	'所来到的地方好象是中'
	db	'原偏西的位置，一个不'
	db	'大不小的小镇，镇上行'
	db	'人混杂，还算热闹。从'
	db	'他们的交谈中我得知这'
	db	'里叫＂平安小镇＂。而'
	db	'当我注视自己的时候才'
	db	'发现，我变成了一个十'
	db	'四岁的少年！这里有什'
	db	'么秘密？这是造就英雄'
	db	'的融炉或是邪恶的渊源'
	db	'？我不知道，我只知道'
	db	'，从今以后，我的生活'
	db	'将完全改变．．．    '
	db	'                    '
	db	0

end_tbl:
	dw	ending1
	dw	ending2
	dw	ending3

ending1:
	db	'       *尾声*       '
	db	'我是谁：不要以为你真'
	db	'的打败了我，这只是剧'
	db	'情的安排．其实还有两'
	db	'个更精采的结......  '
	db	'画外音：快下场！你已'
	db	'经说的够多了．      '
	db	'    我走到六芒星阵中'
	db	'央，按下了时空转换的'
	db	'按钮．．．          '
	db	'                    '
	db	0
ending2:
	db	'       *尾声*       '
	db	'东方求败：为了所谓的'
	db	'正义，可以不择手段吗'
	db	'？我只是做了自己想做'
	db	'的事，我错了吗？倒是'
	db	'你，一直生活在正义的'
	db	'阴影下，失去了自我，'
	db	'那才是可悲呢．      '
	db	'    住口！你这样的人'
	db	'也配谈正义吗？      '
	db	'东方求败：想杀人灭口'
	db	'吗？可惜我还不想死．'
	db	'再见了．            '
	db	'    不知什么时候东方'
	db	'求败打开了时空转换装'
	db	'置．看着他渐渐变小的'
	db	'背影，我毫不犹豫地冲'
	db	'了上去．．．        '
	db	'                    '
	db	0
ending3:
	db	'       *尾声*       '
	db	'道德和尚：你赢了．但'
	db	'是请施主记住，正义终'
	db	'将战胜邪恶．        '
	db	'    只可惜你却看不到'
	db	'那一天了．我慢慢走近'
	db	'，一刀劈了下去．    '
	db	'    就象砍进棉花里，'
	db	'没有任何声音，道德和'
	db	'尚在一瞬间消失了．难'
	db	'道说．．．          '
	db	'    轰－！我惊异地发'
	db	'现，这一刀斩在了时空'
	db	'转换装置上．        '
	db	'    周围的景物在迅速'
	db	'的变更，感觉如同掉进'
	db	'了无尽的深渊．．．  '
	db	'                    '
	db	0
	
	else
theme_text:
	db	'=====フ璣动韭====='
	db	'    硂ンㄆ⊿祇ネぇ'
	db	'玡иキ繰ネ'
	db	'帝狦硂ンㄆ⊿Τ'
	db	'祇ネêи穦ㄌ礛硂'
	db	'妓キ繰Τ翴虫秸'
	db	'膥尿ネ琌程'
	db	'沧ウ临琌祇ネ碞琌'
	db	'瞷и秙'
	db	'и币笆环'
	db	'嘲璣动韭锣传杆'
	db	'竚讽и眖пΡ'
	db	'眏初い確谋'
	db	'и竒ㄓ硂'
	db	'肚弧い'
	db	'硂ń礚猭σ谍и'
	db	'┮ㄓよ禜琌い'
	db	'熬﹁竚ぃ'
	db	'ぃ马马︽'
	db	'睼馒临衡荐緓眖'
	db	'ユ酵いи眔硂'
	db	'ń々キ马々τ'
	db	'讽и猔跌'
	db	'祇瞷и跑Θ'
	db	'烦ぶ硂ńΤぐ'
	db	'盞硂琌硑碞璣动'
	db	'磕膌┪琌ǜ碿瞁方'
	db	'иぃ笵и笵'
	db	'眖さиネ'
	db	'盢Чэ跑    '
	db	'                    '
	db	0
	
end_tbl:	
	dw	ending1
	dw	ending2
	dw	ending3
	
ending1:	
	db	'       *Ю羘*       '
	db	'и琌街ぃ璶痷'
	db	'ゴ毖и硂琌粿'
	db	'薄逼ㄤ龟临Τㄢ'
	db	'弘眒挡......  '
	db	'礶е初'
	db	'竒弧镑      '
	db	'    иǐせ▇琍皚い'
	db	'ァ锣传'
	db	'秙          '
	db	'                    '
	db	0
ending2:
	db	'       *Ю羘*       '
	db	'狥よ―毖┮孔'
	db	'タ竡ぃ拒も琿盾'
	db	'и琌暗稱暗'
	db	'ㄆи岿盾琌'
	db	'ネタ竡'
	db	'潮紇アи'
	db	'ê琌磀㎡      '
	db	'    硂妓'
	db	'皌酵タ竡盾      '
	db	'狥よ―毖稱炳防'
	db 	'盾堡и临ぃ稱'
	db	'ǎ            '
	db	'    ぃぐ或狥よ'
	db	'―毖ゴ秨锣传杆'
	db	'竚帝亥亥跑'
	db	'璉紇и睝ぃ礢枯≧'
	db	'        '
	db	'                    '
	db	0
ending3:
	db	'       *Ю羘*       '
	db	'笵紈㎝﹟墓'
	db	'琌叫琁癘タ竡沧'
	db	'盢驹秤ǜ碿        '
	db	'    堡玱ぃ'
	db	'êぱи篊篊ǐ'
	db	'糀    '
	db	'    碞钩秈粗ń'
	db	'⊿Τヴ羘笵紈㎝'
	db	'﹟俐丁ア螟'
	db	'笵弧          '
	db	'    臚⌒и佩钵祇'
	db	'瞷硂辟'
	db 	'锣传杆竚        '
	db	'    ㏄瞅春ǔ硉'
	db	'跑稰谋奔秈'
	db	'礚荷瞏瞁  '
	db	'                    '
	db	0
	endif

;--------------------------------------------------------------------
	end
