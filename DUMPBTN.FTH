: DUMPBUTTON	( /, DUMP BUTTONS: CODE,Xl,Yl,Xh,Yh,LABEL,PRESS,TRK,REL )
 CR FF 0 DO
		I 0C* BUTTONLIST @ +	( compute address of button info )
		DUP BTNINIT C@ 0=
		IF
			DROP
		ELSE
			DUP BTNMODE C@ . 		
			DUP BTNPRESS C@ EMIT SPACE		
			DUP BTNINIT C@ EMIT SPACE
			DUP BTNYMAX W@ .
			DUP BTNXMAX W@ .
			DUP W@ .
			BTNXMIN W@ . CR
		THEN
	LOOP
;
