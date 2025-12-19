;;******************************************************************
;;	npc.s - mud dialog (man to npc)
;;
;;	written by lian
;;******************************************************************
	include	h/gmud.h

	public	get_result_msg
	public	get_py_action

	extrn	getms

;-----------------------------------------------------
; input: Areg(weapon)
; output: string_ptr
;-----------------------------------------------------
get_py_action:
	cmp	#80h
	bcs	have_weapon
	jsr	bare_parry
	jmp	py_rts
have_weapon:
	jsr	weapon_parry
py_rts:

	ldy	#0ffh
msg_loop:
	iny
	lda	(string_ptr),y
	sta	img_buf,y
	bne	msg_loop
	iny
	sta	img_buf,y
	lm2	string_ptr,#img_buf
	rts

;-------------------------------
bare_parry:
	jsr	getms
	and	#1
	asl	a
	tax
	lm20x	string_ptr,unarmed_parry_msg
	rts

;-------------------------------
weapon_parry:
	jsr	getms
	and	#3
	asl	a
	tax
	lm20x	string_ptr,parry_msg_tbl
	rts

;--------------------------------------------------------------------
; parry message
;--------------------------------------------------------------------
parry_msg_tbl:
	dw	parry1_msg
	dw	parry2_msg
	dw	parry3_msg
	dw	parry4_msg
unarmed_parry_msg:
	dw	unarmed1_parry
	dw	unarmed2_parry

	if	scode
parry1_msg	db	'只听见「锵」一声，被$n格开了',0
parry2_msg	db	'结果「当」地一声被$n挡开了',0
parry3_msg	db	'但是被$n用手中兵刃架开',0
parry4_msg	db	'但是$n身子一侧，用手中兵刃格开',0
unarmed1_parry	db	'但是被$n格开了',0
unarmed2_parry	db	'结果被$n挡开了',0
	else
parry1_msg	db	'钮ǎ抿羘砆$n秨',0
parry2_msg	db	'挡狦讽羘砆$n咀秨',0
parry3_msg	db	'琌砆$nノもい琜秨',0
parry4_msg	db	'琌$nō凹ノもい秨',0
unarmed1_parry	db	'琌砆$n秨',0
unarmed2_parry	db	'挡狦砆$n咀秨',0
	endif

;--------------------------------------------------------------------
; input: Areg(ratio) a9(wound_flag) Yreg(damage_type) a8(damage_point)
; ouoput: string_ptr
;--------------------------------------------------------------------
get_result_msg:
	jsr	get_status_msg	;input:Areg a9 !!dont destroy Yreg
	lm2	a2,string_ptr
	jsr	get_damage_msg	;input:Yreg a8
	lm2	a1,string_ptr

	;move string_ptr a2==> img_buf
	move	result_tip,img_buf,#4
	ldx	#3
	ldy	#0ffh
msg1_loop:
	inx
	iny
	lda	(a1),y
	sta	img_buf,x
	bne	msg1_loop

	;inx		;是否覆盖0
	lda	#'('
	sta	img_buf,x
	inx
	lda	#'$'
	sta	img_buf,x
	inx
	lda	#'n'
	sta	img_buf,x

	ldy	#0ffh
msg2_loop:
	inx
	iny
	lda	(a2),y
	sta	img_buf,x
	bne	msg2_loop
	lda	#')'
	sta	img_buf,x
	inx
	lda	#0
	sta	img_buf,x
	inx
	sta	img_buf,x
	lm2	string_ptr,#img_buf
	rts

	if	scode
result_tip	db	'结果'
	else
result_tip	db	'挡狦'
	endif
;--------------------------------------------------------------------
; input: a8 Yreg
; output: string_ptr
; destroy: a1 a1h
;--------------------------------------------------------------------
MAX_TYPE	equ	6
get_damage_msg:
	tya
	;*********容错代码********
	cmp	#MAX_TYPE
	bcc	$+4
	lda	#0
	;*********容错代码********
	asl	a
	tax
	lm20x	a1,damage_msg_tbl

	lda	a8
	ora	a8+1
	beq	get_damage0_msg

	ldx	#7
	cmp2	a8,#0ffh
	bcs	get_damagebig_msg

	ldx	#0ffh
next_damage_msg:
	inx
	cmp	damage_msg_data,x
	bcs	next_damage_msg
get_damagebig_msg:

	txa
	asl	a
	tay
	lda	(a1),y
	sta	string_ptr
	iny
	lda	(a1),y
	sta	string_ptr+1
	rts

get_damage0_msg:
	lm2	string_ptr,#damage0_msg
	rts

;--------------------------------------------------------------------
; input: Areg(ratio)
; output: string_ptr
; destroy:
;--------------------------------------------------------------------
get_status_msg:
	tax
	bne	$+4
	lda	#1
	ldx	#0ffh
next_status_msg:
	inx
	cmp	status_msg_data,x
	ble	next_status_msg
	txa
	asl	a
	tax
	lm20x	string_ptr,status_msg_tbl
	lda	a9
	ora	a9h
	bne	$+3
	rts
	lm20x	string_ptr,eff_status_tbl
	rts

;--------------------------------------------------------------------
; damage message
;--------------------------------------------------------------------
damage_msg_data:
	db	10,20,40,80,120,160,240,0ffh

damage_msg_tbl:
	dw	t0damage_msg_tbl
	dw	t1damage_msg_tbl
	dw	t2damage_msg_tbl
	dw	t3damage_msg_tbl
	dw	t4damage_msg_tbl
	dw	t5damage_msg_tbl

t0damage_msg_tbl:		;伤害
	dw	t0damage10_msg
	dw	t0damage20_msg
	dw	t0damage40_msg
	dw	t0damage80_msg
	dw	t0damage120_msg
	dw	t0damage160_msg
	dw	t0damage240_msg
	dw	t0damagebig_msg
t1damage_msg_tbl:		;割伤 擦伤
	dw	t1damage10_msg
	dw	t1damage20_msg
	dw	t1damage40_msg
	dw	t1damage80_msg
	dw	t1damage120_msg
	dw	t1damage160_msg
	dw	t1damage240_msg
	dw	t1damagebig_msg
t2damage_msg_tbl:		;刺伤
	dw	t2damage10_msg
	dw	t2damage20_msg
	dw	t2damage40_msg
	dw	t2damage80_msg
	dw	t2damage120_msg
	dw	t2damage160_msg
	dw	t2damage240_msg
	dw	t2damagebig_msg
t3damage_msg_tbl:		;瘀伤
	dw	t3damage10_msg
	dw	t3damage20_msg
	dw	t3damage40_msg
	dw	t3damage80_msg
	dw	t3damage120_msg
	dw	t3damage160_msg
	dw	t3damage240_msg
	dw	t3damagebig_msg
t4damage_msg_tbl:		;内伤
	dw	t4damage10_msg
	dw	t4damage20_msg
	dw	t4damage40_msg
	dw	t4damage80_msg
	dw	t4damage120_msg
	dw	t4damage160_msg
	dw	t4damage240_msg
	dw	t4damagebig_msg
t5damage_msg_tbl:		;抓伤
	dw	t5damage10_msg
	dw	t5damage20_msg
	dw	t5damage40_msg
	dw	t5damage80_msg
	dw	t5damage120_msg
	dw	t5damage160_msg
	dw	t5damage240_msg
	dw	t5damagebig_msg

	if	scode
damage0_msg	db	'没有造成任何伤害',0
;
t0damage10_msg	db	'只对$n勉强造成轻微的伤害',0
t0damage20_msg	db	'对$n造成轻微的伤害',0
t0damage40_msg	db	'对$n造成一处伤害',0
t0damage80_msg	db	'对$n造成颇为严重的伤害',0
t0damage120_msg	db	'对$n造成相当严重的伤害',0
t0damage160_msg	db	'对$n造成十分严重的伤害',0
t0damage240_msg	db	'对$n造成极其严重的伤害',0
t0damagebig_msg	db	'对$n造成非常可怕的严重伤害',0
;
t1damage10_msg	db	'只轻轻地划破$n的皮肉',0
t1damage20_msg	db	'划出一道细长的血痕',0
t1damage40_msg	db	'给$n割出一道伤口',0
t1damage80_msg	db	'$n被划出一道血淋淋的伤口',0
t1damage120_msg
t1damage160_msg	db	'$n被划出一道又长又深的伤口',0
t1damage240_msg
t1damagebig_msg	db	'$n被砍出一道深及见骨的可怕伤口',0
;
t2damage10_msg	db	'只轻轻地刺破$n皮肉',0
t2damage20_msg	db	'在$n身上刺出一个创口',0
t2damage40_msg	db	'$n被刺入了寸许',0
t2damage80_msg	db	'刺得$n退了几步',0
t2damage120_msg
t2damage160_msg	db	'刺出一个血肉模糊的伤口',0
t2damage240_msg
t2damagebig_msg	db	'$n被刺了个透明窟窿,鲜血飞溅',0
;
t3damage10_msg	db	'只是轻轻地碰到$n',0
t3damage20_msg	db	'在$n的伤处造成一处瘀青',0
t3damage40_msg	db	'一击命中，$n被打肿了一块老高',0
t3damage80_msg	db	'一击命中，$n痛苦地闷哼了一声',0
t3damage120_msg	db	'「砰」地一声，$n退了两步',0
t3damage160_msg	db	'$n连退了好几步，差一点摔倒',0
t3damage240_msg	db	'重重地击中，$n吐出一口鲜血',0
t3damagebig_msg	db	'一声巨响，$n像捆稻草般飞了出去',0
;
t4damage10_msg	db	'$n退了半步，毫发无损',0
t4damage20_msg	db	'给$n造成一处瘀伤',0
t4damage40_msg	db	'一击命中，$n痛得弯下腰',0
t4damage80_msg	db	'$n闷哼了一声，显然受了点内伤',0
t4damage120_msg	db	'$n脸色一下变得惨白，连退了好几步',0
t4damage160_msg	db	'$n摇摇晃晃,一跤摔倒在地',0
t4damage240_msg	db	'「轰」地一声，$n口中鲜血狂喷而出',0
t4damagebig_msg	db	'$n一声惨叫，像滩软泥般塌了下去',0
;
t5damage10_msg	db	'只是抓破$n的一点皮',0
t5damage20_msg	db	'把$n抓出一条淡淡的血痕',0
t5damage40_msg	db	'抓下了$n的一小块儿皮肉',0
t5damage80_msg	db	'一爪命中，$n被抓出五条血沟',0
t5damage120_msg	db	'$n皮开肉破,鲜血流了下来',0
t5damage160_msg	db	'$n被抓出了五个血洞，鲜血急喷',0
t5damage240_msg	db	'$n被连皮带肉抓下一大块，露出了骨头',0
t5damagebig_msg	db	'「喀嚓」一声，$n的骨头被抓得粉碎',0
	else
damage0_msg	db	'⊿Τ硑Θヴ端甡',0
;
t0damage10_msg	db	'癸$n玧眏硑Θ淮稬端甡',0
t0damage20_msg	db	'癸$n硑Θ淮稬端甡',0
t0damage40_msg	db	'癸$n硑Θ矪端甡',0
t0damage80_msg	db	'癸$n硑Θ会腨端甡',0
t0damage120_msg	db	'癸$n硑Θ讽腨端甡',0
t0damage160_msg	db	'癸$n硑Θだ腨端甡',0
t0damage240_msg	db	'癸$n硑Θ伐ㄤ腨端甡',0
t0damagebig_msg	db	'癸$n硑Θ獶盽┤腨端甡',0
;
t1damage10_msg	db	'淮淮瘆$nブψ',0
t1damage20_msg	db	'笵灿﹀勃',0
t1damage40_msg	db	'倒$n澄笵端',0
t1damage80_msg	db	'$n砆笵﹀睴睴端',0
t1damage120_msg
t1damage160_msg	db	'$n砆笵瞏端',0
t1damage240_msg
t1damagebig_msg	db	'$n砆笵瞏のǎ癌┤端',0
;
t2damage10_msg	db	'淮淮瘆$nブψ',0
t2damage20_msg	db	'$nō承',0
t2damage40_msg	db	'$n砆砛',0
t2damage80_msg	db	'眔$n癶˙',0
t2damage120_msg
t2damage160_msg	db	'﹀ψ家絢端',0
t2damage240_msg
t2damagebig_msg	db	'$n砆硓竇罧,翧﹀聁',0
;
t3damage10_msg	db	'琌淮淮窱$n',0
t3damage20_msg	db	'$n端矪硑Θ矪凤獵',0
t3damage40_msg	db	'阑㏑い$n砆ゴ竳遏ρ蔼',0
t3damage80_msg	db	'阑㏑い$n礹璚磂羘',0
t3damage120_msg	db	'痽羘$n癶ㄢ˙',0
t3damage160_msg	db	'$n硈癶˙畉翴篖',0
t3damage240_msg	db	'阑い$n翧﹀',0
t3damagebig_msg	db	'羘エ臫$n钩絖',0
;
t4damage10_msg	db	'$n癶˙睝祇礚穕',0
t4damage20_msg	db	'倒$n硑Θ矪凤端',0
t4damage40_msg	db	'阑㏑い$n礹眔舠竬',0
t4damage80_msg	db	'$n磂羘陪礛翴ず端',0
t4damage120_msg	db	'$n羪︹跑眔篏フ硈癶˙',0
t4damage160_msg	db	'$n穘穘,给篖',0
t4damage240_msg	db	'臚羘$nい翧﹀╣糛τ',0
t4damagebig_msg	db	'$n羘篏钩舮硁猟厄',0
;
t5damage10_msg	db	'琌ъ瘆$n翴ブ',0
t5damage20_msg	db	'р$nъ兵睭睭﹀勃',0
t5damage40_msg	db	'ъ$n遏ㄠブψ',0
t5damage80_msg	db	'㏑い$n砆ъき兵﹀肪',0
t5damage120_msg	db	'$nブ秨ψ瘆,翧﹀瑈ㄓ',0
t5damage160_msg	db	'$n砆ъき﹀瑌翧﹀糛',0
t5damage240_msg	db	'$n砆硈ブ盿ψъ遏臩癌繷',0
t5damagebig_msg	db	'池炖羘$n癌繷砆ъ眔窰',0
	endif

;---------------------------------------------------------------------
; status report
;---------------------------------------------------------------------
status_msg_data:
	db	99,95,90,80,60,40,30,20,10,5,0

status_msg_tbl:
	dw	status100_msg
	dw	status95_msg
	dw	status90_msg
	dw	status80_msg
	dw	status60_msg
	dw	status40_msg
	dw	status30_msg
	dw	status20_msg
	dw	status10_msg
	dw	status10_msg
	dw	status0_msg
eff_status_tbl:
	dw	eff_status100_msg
	dw	eff_status95_msg
	dw	eff_status90_msg
	dw	eff_status80_msg
	dw	eff_status60_msg
	dw	eff_status40_msg
	dw	eff_status30_msg
	dw	eff_status20_msg
	dw	eff_status10_msg
	dw	eff_status5_msg
	dw	eff_status0_msg

	if	scode
status100_msg	db	'看起来充满活力，一点也不累',0
status95_msg	db	'似乎有些疲惫，但是十分有活力',0
status90_msg	db	'看起来可能有些累了',0
status80_msg	db	'动作似乎开始有点不太灵光',0
status60_msg	db	'气喘嘘嘘，看起来状况并不太好',0
status40_msg	db	'十分疲惫，看来需要好好休息了',0
status30_msg	db	'已经头重脚轻，正在勉力支撑',0
status20_msg	db	'看起来已经力不从心了',0
status10_msg	db	'摇头晃脑，眼看就要倒在地上',0
status0_msg	db	'已经陷入半昏迷状态',0
	else
status100_msg	db	'癬ㄓ骸翴ぃ仓',0
status95_msg	db	'Τㄇ痟疚琌だΤ',0
status90_msg	db	'癬ㄓΤㄇ仓',0
status80_msg	db	'笆秨﹍Τ翴ぃび艶',0
status60_msg	db	'齿糔糔癬ㄓ猵ぃび',0
status40_msg	db	'だ痟疚ㄓ惠璶ヰ',0
status30_msg	db	'竒繷竲淮タ玧や嫉',0
status20_msg	db	'癬ㄓ竒ぃ眖み',0
status10_msg	db	'穘繷福泊碞璶',0
status0_msg	db	'竒炒癵篈',0
	endif

	if	scode
eff_status100_msg	db	'看起来气血充盈，并没有受伤',0
eff_status95_msg	db	'似乎受了点轻伤，不过看不出来',0
eff_status90_msg	db	'看起来可能受了点轻伤',0
eff_status80_msg	db	'受了几处伤，不过似乎并不碍事',0
eff_status60_msg	db	'受伤不轻，看起来状况并不太好',0
eff_status40_msg	db	'动作开始散乱，看来受的伤不轻',0
eff_status30_msg	db	'已经伤痕累累，正在勉力支撑',0
eff_status20_msg	db	'受伤相当重，只怕有生命危险',0
eff_status10_msg	db	'伤重之下已经难以支撑',0
eff_status5_msg		db	'受伤过重，已经命在旦夕了',0
eff_status0_msg		db	'受伤过重，随时都可能断气',0
	else
eff_status100_msg	db	'癬ㄓ﹀⊿Τ端',0
eff_status95_msg	db	'翴淮端ぃ筁ぃㄓ',0
eff_status90_msg	db	'癬ㄓ翴淮端',0
eff_status80_msg	db	'矪端ぃ筁ぃ锚ㄆ',0
eff_status60_msg	db	'端ぃ淮癬ㄓ猵ぃび',0
eff_status40_msg	db	'笆秨﹍床睹ㄓ端ぃ淮',0
eff_status30_msg	db	'竒端勃仓仓タ玧や嫉',0
eff_status20_msg	db	'端讽┤Τネ㏑繧',0
eff_status10_msg	db	'端ぇ竒螟や嫉',0
eff_status5_msg		db	'端筁竒㏑ス',0
eff_status0_msg		db	'端筁繦常耞',0
	endif

;--------------------------------------------------------------------
	end
