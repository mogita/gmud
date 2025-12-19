	public	game
game:
	BREAK_FUN	_Bclear_screen
	move	msg,ScreenBuffer,#msg_len
	UPDATELCD
	READKEY
	cmp	#'y'
	beq	delete_file
	rts

delete_file:
	move	file_name,FileName,#name_len
	BREAK_FUN	__do_unlink
	rts

file_name	db	'/gmud.sav',0
name_len	equ	$-file_name

msg		db	'    セ祘Α盢埃璣动'
		db	'韭弧㈡咀琌磅'
		db	'︽(Y/N)?'
msg_len		equ	$-msg
