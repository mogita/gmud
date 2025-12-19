;****************************************************
;
;	一些指令的服务程序(拜师, )
;	
;	writen by: 	pyh	
;
;	time:	2001/8/17	
;
;****************************************************
	include	h/id.h
	include	h/gmud.h
	include	h/mud_funcs.h

	public	baishi

	extrn	find_kf

; !目前不支持拜玩家为师
; !程序跨bank调用

;---------------------------------
; input:A(located_id)
; output:cy=0 (sucess) cy=1 (fail) 
;	 string_ptr(bank_text)
;----------------------------------
baishi:
	ldx	#0
search_loop:
	cmp	bashi_npc_tbl,x
	beq	find_it
	inx
	cpx	#BAISHI_NPC_NUM
	bcc	search_loop
	lm2	a9,#npc_suit_msg
	jmp	fail_rts

find_it:
	txa
	asl	a
	tax
	lda	baishi_tbl,x
	sta	a1
	inx	
	lda	baishi_tbl,x
	sta	a1h
	jmp	(a1)

	rts		;in case

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;(1)八卦门

;******************************
;	商剑鸣
;******************************

shangjianming:	
	lda	man_gender
	cmp	#1
	beq	bagua_gender
	cmp2	man_maxfp,#500
	bcc	shang_maxfp
	lda	#HUNYUAN_KF
	jsr	get_lvl
	cmp	#50
	bcc	shang_force_lvl
	lda	#BAGUAD_KF
	jsr	get_lvl
	cmp	#50
	bcc	shang_blade_lvl
	lm2	a9,#shang_suc_msg
	jmp	suc_rts
;-------------
shang_maxfp:
wang_maxfp:
	lm2	a9,#bagua_maxfp_msg
	jmp	fail_rts
shang_force_lvl:
wang_force_lvl:
	lm2	a9,#bagua_flvl_msg
	jmp	fail_rts
shang_blade_lvl:
	lm2	a9,#shang_blvl_msg
	jmp	fail_rts

;******************************
;	商宝震
;******************************
shangbaozhen:
	lda	man_gender
	cmp	#1
	beq	bagua_gender
	lm2	a9,#baozhen_suc_msg
	jmp	suc_rts
bagua_gender:
	lm2	a9,#bagua_gender_msg
	jmp	fail_rts

;******************************
;	王维扬
;******************************
wangweiyang:
	lda	man_gender
	cmp	#1
	beq	bagua_gender
	cmp2	man_maxfp,#800
	bcc	wang_maxfp
	lda	#HUNYUAN_KF
	jsr	get_lvl
	cmp	#100
	bcc	wang_force_lvl
	lda	#BAGUAD_KF
	jsr	get_lvl
	cmp	#100
	bcc	wang_blade_lvl
	lm2	a9,#wang_suc_msg
	jmp	suc_rts

wang_blade_lvl:
	lm2	a9,#wang_blvl_msg
	jmp	fail_rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;(2)花间派

;******************************
;	李清照
;******************************
liqingzhao:
	lda	man_gender
	beq	li_gender
	cmp1	man_int,#31
	bcs	liqingzhao_1
	cmp1	man_per,#25
	bcc	li_per
liqingzhao_1:
	lda	#LITERATE_KF
	jsr	get_lvl
	cmp	#100
	bcc	li_literate_lvl
	cmp2	man_maxfp,#1000
	bcc	li_force_lvl
	lm2	a9,#li_suc_msg
	jmp	suc_rts
;----------
li_per:
	lm2	a9,#li_per_msg
	jmp	fail_rts
li_literate_lvl:
	lm2	a9,#li_llvl_msg
	jmp	fail_rts
li_force_lvl:
	lm2	a9,#li_flvl_msg
	jmp	fail_rts


;******************************
;	平婆婆
;******************************
pingpopo:
	lda	man_gender
	beq	ping_gender
	lm2	a9,#ping_suc_msg
	jmp	suc_rts
;----------------
ping_gender:
li_gender:
sang_gender:
tang_gender:
	lm2	a9,#hua_gender_msg
	jmp	fail_rts

;******************************
;	桑轻虹
;******************************
sangqinghong:
	lda	man_gender
	beq	sang_gender
	lda	#MEIHUA_KF
	jsr	get_lvl
	cmp	#60
	bcc	sang_unarmed_lvl
	lm2	a9,#hua_suc_msg
	jmp	suc_rts	

sang_unarmed_lvl:
tang_unarmed_lvl:
	lm2	a9,#hua_ulvl_msg
	jmp	fail_rts

;******************************
;	唐晚词
;******************************
tangwanci:
	lda	man_gender
	beq	tang_gender
	lda	#MEIHUA_KF
	jsr	get_lvl
	cmp	#30
	bcc	tang_unarmed_lvl
	lm2	a9,#hua_suc_msg
	jmp	suc_rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;(3)红莲教

;******************************
;	方长老
;******************************
fangzhanglao:
	lm2	a9,#honglian_suc_msg
	jmp	suc_rts


;******************************
;	余鸿儒
;******************************
yuhongru:
	lda	#TONGJI_KF
	jsr	get_lvl
	cmp	#100
	bcc	yu_force_lvl
	cmp1	man_str,#30
	bcc	yu_str
	lm2	a9,#honglian_suc_msg	
	jmp	suc_rts
yu_force_lvl:
	lm2	a9,#yu_flvl_msg
	jmp	fail_rts
yu_str:
	lm2	a9,#yu_str_msg
	jmp	fail_rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;(4)东瀛一派

;******************************
;	和仲阳
;******************************
hezhongyang:
	lda	#RENSHU_KF
	jsr	get_lvl
	cmp	#120
	bcc	hezhong_force_lvl
	cmp1	man_str,#32
	bcc	hezhong_str	
	lm2	a9,#hezhong_suc_msg
	jmp	suc_rts
hezhong_force_lvl:
	lm2	a9,#naja_flvl_msg
	jmp	fail_rts
hezhong_str:
	lm2	a9,#naja_str_msg
	jmp	fail_rts
	
;******************************
;	花十郎
;******************************
meina:
	lda	#WUFA_KF
	jsr	get_lvl
	cmp	#60
	bcc	meina_unarmed_lvl
	lm2	a9,#naja_suc_msg
	jmp	suc_rts
meina_unarmed_lvl:
	lm2	a9,#huashi_ulvl_msg
	jmp	fail_rts


;******************************
;	藤王丸
;******************************
tengwangwan:
	lm2	a9,#naja_suc_msg
	jmp	suc_rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;(5)太极门

;******************************
;	苍月道长
;******************************
cangyue:
	lm2	a9,#taiji_suc_msg
	jmp	suc_rts


;******************************
;	古松道长
;******************************
gusong:
	lm2	a9,#taiji_suc_msg
	jmp	suc_rts
	
;******************************
;	清虚道长
;******************************
qingxu:
	cmp2	man_maxfp,#1500
	bcc	qingxu_maxfp
	lda	#TAIJIG_KF
	jsr	get_lvl
	cmp	#120
	bcc	qingxu_force_lvl
	lda	#TAIJIQ_KF
	jsr	get_lvl
	cmp	#100
	bcc	qingxu_unarmed_lvl
	cmp1	man_int,#28
	bcc	qingxu_int
	lm2	a9,#qingxu_suc_msg
	jmp	suc_rts
qingxu_maxfp:
	lm2	a9,#qingxu_maxfp_msg
	jmp	fail_rts
qingxu_force_lvl:
	lm2	a9,#qingxu_flvl_msg
	jmp	fail_rts
qingxu_unarmed_lvl:
	lm2	a9,#qingxu_ulvl_msg
	jmp	fail_rts
qingxu_int:
	lm2	a9,#qingxu_int_msg
	jmp	fail_rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;(6)雪山派

;******************************
;	雪山教头
;******************************
jiaotou:
	cmp1	man_dex,#22
	bcc	jiaotou_dex
	lm2	a9,#jiaotou_suc_msg
	jmp	suc_rts

;******************************
;	白瑞德
;******************************
bairuide:
	lda	#XUESHANG_KF
	jsr	get_lvl
	cmp	#100
	bcs	bairui_1
	cmp2	man_maxfp,#1200
	bcc	bairui_maxfp
bairui_1:
	cmp1	man_con,#32
	bcc	bairui_con
	lm2	a9,#bairui_suc_msg
	jmp	suc_rts
bairui_dex:
jiaotou_dex:
fengwan_dex:
	lm2	a9,#xueshan_dex_msg
	jmp	fail_rts
bairui_maxfp:
	lm2	a9,#bairui_maxfp_msg
	jmp	fail_rts
bairui_con:
	lm2	a9,#bairui_con_msg
	jmp	fail_rts
	
;******************************
;	封万剑
;******************************
fengwanjian:
	cmp1	man_dex,#23
	bcc	fengwan_dex
	lda	#XUESHANG_KF
	jsr	get_lvl
	cmp	#40
	bcc	fengwan_force_lvl
	lm2	a9,#fengwan_suc_msg
	jmp	suc_rts
fengwan_force_lvl:
	lm2	a9,#fengwan_flvl_msg
	jmp	fail_rts

;----------------------------
; input:A(kf_id)
; output:A(kf_lvl)
;----------------------------
get_lvl:
        sta     kf_id
        jsr 	find_kf
        iny
        lda     man_kf,y
        rts

;----------------------
; input:  a9
; output: string_ptr
;----------------------
move_to_img:
	ldy	#0
move_img_loop:
	lda	(a9),y
	sta	img_buf,y
	iny
	cpy	#200
	bcc	move_img_loop
	iny
	lm2	string_ptr,#img_buf
	rts
;----------------------


fail_rts:
	jsr	move_to_img
	sec
	rts
suc_rts:
	jsr	move_to_img
	clc
	rts

;----------------------
bashi_npc_tbl:
	db	JIANMING_NPC
	db	BAOZHEN_NPC
	db	WEIYANG_NPC
	db	QINGZHAO_NPC
	db	PINGPOPO_NPC
	db	QINGHONG_NPC
	db	WANGCI_NPC
	db	FANGZHANGLAO_NPC
	db	YUHONGRU_NPC
	db	ZHONGYANG_NPC
	db	MEINA_NPC
	db	TENGWANG_NPC
	db	CANGYUE_NPC
	db	GUSONG_NPC
	db	QINGXU_NPC
	db	XJIAOTOU_NPC
	db	BAIRUIDE_NPC
	db	WANJIAN_NPC
BAISHI_NPC_NUM	equ	$-bashi_npc_tbl
baishi_tbl:
	dw	shangjianming
	dw	shangbaozhen
	dw	wangweiyang
	dw	liqingzhao
	dw	pingpopo
	dw	sangqinghong
	dw	tangwanci
	dw	fangzhanglao
	dw	yuhongru
	dw	hezhongyang
	dw	meina
	dw	tengwangwan
	dw	cangyue
	dw	gusong
	dw	qingxu
	dw	jiaotou
	dw	bairuide
	dw	fengwanjian

	if	scode
;----------------------------msg data
bagua_maxfp_msg:
	db	'你内力不足，无法修习八卦门高深武功。',0,0
bagua_flvl_msg:
	db	'你混元一气功火候不够，无法修习八卦门高深武功。',0,0
shang_blvl_msg:
	db	'你还是先将刀法练好再说吧。',0,0
shang_suc_msg:
	db	'好吧，从今天起我亲受你功夫，你和宝震就是师兄弟了。',0,0
baozhen_suc_msg:
	db	'好吧，我暂且收下你，不过我爹的功夫我只学会三成，有机会你再向他老人家请教吧。',0,0
wang_blvl_msg:
	db	'八卦刀是我派绝学，想当年老夫就凭一把八卦紫金刀闯荡天下，你还是先将刀法练好再说吧。',0,0
wang_suc_msg:
	db	'很好，没想到老夫就破例收你做关门弟子。',0,0
bagua_gender_msg:
	db	'我八卦门功夫一向传男不传女，你还是另择名师吧。',0,0
hua_gender_msg:
	db	'我花间派向来只收女弟子,你还是另择名师吧。',0,0
li_per_msg:
	db	'我的嫡传弟子莫不是聪明伶俐，美貌如花，收你入门岂不有损我花间派的名头？',0,0
li_llvl_msg:
	db	'我花间派各路武功均蕴有深意，你读书识字基础不够，焉能领会高深武功？',0,0
li_flvl_msg:
	db	'你内力修为不足，还是下去勤修好了再来吧！',0,0
li_suc_msg:
	db	'有你这样伶俐俊秀的弟子相伴左右也是乐事，为师一定好好点拨于你。',0,0
ping_suc_msg:
	db	'我花间派文武双修，多加努力吧。',0,0
hua_ulvl_msg:
	db	'你一剪梅花手功夫尚未纯熟，兵刃功夫又怎学得？',0,0
hua_suc_msg:
	db	'掌门人要求只收俊俏女子...不过...好吧,我就收下你了。',0,0
honglian_suc_msg:
	db	'很好，牢记红莲教义，跟我勤修武功吧。',0,0
yu_flvl_msg:
	db	'你普天同济心法火候不够，无法修习更高深武学。',0,0
yu_str_msg:
	db	'你膂力不足，无法领会乱披风杖法的精髓。',0,0
naja_flvl_msg:
	db	'扶桑功夫全需忍术支持,你还是下去勤修好了再来吧！',0,0
naja_str_msg:
	db	'我派一刀流刀法以威猛著称，力气不够是难有进境的！',0,0
hezhong_suc_msg:
	db	'你要多加努力，把我扶桑伊贺一派绝学发扬光大。',0,0
huashi_ulvl_msg:
	db	'一刀流技法讲究出出手狠辣，你无法拳修为尚且不够，如何能领会高深武功？',0,0
naja_suc_msg:
	db	'你随我好好练吧,保你以后飞黄腾达.',0,0
taiji_suc_msg:
	db	'难得你有志武学，不过常言道太极三年不伤人，需得有常恒之心才能在太极门中出人头地。',0,0
qingxu_maxfp_msg:
	db	'你内力不足，无法修习道家高深武功。',0,0
qingxu_flvl_msg:
	db	'你太极神功火候不够，无法修习道家高深武功。',0,0
qingxu_ulvl_msg:
	db	'太极拳是我派精华，还是专心将其练好再说吧。',0,0
qingxu_int_msg:
	db	'太极剑讲究意在剑先，悟性不够难于领会其理。',0,0
qingxu_suc_msg:
	db	'很好，没想到老夫有生之年又觅到一可塑之才。',0,0
xueshan_dex_msg:
	db	'我雪山派武学主旨为招数精妙，依我看你的资质似乎不宜？',0,0
jiaotou_suc_msg:
	db	'很好,你跟著我勤加练习，日后如能和封师兄或白老爷子学上几招，那可终身受用。',0,0
bairui_maxfp_msg:
	db	'我雪山独门武功雪影擒拿手需要深厚内力才可运用，我看你还是下去勤修好了再来吧！',0,0
bairui_con_msg:
	db	'擒拿手需强劲内力，根骨太差进境缓慢，你还是先打好基本功再说吧！',0,0
bairui_suc_msg:
	db	'很好，你多加努力，他日必有所成。',0,0
fengwan_flvl_msg:
	db	'你现在的雪山内功太薄弱，无法领会精妙的雪山剑法，还是学好再来吧.',0,0
fengwan_suc_msg:
	db	'很好，你多加努力，他日争取将雪山剑派在你手中发扬光大。',0,0
npc_suit_msg:
	db	'?',0,0
	else
;----------------------------msg data
bagua_maxfp_msg:
	db	'ずぃì礚猭策蔼瞏猌',0,0
bagua_flvl_msg:
	db	'睼じぃ镑礚猭策蔼瞏猌',0,0
shang_blvl_msg:
	db	'临琌盢猭絤弧',0,0
shang_suc_msg:
	db	'眖さぱ癬и克ひ㎝腳綺碞琌畍',0,0
baozhen_suc_msg:
	db	'и既Μぃ筁и疪ひи厩穦ΘΤ诀穦ρ產叫毙',0,0
wang_blvl_msg:
	db	'琌и荡厩稱讽ρひ碞咎р档卖亢ぱ临琌盢猭絤弧',0,0
wang_suc_msg:
	db	'⊿稱ρひ碞瘆ㄒΜ暗闽',0,0
bagua_gender_msg:
	db	'иひ肚╧ぃ肚﹑临琌拒畍',0,0
hua_gender_msg:
	db	'и丁ㄓΜ,临琌拒畍',0,0
li_per_msg:
	db	'и罐肚馋ぃ琌羙玏华Μ癦ぃΤ穕и丁繷',0,0
li_llvl_msg:
	db	'и丁隔猌А沫Τ瞏種弄醚膀娄ぃ镑瞛烩穦蔼瞏猌',0,0
li_flvl_msg:
	db	'ずぃì临琌对ㄓ',0,0
li_suc_msg:
	db	'Τ硂妓玏玊╭︸オ琌贾ㄆ畍﹚翴挤',0,0
ping_suc_msg:
	db	'и丁ゅ猌蛮',0,0
hua_ulvl_msg:
	db	'芭宾もひ﹟ゼ剪ひ厩眔',0,0
hua_suc_msg:
	db	'磝璶―Μ玊玁...ぃ筁...,и碞Μ',0,0
honglian_suc_msg:
	db	'╟癘浆毙竡蛤и对猌',0,0
yu_flvl_msg:
	db	'炊ぱ蕾み猭ぃ镑礚猭策蔼瞏猌厩',0,0
yu_str_msg:
	db	'籑ぃì礚猭烩穦睹┸猭弘盆',0,0
naja_flvl_msg:
	db	'нひ惠гズや,临琌对ㄓ',0,0
naja_str_msg:
	db	'и瑈猭瞨帝嘿ぃ镑琌螟Τ秈挂',0,0
hezhong_suc_msg:
	db	'璶ринレ禤荡厩祇喘',0,0
huashi_ulvl_msg:
	db	'瑈м猭量╯も欢礚猭﹟ぃ镑烩穦蔼瞏猌',0,0
naja_suc_msg:
	db	'繦и絤,玂独乃笷.',0,0
taiji_suc_msg:
	db	'螟眔Τв猌厩ぃ筁盽ē笵び伐ぃ端惠眔Τ盽ぇみび伐い繷',0,0
qingxu_maxfp_msg:
	db	'ずぃì礚猭策笵產蔼瞏猌',0,0
qingxu_flvl_msg:
	db	'び伐ぃ镑礚猭策笵產蔼瞏猌',0,0
qingxu_ulvl_msg:
	db	'び伐琌и弘地临琌盡み盢ㄤ絤弧',0,0
qingxu_int_msg:
	db	'び伐糃量╯種糃┦ぃ镑螟烩穦ㄤ瞶',0,0
qingxu_suc_msg:
	db	'⊿稱ρひΤネぇ砎鹅ぇ',0,0
xueshan_dex_msg:
	db	'и撤猌厩Ξ┷计弘Мㄌи戈借ぃ﹜',0,0
jiaotou_suc_msg:
	db	',蛤帝и对絤策ら㎝畍┪フρ份厩┷ê沧ōノ',0,0
bairui_maxfp_msg:
	db	'и撤縒猌撤紇距も惠璶瞏玴ず笲ノи临琌对ㄓ',0,0
bairui_con_msg:
	db	'距も惠眏玪ず癌び畉秈挂絯篊临琌ゴ膀セ弧',0,0
bairui_suc_msg:
	db	'らゲΤ┮Θ',0,0
fengwan_flvl_msg:
	db	'瞷撤ずび痢畓礚猭烩穦弘М撤糃猭临琌厩ㄓ.',0,0
fengwan_suc_msg:
	db	'ら盢撤糃もい祇喘',0,0
npc_suit_msg:
	db	'?',0,0
	endif

	end
