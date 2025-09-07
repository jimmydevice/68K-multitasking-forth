( Copyright 1989 by Industrial Control Resources, Goldendale Wa. 98620 )
( By J.D. 1989 )
EVEN
HEX
VARIABLE GETTVECT		( GETTAUX EXECUTION VECTOR )
VARIABLE INIT-DELAY	( CARROLL INITIALIZATION DELAY )
VARIABLE LASTTBTN		( LAST TRACKED BUTTON )
VARIABLE TRACKVECT		( TRACKING VECTOR )
VARIABLE BTNMAN-BUSY	( BUTTON MANAGER IS LOCKED )
VARIABLE XPAD			( x position for pad )
VARIABLE YPAD			( y position for pad )
VARIABLE XPADSCALE		( x scale factor pad )
VARIABLE YPADSCALE		( y scale factor for pad )
VARIABLE XPADTRANS 	( x translation for pad )
VARIABLE YPADTRANS		( y translation for pad )
VARIABLE XPADMAX 		( x MAX for pad )
VARIABLE YPADMAX		( y MAX for pad )
VARIABLE PADINITVECT	( init vector for pad init, for user initialization ) 
VARIABLE RELEASEDELAY 	( RELEASE DELAY FROM ACTION )
VARIABLE CHECKBTNVECT	( CHECK BUTTON VECTOR )
VARIABLE BTNPRESSVECT	( INDEX 0 = BUTTON VECTOR TABLE BASE )
VARIABLE BTNRELEASEVECT ( INDEX 1 = RELEASE VECTOR )
VARIABLE BTNTRACKVECT	( INDEX 2 = TRACK VECTOR )
VARIABLE BTNPRSRELVECT	( INDEX 3 = USER VECTOR 3 )
VARIABLE BTNUSERVECT	( INDEX 4 = USER VECTOR 3 )
HERE EQU BTNUSERVECT1
7 WSIZE * ALLOT		( INDEX 5 = USER VECTORS 5 - 9 )

5 WSIZE * EQU prstrkact		( PRESS / TRACK / RELEASE ACTION )

1	 EQU		GETPADVALID		( COORDS ARE VALID )
0	 EQU 		GETPADERR		( GET PAD ERROR FLAG )
-1  EQU 		GETPADTIMEOUT	( GET PAD TIMEOUT FLAG )

TOUCHPANEL? DALE = PANEL=640X400 AND  .IF   	  	(  DALE Large Touchscreen )
		( CAROL SCALE FACTORS )
0 		EQU xpadtrans 	( x translation for pad )
0 		EQU ypadtrans	( y translation for pad )
3E		EQU xpadmax 	( x MAX for pad )
26	 	EQU ypadmax		( y MAX for pad )
.THEN

TOUCHPANEL? DALE = PANEL=640X400 NOT AND .IF  	   	(  DALE Small Touchscreen )
		( DALE SCALE FACTORS )
0 		EQU xpadtrans 	( x translation for pad )
0 		EQU ypadtrans	( y translation for pad )
3E		EQU xpadmax 	( x MAX for pad )
1E	 	EQU ypadmax		( y MAX for pad )
.THEN

TOUCHPANEL? CAROL = PANEL=640X400 AND  .IF    	  	( CAROL Large Touchscreen )
		( CAROL SCALE FACTORS )
0 		EQU xpadtrans 	( x translation for pad )
0 		EQU ypadtrans	( y translation for pad )
3F		EQU xpadmax 	( x MAX for pad )
26	 	EQU ypadmax		( y MAX for pad )
.THEN


TOUCHPANEL? CAROL = PANEL=640X400 NOT AND .IF      ( CAROL Small Touchscreen )
		( CAROL SCALE FACTORS )
0 		EQU xpadtrans 	( x translation for pad )
0 		EQU ypadtrans	( y translation for pad )
3F		EQU xpadmax 	( x MAX for pad )
1F	 	EQU ypadmax		( y MAX for pad )
.THEN

TOUCHPANEL? ELOGRAPHICS = PANEL=640X400 AND .IF	  	(  ELO Touchscreen )
1		EQU xpadtrans 	( x translation for pad )
8	 	EQU ypadtrans	( y translation for pad )
0FF 	EQU xpadmax 	( x MAX for pad )
0F4  	EQU ypadmax		( y MAX for pad )
.THEN
				 
TOUCHPANEL? ELOGRAPHICS = PANEL=640X400 NOT AND .IF   	(  ELO Touchscreen )

9		EQU xpadtrans 	( x translation for pad )
24	 	EQU ypadtrans	( y translation for pad )
0F0	EQU xpadmax 	( x MAX for pad )
DC	 	EQU ypadmax		( y MAX for pad )
.THEN

TOUCHPANEL? DALE/CARROLL = .IF      ( DALE/CARROLL SWITCHABLE Touchscreen )
		( CAROL SCALE FACTORS )
0 		EQU Cxpadtrans 	( x translation for pad )
0 		EQU Cypadtrans	( y translation for pad )
3F		EQU Cxpadmax 	( x MAX for pad )
1F	 	EQU Cypadmax	( y MAX for pad )
XPIXSIZE 1000 * Cxpadmax Cxpadtrans - /  
EQU Cxpadscale	( x scaling factor, side of right edge, real )
YPIXSIZE 1000 * Cypadmax Cypadtrans - /  
EQU Cypadscale	( y scaling factor, bottom, real  )

		( DALE SCALE FACTORS )
0 		EQU Dxpadtrans 	( x translation for pad )
0 		EQU Dypadtrans	( y translation for pad )
3E		EQU Dxpadmax 	( x MAX for pad )
1E	 	EQU Dypadmax   	( y MAX for pad )
XPIXSIZE 1000 * Dxpadmax Dxpadtrans - /  
EQU Dxpadscale	( x scaling factor, side of right edge, real )
YPIXSIZE 1000 * Dypadmax Dypadtrans - /  
EQU Dypadscale	( y scaling factor, bottom, real  )

.ELSE
( Calculate scale factors at compile time )

XPIXSIZE 1000 * xpadmax xpadtrans - /  
EQU xpadscale	( x scaling factor, side of right edge, real )
YPIXSIZE 1000 * ypadmax ypadtrans - /  
EQU ypadscale	( y scaling factor, bottom, real  )
.THEN

( DRIVER FOR DALE TABLET ---------------------------------------------- )

DALE TOUCHPANEL? = .IF	 ( if dale touchpad ? )

: PADINIT	( INITIALIZE THE TOUCHPAD )
	['] XORRECTFILL RECTMODE !L	 	( Set rectangle mode )
	FILLPAT @ FILLPAT1 !L  			( Set clear and fill patterns == )
	10 RELEASEDELAY !L				( Release delay from action )
	xpadtrans XPADTRANS !L			( x translation for pad )
	ypadtrans YPADTRANS !L			( y translation for pad )
	xpadscale XPADSCALE !L			( X and  )
	ypadscale YPADSCALE !L			( Y scale )
	XPAD OFF 
	YPAD OFF
	2C EMIT		 					( RESET THE TOUCHPANEL )
	1000 0 DO
 		CRET EMIT					( AUTOBAUD )
 		KEY 
 		40 = IF LEAVE THEN			( TILL SYNCED )
	LOOP
	26 EMIT						( ENABLE TOUCHPANEL )
	29 EMIT						( ENABLE REPORT TRANSFER )
	22 EMIT						( ENABLE ENTER POINT MODE, FOR BDM )
;


: GETPAD	( GET COORDS FROM TOUCHPAD )
	4 PRIORITY !
	BEGIN	( have a coordinate point report )
		KEY DUP 0< IF EXIT THEN 	( pre-amble code, TIMEOUT )
		DUP 40 > SWAP 48 < AND
	UNTIL
	KEY DUP 0< IF EXIT THEN DUP 				( X, X )
	0< OVER					( X, T/F, X )
	XPADMAX @ > OR			( X, T/F )
	IF 
		DROP GETPADERR EXIT 		( YES - FORGET IT, fLAG EMPTY STACK )
	THEN  					( NO - GOOD NUMBER )
	KEY DUP 0< IF SWAP DROP EXIT THEN DUP	( X, Y, Y )
	0< OVER 				( X, Y, T/F, Y )
	YPADMAX @ > OR			( X, Y, T/F )
	IF 
		2DROP GETPADERR EXIT		( X, Y , CLEAR STACK )
	THEN					( NO - GOOD NUMBER )	
	YPADMAX @ SWAP - 		( X, ypadmax - Y : DALE Y AXIS IS FLIPPED )
	YPADSCALE @ 1000 */		( X, YPADSCALE * YCOORD )
	YPADTRANS @ +			( X, YVALUE )
	SWAP					( YVALUE, X )
	XPADSCALE @ 1000 */		( YVALUE, XPADSCALE * X )
	XPADTRANS @ +			( YVALUE, XVALUE )
	XPAD !L	 
	YPAD !L	 
	GETPADVALID				( RETURN FLAG )
;

.THEN

( DRIVER FOR CAROL TOUCH TABLET --------------------------------------- )

TOUCHPANEL? CAROL = .IF		 (  CAROL Touchscreen )

: PADINIT	( INITIALIZE THE TOUCHPAD )
	['] XORRECTFILL RECTMODE !L			( SET RECTANGLE MODE )
	FILLPAT @ CLRPAT !L					( SET CLEAR AND FILL PATTERNS == )
	10 RELEASEDELAY !L					( RELEASE DELAY FROM ACTION )
	xpadtrans XPADTRANS !L				( x translation for pad )
	ypadtrans YPADTRANS !L				( y translation for pad )
	xpadscale XPADSCALE !L				( X and  )
	ypadscale YPADSCALE !L				( Y scale )
	XPAD OFF 
	YPAD OFF
	AUXBREAKFLAG OFF
	8000 0 DO 
		PAUSE
		AUXBREAKFLAG @ 
		IF LEAVE THEN
	LOOP

	6 0 DO 				 			( autobaud the carroll touch contraption )
		0D EMIT			 			( out goes a cret )
		30 TIMER 		 			( 100 ms pause )
	LOOP
	3C EMIT							( Ok, send initialization command )
	30 TIMER 				 		( WAIT 100 mS )
	42 EMIT							( Hardware flow control off )
	44 EMIT							( Report transfer On )
	23 EMIT							( Coodinate mode )
	27 EMIT							( Continuous mode )
	2A EMIT							( scanning on )
;

: GETPAD	( GET COORDS FROM TOUCHPAD )
	4 PRIORITY !
	KEY DUP 0< IF EXIT THEN ( GET THE PRE-AMBLE CHARACTER )
	0FE <> IF
		GETPADERR EXIT	  		 ( NOT A VAILD CHARACTER, RE-SYNC )
	THEN
	KEY DUP 0< IF EXIT THEN  ( GET X )
	KEY DUP 0< IF SWAP DROP EXIT THEN  ( GET Y )
	KEY DUP 0< IF -ROT 2DROP EXIT THEN ( GET POST-AMBLE CHARACTER )
	0FF <> IF
	   2DROP GETPADERR EXIT	  	 ( NOT A VALID CHARACTER, RE-SYNC )
	THEN
	YPADTRANS @ -
	YPADSCALE @ 1000 */  		 ( do the scale and translation )	
	SWAP
	XPADTRANS @ -
	XPADSCALE @ 1000 */	
	XPAD !L						 ( inverted no less ! )
	YPAD !L						 ( save the x and y positions )
	GETPADVALID
;


.THEN

( DRIVER FOR DALE / CARROLL TOUCH TABLET --------------------------------- )

TOUCHPANEL? DALE/CARROLL = .IF	 ( if EAFB )

: PADINIT-DALE	( INITIALIZE THE TABLET VARIABLES )
	TPINIT-DONE @ INITFLAG <> IF
		2C EMIT		 			( RESET THE TOUCHPANEL )
		100 0 DO
 			CRET EMIT			( AUTOBAUD )
 			KEY 
 			40 = IF LEAVE THEN	( TILL SYNCED )
		LOOP
		26 EMIT					( ENABLE TOUCHPANEL )
		29 EMIT					( ENABLE REPORT TRANSFER )
		22 EMIT					( ENABLE ENTER POINT MODE, FOR BDM )
	   INITFLAG	TPINIT-DONE !
	THEN
	Dxpadtrans XPADTRANS !L			( x translation for pad )
	Dypadtrans YPADTRANS !L			( y translation for pad )
	Dxpadscale XPADSCALE !L			( X and  )
	Dypadscale YPADSCALE !L			( Y scale )
	Dxpadmax   XPADMAX !L  			( MAX X AND Y )
	Dypadmax   YPADMAX !L
;


: GETPAD-DALE	( GET COORDS FROM TOUCHPAD )
	BEGIN	( have a coordinate point report )
		KEY DUP 0< IF EXIT THEN	( pre-amble code )
		DUP 40 > SWAP 48 < AND
	UNTIL
	KEY DUP 0< IF EXIT THEN DUP 				( X, X )
	0< OVER					( X, T/F, X )
	XPADMAX @ > OR			( X, T/F )
	IF 
		DROP GETPADERR EXIT 		( YES - FORGET IT, fLAG EMPTY STACK )
	THEN  					( NO - GOOD NUMBER )
	KEY DUP 0< IF SWAP DROP EXIT THEN DUP	( X, Y, Y )
	0< OVER 				( X, Y, T/F, Y )
	YPADMAX  @ > OR			( X, Y, T/F )
	IF 
		2DROP GETPADERR EXIT		( X, Y , CLEAR STACK )
	THEN					( NO - GOOD NUMBER )	
	YPADMAX @ SWAP - 			( X, ypadmax - Y : DALE Y AXIS IS FLIPPED )
	YPADSCALE @ 1000 */		( X, YPADSCALE * YCOORD )
	YPADTRANS @ +			( X, YVALUE )
	YPAD !L
	XPADSCALE @ 1000 */		( XPADSCALE * X )
	XPADTRANS @ +			( XVALUE )
	XPAD !L
	GETPADVALID
;

: PADINIT-CARROLL	( INITIALIZE THE TOUCHPAD VARIABLES )
	TPINIT-DONE @ INITFLAG <> AUXBREAKFLAG @ OR IF
		BEGIN AUXBREAKFLAG @ UNTIL		( Wait for break )
		6 0 DO 				 			( autobaud the carroll touch contraption )
			0D EMIT			 			( out goes a cret )
			INIT-DELAY @ TIMER 	 		( 100 + ms pause )
		LOOP
		3C EMIT							( Ok, send initialization command )
		INIT-DELAY @ TIMER 		 		( 100 + ms pause )
		42 EMIT							( Hardware flow control off )
		44 EMIT							( Report transfer On )
		23 EMIT							( Coodinate mode )
		27 EMIT							( Continuous mode )
		2A EMIT							( scanning on )
		INITFLAG TPINIT-DONE !
	THEN
	Cxpadtrans XPADTRANS !L				( x translation for pad )
	Cypadtrans YPADTRANS !L				( y translation for pad )
	Cxpadscale XPADSCALE !L				( X and  )
	Cypadscale YPADSCALE !L				( Y scale )
	Cxpadmax   XPADMAX !L				( MAX X AND Y )
	Cypadmax   YPADMAX !L
;

: GETPAD-CARROLL	( GET COORDS FROM TOUCHPAD )
	BEGIN
		KEY DUP 0< IF EXIT THEN	( GET THE PRE-AMBLE CHARACTER )
		0FE = 
	UNTIL
	KEY DUP 0< IF EXIT THEN	( GET X )
	KEY DUP 0< IF SWAP DROP EXIT THEN	( GET Y )
	KEY DUP 0< IF -ROT 2DROP EXIT THEN ( GET POST-AMBLE CHARACTER )
	0FF <> IF
	   2DROP GETPADERR EXIT	  	 ( NOT A VALID CHARACTER, RE-SYNC )
	THEN
	YPADTRANS @ -
	YPADSCALE @ 1000 */  		 ( do the scale and translation )	
	YPAD !L						 ( save the x and y positions )
	XPADTRANS @ -
	XPADSCALE @ 1000 */	
	XPAD !L						 ( inverted no less ! )
	GETPADVALID
;

: PADINIT		( INIT THE SELECTED TOUCHPAD )
	10 RELEASEDELAY !L				( Release delay from action )
	AUXHEAD OFF					    ( RESET QUEUE POINTERS )
	AUXTAIL OFF
	['] XORRECTFILL RECTMODE !L	 	( Set rectangle mode )
	FILLPAT @ CLRPAT !L					( SET CLEAR AND FILL PATTERNS == )
	FILLPAT @ FILLPAT1 !L  			( Set clear and fill patterns == )
	XPAD OFF 
	YPAD OFF
	SWITCH @ 10 AND IF
		PADINIT-DALE
	ELSE
		PADINIT-CARROLL
	THEN
   INIT-KB                  	( EXECUTE KEYBOARD )
;

: GETPAD		( GET THE SELECTED TABLET )
	4 PRIORITY !
	SWITCH @ 10 AND IF
		GETPAD-DALE
	ELSE
		GETPAD-CARROLL
	THEN
;
.THEN


( DRIVER FOR ELOGRAPHICS TABLET ------------------------------------------ )

TOUCHPANEL? ELOGRAPHICS = .IF			   	(  ELO Touchscreen )

( Calculate scale factors )

: PADSCALE
  XPIXSIZE 1000 * XPADMAX @ XPADTRANS @ - / XPADSCALE !L ( X pad scale factor )
  YPIXSIZE 1000 * YPADMAX @ YPADTRANS @ - / YPADSCALE !L ( Y pad scale factor )
;


: PADINIT	( INITIALIZE THE TOUCHPAD )
	['] XORRECTFILL RECTMODE !L		( SET RECTANGLE MODE )
	FILLPAT @ CLRPAT !L				( SET CLEAR AND FILL PATTERNS == )
	8   XPADTRANS !L   				( x translation for pad )
	20  YPADTRANS !L				( y translation for pad )
	0F0  XPADMAX !L					( x MAX for pad )
	0D8  YPADMAX !L					( y MAX for pad )
	PADSCALE						( Calculate scale factor for touch tablet )
	10 RELEASEDELAY !L   			( release delay from action )
   XPAD OFF YPAD OFF				( set x and y positions = not valid )
	TPINIT-DONE @ INITFLAG <> IF INITFLAG TPINIT-DONE THEN
   INIT-KB                  	    ( EXECUTE KEYBOARD )
;


: GETPAD	( GET POSITION AND EXECUTE )
	4 PRIORITY !
   KEY DUP 0< IF EXIT THEN 
	HTOB IF DROP GETPADERR EXIT THEN 16*	( get x position )	

	KEY DUP 0< IF SWAP DROP EXIT THEN 
	HTOB IF 2DROP GETPADERR EXIT THEN  +

	KEY DUP 0< IF SWAP DROP EXIT THEN 
	2C <> IF DROP GETPADERR EXIT THEN	( get comma )

	KEY DUP 0< IF SWAP DROP EXIT THEN 
	HTOB IF 2DROP GETPADERR EXIT THEN 16*	( get y HI position )	

	KEY DUP 0< IF -ROT 2DROP EXIT THEN 		( X,YHI,YLO )
	HTOB IF 2DROP DROP GETPADERR EXIT THEN  +

	KEY DUP 0< IF -ROT 2DROP EXIT THEN 
	CRET = IF		( this better be a CR or message is bad )
		YPADTRANS @ - YPADSCALE @ 1000 */  ( do the scale and translation )	
		YPAD !L		( save the y position )
		XPADTRANS @ - XPADSCALE @ 1000 */	
		XPAD !L		( inverted no less ! )
		BEGIN		( Sync loop, find a linefeed )
	    	KEY DUP 0< IF EXIT THEN
	    	LF = 
		UNTIL			( Have syncd to linefeed character )
		GETPADVALID
	ELSE
		2DROP GETPADERR
	THEN
;

.THEN


( ------------------------- end touchpad drivers ----------------------- )


( BTNMAN - BuTtoN MANager, Processes touchpad button requests )
( This program runs in the background )

: BTNMAN	( Button manager - handles all button requests)
	R0 @ RP!					( FIX RETURN STACK ERRORS, FOR COLD START )
	S0 @ SP!					( AND DATA STACK )  
	>AUX AUX<  					( Input and output from aux port )
 	PADINITVECT PERFORM			( AND THE GRAPHICS INIT VECTOR FOR PAD )
	PERMISSION ON				( ENABLE ESC PROCESSOR )
	BTNMAN-BUSY OFF				( UNLOCK BUTTONMAN )
   >WDO                        ( OUTPUT TO WINDOW PROCESSOR )
	BEGIN						( re-sync loop )
		GETPAD GETPADVALID =
		IF 
			CHECKBTNVECT PERFORM ( CHECK IF BUTTON IS HIT )
		THEN
		2 PRIORITY  !L			( SET PRIORITY HIGH FOR BUTTON MANAGER )
	AGAIN	( re-sync loop )
;

: DOTAUX   ( get timeout or character from aux port )
	LASTTBTN @  		        ( YES, GET BUTTON )
  	DUP GETBTNRECT XORRECTFILL2	( ERASE THE RECTANGLE )
	TRACKVECT PERFORM		    ( DO ACTION )
	LASTTBTN OFF  			    ( RESET LAST TRACK BUTTON )
;

( HANDLER FOR RECTANGLE TRACKING WITH RELEASE OPTION )
: GETTAUX		                ( GET TIMER BASED AUX )
	RELEASEDELAY @ TIMER-COUNT ! ( START COUNTDOWN TIMER )
	GETAUX						( GET KEY )
	DUP 0< LASTTBTN @ 0<> AND
	IF 	                        ( VALID BUTTON, COMMS TIMEOUT? )
		TIMER-COUNT !  		    ( TURN OFF COMMS TIMEOUT )
  		GETTVECT PERFORM	    ( EXECUTE THE ACTION ROUTINE )
		AUX<		   		    ( REDIRECT INPUT TO STDIN )
		BTNMAN-BUSY OFF
		GETAUX  			    ( GET INPUT FROM NORMAL INPUT )
	THEN
;

( GRAPHICS INPUT HANDLER )

( ACCESS WORDS FOR BUTTON LIST STRUCTURE )

0 	EQU	btnymin
2	EQU	btnxmin
4	EQU	btnymax
6	EQU	btnxmax
8	EQU	btninit 
9	EQU	btnpress 
0A EQU btnmode
0B EQU btnext

EXTENSIONS .IF
: BTNYMIN  ;		 	( BTN Y LOW )
.THEN
: BTNXMIN 2+ ;  		( BTN X LOW )
: BTNYMAX 4+ ; 		( BTN Y HIGH )
: BTNXMAX 6+ ;			( BTN X HIGH )
: BTNINIT 8+ ;		 	( CHARACTER - POINTS TO INIT/LABEL MACRO )
: BTNPRESS 9+ ;		( CHARCTER - POINTS TO ENTRY ACTION MACRO )
: BTNMODE	10+ ;		( CHARCTER - Button mode )
: BTNEXT	0B + ;		( BUTTON EXTENSION )

CODE READBUTTON
	ACTIVETASK , A0 L. MOVEA,	( GET ACTIVETASK ADDRESS TO GET LOCALS )
	macroptr d(A0) A1 L. MOVE,	( GET MACRO POINTER )
	D1 L. CLR,					( CLEAR OUT UPPER BITS )
	(A1) D1 B. MOVE,			( GET BYTE )
	1 # A1 L. SUBA,				( DECR MACROPOINTER )
	A1 macroptr d(A0) L. MOVE,	( SAVE MACRO POINTER )
	eomchar d(A0) D1 B. CMP,	( CHECK IF EOM )
	noteomchar BNE,				( NOT EOM )
	-1 # D1 L. MOVE,			( RETURN POP FLAG )
L:	noteomchar
	D1 -(SP) L. MOVE,			( PUT CHARCTER, OR FLAG ON STACK )
	NEXT,
END-CODE


: EXECBUTTON ( BUTTON MACRO <- TOS, EXECUTE BUTTON LABEL MACRO )
	?DUP IF
		>R 					( BUTTON MACRO POINTER )
		PUSH-IO 			( SAVE I/O FOR EXIT )
		R> ( BUTTON )
		RAMBASE @L + DUP C@ EOMCHAR C!
		1-					( set pointer to next character in stream )
		MACROPTR !L			( SET POINTER TO MACRO STREAM)
		['] READBUTTON UKEY !L ( SETUP VECTOR FOR BUTTON )
		>WDO				( REDIRECT OUTPUT TO SCREEN )
		TERM-EMU 			(  CALL UP THE EMERALD COMMAND INTERPRETER )
	THEN
;	


: DISPLAYBTNS				( DISPLAY ACTIVE BUTTONS )
	>R						( SAVE RETURN FLAG )
	PUSH-WINDOW
	FILLPAT1 @L				( SAVE THE FILL PATTERN )
	CLEAR-PAT FILLPAT1 !L	( SET PATTERN1 AS CLEAR, FOR BUTTON ACTIVATION )
	0FF 0 DO					( CHECK ALL	THE BUTTONS FOR ACTIVE )
		I ACTIVEBTNS @L BITTEST	( CHECK IF BUTTON ENABLED )
		IF
			I 0C* BUTTONLIST @L +  
			BTN-TO-MARG	( SETUP MARGIN INSIDE BUTTON )
			DOLABEL
		THEN
	LOOP
	FILLPAT1 !L			( RESTORE THE FILL PATTERN )
	POP-WINDOW
	R>	( RESTORE RETURN FLAG FOR TERM-EMU )
;

CODE BTN-TO-MARG ( BUTTON POINTER <- TOS, INITIALIZE TEXT MARGINS )
	ACTIVETASK , A0 L. MOVE,		( GET LOCAL BASE ADDRESS )
	(SP) A1 L. MOVE,				( GET BUTTON ADDRESS )
	D0 L. CLR,						( CLEAR OUT BUTTON SIZE HIGH BITS )
	(A1) D0 W. MOVE,				( GET Y MIN )
	1 # D0 L. ADDQ,
	D0 yclpl d(A0) L. MOVE,  
	D0 ymargl d(A0) L. MOVE,  
	D0 ycurs  d(A0) L. MOVE,
	4 d(A1) D0 W. MOVE,				( GET Y MAX )
	1 # D0 L. SUBQ,
	D0 yclph d(A0) L. MOVE, 
	D0 ymargh d(A0) L. MOVE, 
	6 d(A1) D0 W. MOVE,				( GET X MAX )
	1 # D0 L. SUBQ,
	D0 xclph d(A0) L. MOVE,
	D0 xmargh d(A0) L. MOVE,
	2 d(A1) D1 W. MOVE,				( GET X MIN )
	1 # D1 L. ADDQ,
	D1 xclpl d(A0) L. MOVE,
	D1 xmargl d(A0) L. MOVE,
	D1 xcurs  d(A0) L. MOVE,
	NEXT,
END-CODE


CODE GETBTNRECT ( BUTTON POINTER <- TOS, XL,YL,XH,YH  )
	(SP) A0 L. MOVE,				( GET BUTTON ADDRESS )
	D0 L. CLR,						( CLEAR OUT UPPER BITS )
	2 d(A0) D0 W. MOVE,				( GET X MIN )
	D0 (SP) L. MOVE,
	(A0) D0 W. MOVE,				( GET Y MIN )
	D0 -(SP) L. MOVE,
	6 d(A0) D0 W. MOVE,				( GET X MAX )
	D0 -(SP) L. MOVE,
	4 d(A0) D0 W. MOVE,				( GET Y MAX )
	D0 -(SP) L. MOVE,
	NEXT,
END-CODE

( BUTTON POINTER <- TOS, RETURNS BUTTON POINTER, INSIDE?-FLAG )
CODE CHECKPOS
	(SP) A0 L. MOVE,				( GET BUTTON POINTER )
	D0 L. CLR,						( SET FOR OUT OF BOUNDS FLAG )
	YPAD , D1 L. MOVE,				( GET Y POSITION )
	btnymin d(A0) D1 W. CMP,		
	ckpout BLT,						( OUT OF RANGE, EXIT )
	btnymax d(A0) D1 W. CMP,		
	ckpout BGT,						( OUT OF RANGE, EXIT )
	XPAD , D1 L. MOVE,				( GET X POSITION )
	btnxmin	d(A0) D1 W. CMP,		
	ckpout BLT,						( OUT OF RANGE, EXIT )
	btnxmax	d(A0) D1 W. CMP,		
	ckpout BGT,						( OUT OF RANGE, EXIT )
	-1 # D0 L. MOVE,				( INSIDE BUTTON, SETUP FLAG )
L:	ckpout
	D0 -(SP) L. MOVE,				( PUSH FLAG ON STACK )
	NEXT,
END-CODE

VARIABLE LAST-BTN-VALID

: PRESSACT
	DOPRESS		( ENTRY SECTION )
	WAIT-FOR-RELEASE
	BTNMAN-BUSY OFF
;

: PRESSRELEASE
	DUP	BTNEXT C@ 2* PRSACTLIST @L + UW@ 
	EXECBUTTON	( EXECUTE THE ACTION MACRO )
	RELEASEACT
	BTNMAN-BUSY OFF
;

: RECTBUTTON
  	DUP GETBTNRECT XORRECTFILL2
  	WAIT-FOR-RELEASE
  	CHECKPOS DUP		( CHECK THE POSITION )
  	LAST-BTN-VALID !L	( SAVE EXIT FLAG )
  	IF
  	DUP	DOPRESS			( RELEASE SECTION )
  	THEN
  	GETBTNRECT XORRECTFILL2
	BTNMAN-BUSY OFF
;
	
: TRACKRECTBUTTON
	LASTTBTN @ OVER <> IF
		LASTTBTN @ 0= IF
		  	DUP GETBTNRECT XORRECTFILL2		( SET NEW )
		ELSE
			LAST-BTN-VALID ON	( SAVE EXIT FLAG )
		  	LASTTBTN @ GETBTNRECT XORRECTFILL2 ( REMOVE OLD )
		  	DUP GETBTNRECT XORRECTFILL2		( UPDATE NEW )
		THEN
		DUP LASTTBTN !
	THEN
	DROP
;

: TRACKACT
		BEGIN		( TRACKING SECTION )
			RELEASEDELAY @L TIMER
			GETPAD GETPADTIMEOUT <>  
		WHILE
			DUP DOPRESS
		REPEAT
	DROP
	BTNMAN-BUSY OFF
;

: RELEASEACT
	WAIT-FOR-RELEASE
	CHECKPOS DUP		( CHECK THE POSITION )
	LAST-BTN-VALID !L	( SAVE EXIT FLAG )
	IF
		DOPRESS			( RELEASE SECTION )
	ELSE
		DROP
	THEN
	BTNMAN-BUSY OFF
;

: CHECKBTN	  					( X,Y - CHECK BUTTON LIST )
	LAST-BTN-VALID OFF			( CLEAR FLAG, LAST BUTTON VALID ON EXIT )
	BUTTONLIST @L 				( BUTTON LIST INDEX )
   0FF 0 DO						( CHECK IF ANY BUTTONS ENABLED )
		I ACTIVEBTNS @L BITTEST	( CHECK IF BUTTON ENABLED )
		IF	
			CHECKPOS			( CHECK THE POSITION )
			IF ( INSIDE BUTTON )
				DUP DUP BTNMODE C@ 
				DUP prstrkact = IF 
					['] GETTAUX UKEY ! ['] DOPRESS TRACKVECT !
					['] DOTAUX GETTVECT !	( SET THE EXECUTION VECTOR )
				ELSE 
					AUX< 
				THEN
				BTNMAN-BUSY @ 0= IF BTNMAN-BUSY LOCK THEN
				BTNPRESSVECT + PERFORM 
				LEAVE
			THEN
		THEN
		12+	( INCREMENT THE BUTTON INDEX )
  LOOP
  DROP			( DISGARD BUTTON INDEX )
;

( PUSHACTIVE - Simple, Executes when button is pressed, waits for release )

: WAIT-FOR-RELEASE			( FLUSH BUFFER, CHECK FOR BUTTON RELEASE )
	BEGIN
		RELEASEDELAY @L TIMER-COUNT ! 	( SET COMMS TIMEOUT )
		GETPAD 
	0< UNTIL
	TIMER-COUNT ON			( TURN OFF TIMEOUT )
;

: DOPRESS		( BUTTON-POINTER <- TOS, ONE SHOT MODE, USE WITH 1 REPORT )
	BTNPRESS C@ 2* PRSACTLIST @L + UW@ 
	EXECBUTTON	( EXECUTE THE ACTION MACRO )
;

: DOLABEL		( BUTTON-POINTER <- TOS, ONE SHOT MODE, USE WITH 1 REPORT )
	BTNINIT C@ 2* LABELLIST @L + UW@ 
	EXECBUTTON	( EXECUTE THE RELEASE MACRO )
;

HEX


