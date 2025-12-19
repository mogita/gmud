	include	h/id.h
	include h/gmud.h

	public	npc_data_tbl
	public	kf_addr_tbl

dd	macro	val
	dw	val%65536
	dw	val/65536
	endm

text_class_tbl:
	dw	npc_data_tbl	;name
	dw	npc_data_tbl	;data
	dw	kf_addr_tbl	;kf
	dw	other_addr_tbl	;other

	extrn	npc_id_tbl
	extrn	npc_quest_tbl
	
	dw	npc_id_tbl
	dw	npc_quest_tbl
	dw	npc_exp_tbl
	dw	perform_tbl
	dw	goods_desc_tbl
	

npc_data_tbl:	;125
	dw	none_npc
	dw	aqing
	dw	boy
	dw	bukuai
	dw	caihuad
	dw	cooker
	dw	cunzhang
	dw	daxia
	dw	dujiaod
	dw	flower
	dw	furen
	dw	gelangtai
	dw	daode
	dw	gongzi
	dw	guanshi1
	dw	guanshi2
	dw	guard
	dw	guest
	dw	heiyid
	dw	hetieshou
	dw	hexi
	dw	liumang
	dw	liumangtou
	dw	mao17
	dw	whitelee
	dw	oldlady
	dw	pingyizhi
	dw	seller
	dw	shutong
	dw	tailor1
	dw	tailor2
	dw	teacher
	dw	tiaofu
	dw	tuanding
	dw	tufu
	dw	waiter
	dw	xunbu
	dw	yanshang
	dw	zahuofan
	dw	baozhen
	dw	bjiaotou
	dw	chunhua
	dw	huyuan
	dw	jianjie
	dw	jianming
	dw	jianying
	dw	laotai
	dw	pingasi
	dw	weiyang
	dw	xingkong
	dw	xu
	dw	yan
	dw	zhuangding
	dw	chahua
	dw	gongsun
	dw	hongfu
	dw	luzhu
	dw	pingpopo
	dw	qinghong
	dw	qingzhao
	dw	ruhua
	dw	ruipopo
	dw	rushi
	dw	shishi
	dw	shishu
	dw	siqi
	dw	tingqin
	dw	wangci
	dw	xiaohong
	dw	xuetao
	dw	yinniang
	dw	baiyijiao
	dw	chonger
	dw	chuhongdeng
	dw	fangzhanglao
	dw	hanzhanglao
	dw	heiyijiao
	dw	hongyijiao
	dw	lanyijiao
	dw	qilintian
	dw	tangsier
	dw	yuhongru
	dw	bingwei
	dw	daxiong
	dw	huowu
	dw	langren1
	dw	langren2
	dw	muzi
	dw	meina
	dw	sun
	dw	tailang
	dw	tengwang
	dw	tianjing
	dw	yebi
	dw	youjing
	dw	zhongyang
	dw	caiyao
	dw	cangyue
	dw	gusong
	dw	guxu
	dw	mingyue
	dw	qingfeng
	dw	qingxu
	dw	shaofan
	dw	taohua
	dw	tufei1
	dw	tufei2
	dw	xiangke
	dw	yingke
	dw	zhike
	dw	axiu
	dw	bairuide
	dw	fulai
	dw	ouyang
	dw	qiangang
	dw	qianmeng
	dw	qianrou
	dw	shipopo
	dw	wanhong
	dw	wanjian
	dw	wanren
	dw	wanzhong
	dw	wanyi
	dw	xjiaotou
	dw	xuebao
	dw	0	;killer
	dw	boss1
	dw	boss2
	dw	boss3

	;kf text
kf_addr_tbl:	;39+7
	dw	0	;force
	dw	bare_msg_tbl
	dw	sword_msg_tbl
	dw	blade_msg_tbl
	dw	club_msg_tbl
	dw	staff_msg_tbl
	dw	whip_msg_tbl
	dw	dodge_msg_tbl
	dw	0	;parry
	dw	0	;literate
	dw	0	;looks
	dw	baguad_addr
	dw	baguaz_addr
	dw	bazhen_addr
	dw	hunyuan_addr
	dw	youlong_addr
	dw	huafei_addr
	dw	huatuan_addr
	dw	liu_addr
	dw	meihua_addr
	dw	sanhua_addr
	dw	hexiang_addr
	dw	jiaoyi_addr
	dw	pifeng_addr
	dw	taizu_addr
	dw	tongji_addr
	dw	renshu_addr
	dw	wufa_addr
	dw	wuying_addr
	dw	yidao_addr
	dw	taijij_addr
	dw	taijiq_addr
	dw	taijig_addr
	dw	wanliu_addr
	dw	xuanxu_addr
	dw	taxue_addr
	dw	xueshang_addr
	dw	xueshan0_addr
	dw	xueshanj_addr
	dw	xueying_addr
	dw	menghu_quan_addr
	;etc text
other_addr_tbl:
	;dw	theme_text


;**********************************************************
; basic kf default action
;**********************************************************
;---------------------------------------------------------------------
; bare attack message
;---------------------------------------------------------------------
bare_msg_tbl:
	db	5,0
	db	3
	dw	bare1_msg
	db	0
	dw	bare2_msg
	db	3
	dw	bare3_msg
	db	3
	dw	bare4_msg
	db	3
	dw	bare5_msg

	if	scode
bare1_msg	db	'$N挥拳攻击$n的$l',0
bare2_msg	db	'$N往$n的$l一抓',0
bare3_msg	db	'$N往$n的$l狠狠地踢了一脚',0
bare4_msg	db	'$N提起拳头往$n的$l捶去',0
bare5_msg	db	'$N对准$n的$l用力挥出一拳',0
	else
bare1_msg	db	'$N揣ю阑$n$l',0
bare2_msg	db	'$N┕$n$lъ',0
bare3_msg	db	'$N┕$n$l金竲',0
bare4_msg	db	'$N矗癬繷┕$n$l川',0
bare5_msg	db	'$N癸$n$lノ揣',0
	endif

;---------------------------------------------------------------------
; weapon attack message
;---------------------------------------------------------------------
sword_msg_tbl:
	db	3,0
	db	1
	dw	slash_msg
	db	0
	dw	slice_msg
	db	2
	dw	thrust_msg
blade_msg_tbl:
	db	3,0
	db	1
	dw	slash_msg
	db	0
	dw	slice_msg
	db	0
	dw	hack_msg
club_msg_tbl:
	db	3,0
	db	0
	dw	bash_msg
	db	0
	dw	crush_msg
	db	0
	dw	slam_msg
staff_msg_tbl:
	db	3,0
	db	0
	dw	bash_msg
	db	0
	dw	crush_msg
	db	0
	dw	slam_msg
whip_msg_tbl:
	db	1,0
	db	0
	dw	whip_msg

	if	scode
slash_msg	db	'$N挥动$w,斩向$n的$l',0		;1
slice_msg	db	'$N用$w往$n的$l砍去',0		;0
chop_msg	db	'$N的$w朝著$n的$l劈将过去',0	;0
hack_msg	db	'$N挥舞$w,对准$n的$l一阵乱砍',0	;0
thrust_msg	db	'$N用$w往$n的$l刺去',0		;2
pierce_msg	db	'$N的$w往$n的$l狠狠地一捅',0	;2
whip_msg	db	'$N将$w一扬,往$n的$l抽去',0	;0
impale_msg	db	'$N用$w往$n的$l直戳过去',0	;2
bash_msg	db	'$N挥舞$w,往$n的$l用力一击',0	;0
crush_msg	db	'$N高高举起$w,往$n的$l当头砸下',0	;0
slam_msg	db	'$N手握$w,眼露凶光,猛地对准$n的$l挥了过去',0;0
throw_msg	db	'$N将$w对准$n的$l射了过去',0	;2
	else
slash_msg	db	'$N揣笆$w,辟$n$l',0		;1
slice_msg	db	'$Nノ$w┕$n$l',0		;0
chop_msg	db	'$N$w绰帝$n$l糀盢筁',0	;0
hack_msg	db	'$N揣籖$w,癸$n$l皚睹',0	;0
thrust_msg	db	'$Nノ$w┕$n$l',0		;2
pierce_msg	db	'$N$w┕$n$l讯',0	;2
whip_msg	db	'$N盢$w喘,┕$n$l┾',0	;0
impale_msg	db	'$Nノ$w┕$n$l耊筁',0	;2
bash_msg	db	'$N揣籖$w,┕$n$lノ阑',0	;0
crush_msg	db	'$N蔼蔼羭癬$w,┕$n$l讽繷瘂',0	;0
slam_msg	db	'$Nも搐$w,泊臩た,瞨癸$n$l揣筁',0;0
throw_msg	db	'$N盢$w癸$n$l甮筁',0	;2
	endif

;--------------------------------------------------------------------
; dodge message
;--------------------------------------------------------------------
dodge_msg_tbl:
	db	5,0
	dw	dodge1_msg
	dw	dodge2_msg
	dw	dodge3_msg
	dw	dodge4_msg
	dw	dodge5_msg

	if	scode
dodge1_msg	db	'但是和$n$l偏了几寸',0
dodge2_msg	db	'但是被$n机灵地躲开了',0
dodge3_msg	db	'但是$n身子一侧，闪了开去',0
dodge4_msg	db	'但是被$n及时避开',0
dodge5_msg	db	'但是$n已有准备，不慌不忙的躲开',0
	else
dodge1_msg	db	'琌㎝$n$l熬',0
dodge2_msg	db	'琌砆$n诀艶跟秨',0
dodge3_msg	db	'琌$nō凹皗秨',0
dodge4_msg	db	'琌砆$nの磷秨',0
dodge5_msg	db	'琌$nΤ称ぃ稺ぃΓ跟秨',0
	endif

none_npc:
	db	'none',0,0,0,0,0

	if	scode
	include data/npc_data.gb
	include data/kf_data.gb
	else
	include data/npc_data.big5
	include data/kf_data.big5
	endif
	include	data/npc_exp
	include data/perform.txt
	include	data/goods_data
;------------------------------------------------------------------
	end
