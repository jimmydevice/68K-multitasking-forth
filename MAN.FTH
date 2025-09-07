ROUTINE NAME		CHAR	HEX	DESCRIPTION
----------------   ------  --- ----------------------------------------------
SETPRINTMODE     	Space, 	20 	SET PRINT MODE, TABS, CONTROL VALUES 
BITMAPIN  	   		!, 		21 	BIT MAPPED INPUT 
DRAWELIPSE      	", 		22 	DRAW ELIPSE 
MACRO 	  	   		#, 		23 	LOAD / EXECUTE MACRO 
CHARGRAFENA     	$, 		24 	CHARACTER GRAPHICS ENABLE 
CHARGRAFDIS     	%, 		25 	CHARACTER GRAPHICS DISABLE 
ERAELIPSE       	&, 		26 	ERASE ELIPSE 
XORELIPSE       	', 		27 	XOR ELIPSE 
INITWSPACE 	   	(, 		28 	INIT THE WORKSPACE 
CHAINMACRO	   		), 		29 	CHAIN TO ANOTHER MACRO, OR EXIT COND 
QUIT			   	*, 		2A 	FORTH EXIT  
CLEARSCR  	   		+, 		2B 	CLEAR PANEL 
START-KB		   	,, 		2C 	ENABLE KEYBOARD, SWITCH TO KEYBOARD 
MAKELABEL	   		-, 		2D 	CREATE LEGEND MACRO TYPE FOR BUTTON  
MAKEPRSACT	   		., 		2E 	CREATE ACTION FOR BUTTON  
COLD	  		   	/, 		2F 	COLD RESET 
DISBUTTONS	   		0, 		30 	DISABLE BUTTON[S] 
ENABUTTONS	   		1, 		31 	ENABLE BUTTON[S] 
DISPLAYBTNS	   	2, 		32 	DISPLAY CURRENTLY SELECTED BUTTONS 
WAITABIT        	3, 		33 	WAIT FOR A FEW SECONDS, 0 - 999 
SCROLLDN  	   		4, 		34 	SCROLL PAGE / WINDOW DOWN 
>BUF		 	   	5, 		35 	WRITE TO BUFFERED KEYBOARD WINDOW, EXIT = ^C 
NULL		       	6, 		36  Deleted, Available for custom opcodes
CLEARBUF	       	7, 		37 	CLEAR KEYBOARD BUFFERED WINDOW, CLEAR BUFFER 
SETXYPOINT 	   	8, 		38 	SET LASTX/Y POINT FOR DRAWTO 
PDRAWXYTO       	9, 		39 	DRAW PATTERNED X/Y TO 
DRAWXYTO		   	:, 		3A 	DRAWTO X/Y 
BITADRCURS	   		;, 		3B 	BIT ADDRESSABLE TEXT 
XDRAWXYTO       	<, 		3C 	XORDRAWTO X/Y 
CHARADRCURSB	   	=, 		3D 	CURSOR ADDRESSING ABS, CHAR SPACE, BINARY 
EDRAWXYTO	   		>, 		3E 	ERADRAWTO X/Y 
SETLINEPAT      	?, 		3F 	LINE PATTERN SELECT 0-9 
CHARADRCURS	   	@, 		40 	CURSOR ADDRESSING ABS, CHAR BOUNDRY, DECIMAL 
SETACTPAGE	   		A, 		41 	SET ACTIVE PAGE 
SETAREAPAT	   		B, 		42 	SET AREA PATTERN 
SETCHARSPACE    	C, 		43 	SET CHARACTER SPACING 
SETDISPPAGE	   	D, 		44 	SET DISPLAY PAGE 
SETMASKPAGE     	E, 		45 	SET MASK PAGE FOR MASK OPERATIONS 
SETPADMODE 	   	F, 		46 	SET TABLET OPERATING ATTRIBUTES 
SETCHARATTR     	G, 		47 	SELECT CHARACTER ATTRIBUTES 
SETMARGINS	   		H, 		48 	SET DISPLAY MARGINS 
INSLINE		   	I, 		49 	INSERT LINE AT CURSOR POSITION 
DELLINE		   	J, 		4A 	DELETE LINE AT CURSOR POSITION 
SCROLL		   		K, 		4B 	SCROLL DOWN 
PXORRECTF  	   	L, 		4C 	PATTERN XOR RECTANGLE FILL 
SETDRAWPAGE 	   	M, 		4D 	SET MODIFY PAGE 
XORPIXEL    	   	N, 		4E 	XOR PIXEL 
XORLINE   	   		O, 		4F 	XOR LINE 
XORRECTANGLE    	P, 		50 	XOR RECTANGLE 
XORARC      	   	Q, 		51 	XOR ARC 
XORCLINES  	   	R, 		52 	XOR CONTINUOUS LINES 
XORCPIXELS 	   	S, 		53 	XOR CONTINUOUS PIXELS 
CLEARTOEOL      	T, 		54 	CLEAR TO END OF LINE 
DELLINEDN 	   		U, 		55 	DELETE LINE, SCROLL DOWN 
CLEARTOBOL      	V, 		56 	CLEAR TO BEGINNING OF LINE 
CLEARTOBEG      	W, 		57 	CLEAR TO BEGINNING OF SCREEN 
NULL			   	X, 		58 	Deleted, Available for custom opcodes
CLEARTOEND  	   	Y, 		59 	CLEAR TO END OF PANEL 
SETWINDOW	   		Z, 		5A 	DEFINE WINDOW 
SWAPPAGE		   	[, 		5B 	SEND OUTPUT TO STANDARD DISPLAY, SWAP PAGES 
MAKEBUTTON	   		\, 		5C 	CREATE BTN: CODE,Xl,Yl,Xh,Yh,LABEL,ACT,MODE 
SETALTPAGE	   		], 		5D 	SET ALTERNATE DRAWING PAGE 
BEEP1		   		^, 		5E 	SQUARE WAVE, PROGRAMMABLE FREQ, DURATION 
SETTONE		   	-, 		5F 	SET TONE FOR BELL 
SETCHARDRVR     	`, 		60 	SET OPTIONAL DRIVER FOR CHARACTER SET 
PIXELON     	   	a, 		61 	PIXEL ON 
DRAWLINE    	   	b, 		62 	DRAW LINE 
DRAWRECT   	   	c, 		63 	DRAW RECTANGLE 
DRAWARC     	   	d, 		64 	DRAW ARC 
DRAWCLINE   	   	e, 		65 	DRAW CONTINUOUS LINES 
DRAWPLINE	   		f, 		66 	DRAW PATTERNED LINE 
PIXELCON    	   	g, 		67 	CONTINUOUS PIXEL ON 
PIXELOFF   	   	h, 		68 	PIXEL OFF 
ERASELINE   	   	i, 		69 	ERASE LINE 
ERASERECT   	   	j, 		6A 	ERASE RECTANGLE OUTLINE 
ERASEARC    	   	k, 		6B 	ERASE ARC 
ERASECLINE  	   	l, 		6C 	ERASE CONTINUOUS LINES 
ECHOSTRING 	   	m, 		6D 	ECHO STRING TO HOST
ERASECPIXEL 	   	n, 		6E 	ERASE CONTINUOUS PIXELS 
DOWINDOW	   	   	o, 		6F 	SELECT SAVED WINDOW MARGINS 
CURSOR-OFF  	   	p, 		70 	TURN CURSOR OFF 
CURSOR-ON	   		q, 		71 	TURN CURSOR ON 
XORRECTF   	   	r, 		72 	XOR RECTANGLE AREA 
RECTF      	   	s, 		73 	FILL RECTANGLE 
RECTC      	   	t, 		74 	CLEAR RECTANGLE 
RECTS      	   	u, 		75 	SHADE RECTANGLE 
NULL			   	v, 		76 	Deleted, Available for custom opcodes
NULL			   	w, 		77 	Deleted, Available for custom opcodes
CURSORBLOCK 	   	x, 		78 	CURSOR BLOCK 
CURSORBAR   	   	y, 		79 	CURSOR BAR 
PORT2SETUP  	   	z, 		7A 	SETUP SECOND SERIAL PORT 
NULL		       	{, 		7B 	Deleted, Available for custom opcodes
NULL		 	   	|, 		7C 	Deleted, Available for custom opcodes
NULL		 	   	}, 		7D 	Deleted, Available for custom opcodes
NULL		 	   	~, 		7E 	Deleted, Available for custom opcodes
SCROLL2DN  	    DEL,  	7F 	SCROLL 2 PAGES DOWN 


----------------------------------------------------------------------------

Dip Switch Settings:

 1		2  		Baudrate		
---   --- 		-----------
OFF   OFF	-	38.4 Kbaud
ON	   OFF	-	19.2 Kbaud
OFF   ON	-	9600 Baud
ON	   ON	-	4800 Baud

 3	---	Diagnostics, Execute diagnostic routines, Loop back RS232 for test.
---
OFF -	Skip Diagnostics, Normal startup.
ON	 -	Execute Diagnostics, Exit into Keyboard mode on completion.

 4	---	Clear all internal buffers on error.
---
OFF -	Don't clear button and macro definitions on command error.
ON	 -	Clear button and macro definitions on command error.

 5	---	Dale / Carroll Touch pad selection.
---
OFF -	Carroll Touch tablet driver.
ON	 -	Dale Touch tablet driver.

 6	---	Break on communications line initiates Cold Restart.
---
OFF -	Break ignored
ON	 -	Break resets system ( Cold Start )

 7	---	Command Error reporting.
---
OFF -	Command error messages are sent to Host computer.
ON	 -	Command error messages are sent to buffered keyboard display.

 8	---	Forth ( Diagnostic ) / Standard operation
---
OFF -	Normal operating mode, System boots into Keyboard.
ON	 -	Forth interpreter mode, System executes FORTH system from touch
		Keyboard and buffered display.


SETCHARATTR     	G<mode>, 47h 	SELECT CHARACTER ATTRIBUTES 

Mode	Name		 X    Y		Description
----	--------	---  ---	-----------------------------
 0		5X7CSET	 	 06   10 	Normal 5x7 font
 1		IBMCSET 	 08   16 	Normal IBM style font
 2		GRAFCSET 	 06   10 	Normal graphics font
 3		GRAFCSET 	 06   10 	Normal graphics font
 4		5X7CSET	 	 06   10 	Inverse 5x7 font
 5		IBMCSET 	 08   16 	Inverse IBM style font
 6		IBMCSET 	 08   16 	Inverse IBM style font
 7		GRAFCSET 	 06   10 	Normal graphics font
 8		GRAFCSET 	 06   10 	Normal graphics font
 9		GRAFCSET	 06   10 	Inverse graphics font 
 A		5X7CSET	 	 06   10 	Normal 5x7 font, writes 2 pages with scrolling.
 B		GRAFCSET	 06   10 	Graphics fonts 2 pages with scrolling.

New Opcodes:

Name		Code	 
----------	-----------------------------------------------------
START-KB	<esc>, 
	Switches to page 2, activates keyboard, locks screen display, allows
updates on page 0 and 1 to continue ( background process ).

Example from ciris6:
1190 N$(16) = ESC$+","

>BUF		<esc>5 
	Redirects all input received to 16 Kbyte buffer located on screen 3, 
Commands will be interpreted on display, USE CTRL C TO RETURN TO NORMAL 
DISPLAY MODE. All text lines must be terminated with <CR><LF> for proper 
operation.	Lines that wrap will display properly but will not scroll back 
correctly.

Example from ciris6:
50010 PRINT #2,ESC$+"5";	' enable buffered mode
50020 FOR LINES=0 TO 40
50025 T1=TIMER: WHILE TIMER < ( T1 + .1 ) : WEND ' kill time flow control
50030 PRINT #2,"THIS IS A TEST OF THE BUFFERED TEXT LINE = ",LINES;CR$;LF$;
50040 NEXT LINES
50045 PRINT #2,CHR$(3);	' exit buffered mode 

CLEARBUF	<esc>7 
	Clears the buffered text window and the buffer. Buffer size is limited to
16 Kbytes and will drop characters if this limit is exceeded without 
clearing the buffer.

SETWINDOW	<esc>Z<window><char-attributes><Y low><X low><Y hi><X hi>

Example from ciris6:
1410 LET WNDOW$ = ESC$+"Z0A200004255510" ' set small window
1420 LET SCREN$ = ESC$+"Z10004015255512" 'set window to full screen

DOWINDOW	<esc>o<window> 	 
	Selects window defined with SETWINDOW, sets margins, character set and
attributes and positions the cursor to the last position. Automatically
saves the previous windows cursor position.

Example from ciris6:
1422 LET SWNDOW$ = ESC$+"o0" ' select small window, 2 page draw
1425 LET SSCREN$ = ESC$+"o1" ' select full screen 1 page draw

12990 REM --------------------------------------------------------
20000 REM BEGIN COM(2) INTERUPT ROUTINE
20010 IF (LOC(2) < 1) THEN RETURN
20020 ANS$ = INPUT$(LOC(2),2)
20040 PRINT #2,SWNDOW$;ANS$;SSCREN$;	' SELECT WINDOW DO IT, RETURN
20060 RETURN

MAKEBUTTON	<esc>\ 	 
Button modes now do the following:
0 - Activate on press
1 - Activate on release
2 - Track till released
3 - Activate on release if inside button
4 - Flash button on press, hold till release, verify release inside button,
	 execute action if inside valid, flash button off.
5-9 USER button actions ( programmable with FORTH )

Example from ciris6:
40040 REM PRINT BUTON, MODE "4" IS SPECIAL PRESS/FLASH/RELEASE/FLASH 
40050 PRINT #2,ESC$+"\"+RC$(BUTON+17)+SHADES$(BUTON)
		+RC$(BUTON+17)+RC$(BUTON+17)+"4" ' use special mode for button
40060 PRINT #2,ESC$+"-"RC$(BUTON+17)+"/"+NUMBS$(BUTON)+"/"
40070 PRINT #2,ESC$+"."+RC$(BUTON+17)+"/"
40080 IF BUTON = 17 THEN PRINT #2,ESC$+"m\";CHR$(8);" ";
		CHR$(8);"\"+"/":GOTO 40100
40085 IF BUTON = 19 THEN PRINT #2,N$(BUTON)+"/":GOTO 40100
40090 PRINT #2,ESC$+"m\"+N$(BUTON)+"\"+"/"
40100 PRINT #2,ESC$+"1/"+RC$(BUTON+17)+"/"
40110 NEXT BUTON

NOTE: Lines folded for printing in previous example.

SCROLL2DN  <esc>DEL 
	Scroll window down, scrolls both drawpage and display page.
	Not used this application. Moving the cursor up will perform
	the same operation in 1 page mode.

SWAPPAGE	<esc>[ 	 
	Swaps display page and drawing page. On initialization, display page
		is set to page 0 and drawing page is set to page 1

Example from ciris6:
7070 PRINT #2,SWAPPAGE$;ESC$;"#1";ESC$;"#2";


Memory considerations:

Size 	Name		Description
-----  ----------- -------------------------------------------------
2000 	MACROSIZE  	Macro area size 
0A0  	MACROLIST  	Pointers to macro area 
200  	LABELLIST  	Pointers to button label area 
200  	PRSACTLIST 	Pointers to button action area 
0C00 	BUTTONLIST 	Button list, x/yl x/yh,lbl,act,extension 
40	 	ACTIVEBTNS 	Active button list, bitmap 
140  	WINDOWBUF  	10 window buffers 32 bytes each 
100   	TIB-LEN     size of terminal input buffer 
200   	RTSIZE      depth of return stack 
200   	DSSIZE      depth of data stack 
200 	QUEBUF 		512 chars for queue buffer serial in 
100 	AUXBUF  	256 chars for Touchpad buffer serial in 

Size shown in Hex.
