;;;;;;;;;;;;;;;;;;更 盡ノ======48 BYTE====================
	db	'Application     '	;ヘ魁 16byte
	if	scode
	db	'白金英雄坛.bin  '
	;db	'白金测试版.bin  '
	else
	db	'フ璣动韭.bin  '	;ゅン 16byte
	endif
	db	0f8h,0dfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	;8byte
	db	0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	;8byte

	end

