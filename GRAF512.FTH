( Graphics and character bitmap routines for the emerald display )
( Copyright, Industrial Control Resources, 1989 By JD )
( algorithm derived from )
( PRINCIPALS OF INTERACTIVE COMPUTER GRAPHICS )
( Neuman and Sproull, Mc Graw Hill and )
( FUNDMENTALS OF INTERACTIVE COMPUTER GRAPHICS )
( Foley and VanDam, A/Westly )

( BIG FAT WARNING!!! all of these routines with exception of the seedfill )
( and polygons are coded for reentrancy, Don't use global variables. )
( if you plan on modifying these routines. Local variable space is defined )
( in the module FORTH.FTH and is local for each task, If you really )
( need structures or variables, use the local area - LOCAL )
( or the heap space - MALLOC )

HEX

PANEL=640X400 .IF    	(  Panel size for graphics terminal )
MACRO Y2ADDR
	7 # D0 LSL, D0 D2 L. MOVE, 	2 # D0 LSL,  D2 D0 L. ADD,	D1 D0 L. ADD, 

END-MACRO
.ELSE
MACRO Y2ADDR
	 8 # D0 LSL,	1 # D0 LSL,	D1 D0 L. ADD,
END-MACRO
.THEN
( bitmapped character driver routine )

EAFB .IF
1 		EQU NUPAGES 		( 0-1 USER PAGES ) 
.ELSE
3 		EQU NUPAGES 		( 0-3 USER PAGES ) 
.THEN


PANEL=640X400 .IF    	(  Panel size for graphics terminal )

40 	EQU XSIZE		( screen x size in bytes )
200 	EQU XPIXSIZE	( screen x size in pixels )
100 	EQU YPIXSIZE		( screen y size )
3 	EQU NPAGES 		( 0-3 PAGES OR # PAGES - 1 ) 
4000	EQU #BYTES/PAGE		( # bytes / page, for clamping )

.ELSE

50 	EQU XSIZE		( screen x size in bytes )
280 	EQU XPIXSIZE	( screen x size in pixels )
190 	EQU YPIXSIZE		( screen y size )
1 	EQU NPAGES 		( 0-3 PAGES OR # PAGES - 1 ) 
7D00	EQU #BYTES/PAGE		( # bytes / page, for clamping )

.THEN

XPIXSIZE YPIXSIZE * 8 / EQU PAGESIZE	( # BYTES A PAGE OCCUPIES ) 

VARIABLE TABSPACE				( tab spacing )

DECIMAL						( ALLOCATE TAB MATRIX )

THERE CONSTANT TABMAP1
10 25 * ALLOT					( allocate space )
THERE CONSTANT TABMAP2
10 25 * ALLOT					( allocate space )
THERE CONSTANT TABMAP3	   		( TAB MAP FOR SCREEN 3 )
10 25 * ALLOT					( allocate space )
THERE CONSTANT TABMAP4	   		( TAB MAP FOR SCREEN 4 )
10 25 * ALLOT					( allocate space )

: SETTAB ( MAP,X,Y <- TOS )
	80* + SWAP BITSET
;

: CLRTAB ( MAP,X,Y <- TOS )
	80* + SWAP BITCLR
;
	
: INIT-TAB-MAP			( INITIALIZE THE TAB MAPS )
	TABMAP1 			( FIRST TAB MAP )
		26 0 DO			( INIT THE TABS )
			80 0 DO
			DUP	I J 
			OVER 1+ 
			TABSPACE @ MOD IF	( SET TABSTOPS TO EVERY 8'TH CHARACTER )
				CLRTAB 
			ELSE
			    SETTAB 
			THEN
			LOOP
		LOOP
	DROP
	TABMAP1 TABMAP2 250 CMOVE
	TABMAP1 TABMAP3 250 CMOVE
	TABMAP1 TABMAP4 250 CMOVE
;	

EXTENSIONS .IF	( DISABLED )
: DISPLAY-TAB-MAP			( DISPLAY THE TAB MAPS )
	HOME CLS
	TABTBL DUP 16 + SWAP DO
		I
		26 0 DO
			80 0 DO
				DUP	I J 
			    80*	+ SWAP BITTEST
				IF
					." X"
				ELSE
					SPACE
				THEN
			LOOP
		LOOP
	  DROP
	4 +LOOP	
;	
.THEN


( access flags for printctrl )

3 EQU SCROLL-ENABLE			( If true scrolling enabled  )
4 EQU CR=CRLF	   				( If true cr = crlf )
5 EQU CR-ENABLE				( If false cr = disabled )
6 EQU LF-ENABLE				( if false lf = disabled )
7 EQU CLEAR-ON-HOME			( if true = clear on home else home )


	PROC plotprep
	Y2ADDR
	03 # D0 L. LSR,				( divide by 08 = # of bit positions )
 	ACTIVETASK # A0 L. MOVEA,	( get drawpage address )
	(A0) A0 L. MOVEA,
	drawpage d(A0) A0 L. MOVEA,
	D1 B. NOT,					( Complement bit address )
	RTS,
	


PROC PLOTDOT		( X Y <-- TOS )
	checkxy W. BSR,				( check if valid )
	noplot1 BNE,				( off screen )
	plotprep BSR,				( Calculate screen address )
	(A3) JSR,  					( Execute drawing command )
L:	noplot1
	NEXT, 
END-PROC

CODE PLOT0   
	draw0 # A3 L. MOVEA,		( Get vector address )
	PLOTDOT W. BRA,				( DRAW IT )
END-CODE

CODE PLOT1   ( x,y <-- TOS  )
	draw1 # A3 L. MOVEA,		( Get vector address )
	PLOTDOT W. BRA,				( PLOT IT )
END-CODE

CODE PLOT2	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	draw2 # A3 L. MOVEA,		( Get vector address )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTXOR  ( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	drawxor # A3 L. MOVEA,		( Get vector address )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTPAT	( pattern, x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	patdraw1 # A3 L. MOVEA,		( Get vector address )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTXORPAT	( pattern, x2,y2 x1,y1 <-- TOS This sets up to call FASTDRAW )
	patdrawxor	# A3 L. MOVEA,	( Get vector address )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTMASK
	drawmask # A3 L. MOVEA,		( Get vector address )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTAND
	drawand # A3 L. MOVEA,		( GET VECTOR )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTMASKXOR
	maskxor # A3 L. MOVEA,		( GET VECTOR )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE

CODE PLOTBLIT  
	drawblit # A3 L. MOVEA,		( GET VECTOR )
	PLOTDOT W. BRA,			( DRAW IT )
END-CODE


( CHECK XY FOR MAX AND MIN ALLOWABLE VALUES )

PROC checkxy 
	(SP)+ D0 L. MOVE,	  		( get y and x for check )
	(SP)+ D1 L. MOVE,			

	D0 L. TST,					( check if less then 0 )
	checkxyfail B. BLT,			( ok for lower limit )

	D1 L. TST,					( check x for low out of bounds )
	checkxyfail B. BLT,			( ok for lower limit )

	YPIXSIZE # D0 L. CMP,		( check y for high out of bounds )
	checkxyfail B. BGE,			( ok for  high limit )

	XPIXSIZE # D1 L. CMP,		( check x for high out of bounds )
	checkxyfail B. BGE,			( ok for high limit )
	D2 L. CLR,
	RTS,

L: checkxyfail  
	-1 # D2 L. MOVE,
	RTS,
	END-PROC

CODE RPIXEL	( X Y <-- TOS, PIXEL-1/0 <-- TOS )
	checkxy BSR,				( check if valid )
	norpix BNE,					( outside of screen )
	plotprep W. BSR,			( calc position )
   D1 0 d(A1, D0) BTST,		( get the pixel from draw page page ) 
	norpix BEQ,					( Bit cleared )
	-1 # -(SP) L. MOVE,			( set bit flag )
L: bitclr
NEXT, 
L:	norpix
	-(SP) L. CLR,				( zero bit flag )
NEXT, 
END-CODE


: SETLASTXY
		LASTY !L LASTX !L 
;

: PLOT 
		PLOTMODE PERFORM 
;	


: DRAWTO	( x1,y1 <-- TOS This sets it up to call DRAW )
	LASTY @L -1 = IF
		SETLASTXY
	ELSE
		>R >R LASTX @L LASTY @L R> R@ OVER >R
		DRAW
		['] DRAWXOR DRAWMODE @L =
		IF
			LASTX @L LASTY @L PLOTXOR
		THEN
		R> R> LASTY !L LASTX !L 
	THEN
;

( CHECK XY FOR MAX AND MIN ALLOWABLE TEXT CURSOR VALUES )
CODE LIMXY 
	(SP)+ D0 L. MOVE,	  		( get y and x for check )
	(SP) D1 L. MOVE,			
	ACTIVETASK , A0 L. MOVEA,	( GET ADDRESS )
  
	ymargl d(A0) D0 L. CMP,		( check y for low out of bounds )
	noclpylc B. BGE,			( ok for lower limit )
	ymargl d(A0) D0 L. MOVE,	( set to min low limit )
L: noclpylc

	xmargl d(A0) D1 L. CMP,		( check x for low out of bounds )
	noclpxlc B. BGE,			( ok for lower limit )
	xmargl d(A0) D1 L. MOVE,	( set to min low limit )
L: noclpxlc

	ymargh d(A0) D2 L. MOVE,	( Get Y margin high )
	charyspace d(A0) D2 L. SUB,	( offset from lower y position )
	D2 D0 L. CMP,				( check y for high out of bounds )
	noclpyhc B. BLE,			( ok for  high limit )
	D2 D0 L. MOVE,  			( set to max high limit )
L: noclpyhc

	xmargh d(A0) D2 L. MOVE,	( Get Y margin high )
	charxspace d(A0) D2 L. SUB,	( offset from lower y position )
	D2 D1 L. CMP,				( check y for high out of bounds )
	noclpxhc B. BLE, 			( ok for high limit )
	D2 D1 L. MOVE, 				( set to max high limit )
L: noclpxhc

	D1 (SP) L. MOVE,	  		( save y and x for check )
	D0 -(SP) L. MOVE,			
	NEXT,
	END-CODE


HEX

( Cohen - Sutherland clipping algorithm, Version 2.0 )

CODE CLIP	( X1 Y1 X2 Y2 <- TOS )
	(SP)+ D0 MOVE,		( Y1 )
	(SP)+ D1 MOVE,		( X1 )
	(SP)+ D2 MOVE,		( Y2 )
	(SP)+ D3 MOVE,		( X2 )
 	ACTIVETASK , A0 MOVEA,	( get ACTIVETASK address )
L: cliploop		( Main loop for clipping algorithm )
	D7 CLR,			( clear outcode )
	yclph d(A0) D0 CMP,		( Y high - YMAX )
	yhiclp BLE,
	01 # D7 B. ORI,
L:	yhiclp
	yclpl d(A0) D0 CMP,		( Y low - YMIN )
	yloclp BGE,
	02 # D7 B. ORI,
L:	yloclp
	xclph d(A0) D1 CMP,		( X high - XMAX )
	xhiclp BLE,
	04 # D7 B. ORI,
L:	xhiclp
	xclpl d(A0) D1 CMP,		( X low - XMIN )
	xloclp BGE,
	08 # D7 B. ORI,
L:	xloclp
		
( compute outcode for X2/Y2)

	D7 SWAP,			( temp outcode for X2/Y2 )
	yclph d(A0) D2 CMP,		( Y high )
	yhi2clp BLE,
	01 # D7 B. ORI,
L:	yhi2clp
	yclpl d(A0) D2 CMP,		( Y low )
	ylo2clp BGE,
	02 # D7 B. ORI,
L:	ylo2clp
	xclph d(A0) D3 CMP,		( X high )
	xhi2clp BLE,
	04 # D7 B. ORI,
L:	xhi2clp
	xclpl d(A0) D3 CMP,		( X low )
	xlo2clp BGE,
	08 # D7 B. ORI,
L:	xlo2clp

( check for accept / reject / trivial )
	D5 CLR,
	D7 D5 B. MOVE, 			( get temp for check )
	D7 SWAP,				( Get other code, now x1/y1 )
	D7 D5 B. AND, 			( combine the outcodes for each endpoint )
	clipdone W. BNE,  		( NOT 0000, reject )
	D7 TST,		 			( check if trivial acceptance )
	clipdone W. BEQ,  		( accepted !L )
( check if P1 is inside the window, If not swap )
	D7 B. TST, 				( check for P1 inside window )
	p1outside BNE,			( P1 not outside )
	D1 D3 EXG,	 			( swap X1, X2 )
	D0 D2 EXG,	 			( swap Y1, Y2 )
	D7 SWAP,	 			( And outcodes now x2/y2 )
L: p1outside

( X1 = D0, Y1 = D1, X2 = D2, Y2 = D3, D4-D6 = intermediate, D7 = outcode )
( Formula is X1 = X1 + [ X2 - X1 ] * [ YMAX - Y1 ] / [ Y2 - Y1 ] )

	00 # D7 BTST,    		( check outcode1 )
	outcode2 BEQ,   		( not outcode 1 )
L:	outcode1
	D3 D4 MOVE,				( save X2 )
	D2 D5 MOVE,				( save Y2 )
	D1 D4 SUB, 	 	   		( X2 - X1 = D4  )
	yclph d(A0) D6 MOVE, 	( Temp  YMAX )
	D0 D6 SUB,  			( YMAX - Y1 = D6 )
	D4 D6 W. MULS, 			( [ X2 - X1 ] * [ YMAX - Y1 ] )
	D0 D5 SUB,				( Y2 - Y1 = D5 )
	D5 D6 W. DIVS, 			( D6 = [xxxxx] )
	0FFFF # D6 ANDI,			( Clobber the remander bits )
	D6 EXT,					( Sign extend after removal of remainder )
	D6 D1 ADD,  			( X1 = X1 + [xxxxx] )
	yclph d(A0) D0 MOVE, 	( Y1 = YMAX )
	cliploop W. BRA,		( try it again )

( X1 = D0, Y1 = D1, X2 = D2, Y2 = D3, D4-D6 = intermediate, D7 = outcode )

L:	outcode2
	1 # D7 BTST,			( check outcode2 )
	outcode3 W. BEQ,		( not outcode 2 )
	D3 D4 MOVE,				( save X2 )
	D2 D5 MOVE,				( save Y2 )
	D1 D4 SUB,	 			( X2 - X1 = D4  )
	yclpl d(A0) D6 MOVE,	( Temp  YMIN )
	D0 D6 SUB,  			( YMIN - Y1 = D6 )
	D4 D6 W. MULS, 	   		( [ X2 - X1 ] * [ YMAX - Y1 ] )
	D0 D5 SUB, 				( Y2 - Y1 = D5 )
	D5 D6 W. DIVS, 	 		( D6 = [xxxxx] )
	0FFFF # D6 ANDI,			( Clobber the remander bits )
	D6 EXT,					( Sign extend after removal of remainder )
	D6 D1 ADD, 				( X1 = X1 + [xxxxx] )
	yclpl d(A0) D0 MOVE,	( Y1 = YMIN )
	cliploop W. BRA,		( try it again )

( Xl = D0, Yl = D1, Xh = D2, Yh = D3, D4-D6 = intermediate, D7 = outcode )

L:	outcode3
	2 # D7 BTST,			( check outcode3 )
	outcode4 W. BEQ,		( not outcode 3 )
	D2 D4 MOVE,				( save Y2 )
	D3 D5 MOVE,				( save X2 )
	D0 D4 SUB,	 			( Y2 - Y1 = D5  )
	xclph d(A0) D6 MOVE,	( Temp  XMAX )
	D1 D6 SUB,	 			( XMAX - X1 = D6 )
	D4 D6 W. MULS, 			( [ Y2 - Y1 ] * [ XMAX - X1 ] )
	D1 D5 SUB,	 			( Y2 - Y1 = D4 )
	D5 D6 W. DIVS, 			( D6 = [xxxxx] )
	0FFFF # D6 ANDI,		( Clobber the remander bits )
	D6 EXT,					( Sign extend after removal of remainder )
	D6 D0 ADD,				( Y1 = Y1 + [xxxxx] )
	xclph d(A0) D1 MOVE,	( X1 = XMAX )
	cliploop W. BRA,		( try it again )


( Xl = D0, Yl = D1, Xh = D2, Yh = D3, D4 = intermediate, D7 = outcode )

L:	outcode4
	3 # D7 BTST,			( check outcode4 )
	cliploop W. BEQ,		( not outcode 4, try it again )
	D2 D4 MOVE,				( save Y2 )
	D3 D5 MOVE,				( save X2 )
	D0 D4 SUB,	 			( Y2 - Y1 = D5  )
	xclpl d(A0) D6 MOVE,	( Temp  Xmin )
	D1 D6 SUB,	 			( XMAX - X1 = D6 )
	D4 D6 W. MULS, 			( [ Y2 - Y1 ] * [ XMAX - X1 ] )
	D1 D5 SUB,	 			( Y2 - Y1 = D4 )
	D5 D6 W. DIVS, 			( D6 = [xxxxx] )
	0FFFF # D6 ANDI,			( Clobber the remander bits )
	D6 EXT,					( Sign extend after removal of remainder )
	D6 D0 ADD,				( Y1 = Y1 + [xxxxx] )
	xclpl d(A0) D1 MOVE,	( X1 = XMIN )
	cliploop W. BRA,		( try it again )
L:	clipdone 
	reject BNE,			( reject flag )
L:	accept				( valid clip, exit )
	D3 -(SP) MOVE,		( X2 )
	D2 -(SP) MOVE,		( Y2 restore the x and y positions )
	D1 -(SP) MOVE,		( X1 )
	D0 -(SP) MOVE,		( Y1 )
	-1 # -(SP) MOVE,  	(  and push a Accept flag for forth )
	NEXT,

L:	reject			  	( outside clip window, reject )
	-(SP) CLR,			( reject flag )
	NEXT,
END-CODE

( RASTER OPS FOR BYTE MOVES )

: DRAW 	( do drawing operation selected )
	CLIPFLAG @ IF CLIP NOT IF EXIT THEN THEN 
		DRAWMODE PERFORM   
;

CODE DRAW1	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	draw1 # A3 L. MOVEA,		( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAW0	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	draw0 # A3 L. MOVEA,		( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAW2	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	draw2 # A3 L. MOVEA,		( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWXOR  ( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	drawxor # A3 L. MOVEA,		( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWPAT	( pattern, x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	patdraw1 # A3 L. MOVEA,		( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWXORPAT	( pattern, x2,y2 x1,y1 <-- TOS This sets up to call FASTDRAW )
	patdrawxor	# A3 L. MOVEA,	( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWMASK
	drawmask # A3 L. MOVEA,		( Get vector address )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWAND
	drawand # A3 L. MOVEA,		( GET VECTOR )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWMASKXOR
	maskxor # A3 L. MOVEA,		( GET VECTOR )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE

CODE DRAWBLIT  
	drawblit # A3 L. MOVEA,		( GET VECTOR )
	DRAWBREZ W. BRA,			( DRAW IT )
END-CODE


( Stack = X2 Y2 X1 Y1 <-- TOS )
PROC DRAWBREZ	( x2,y2 x1,y1 <-- TOS  )

	ACTIVETASK , A0 L. MOVEA,			( Get active task local address )
	drawpage d(A0) A1 L. MOVEA,			( get the draw page )	
	altdrawpage d(A0) A2 L. MOVEA,		( Get alternate drawing page )

( A0 = BASE, A1=PAGE )

	(SP) D0 L. MOVE,		            ( D0 = Y get y position )
   D0 D4 L. MOVE,                      ( Save Y )
	8 # D0 L. ASL,		 		
	1 # D0 L. ASL,		 				( y * 40 * 8 )
	1 WSIZE * d(SP) D0 L. ADD,  		( get x position, inside pixel )

( D0 = Y1 * 200 + X1, D4 = Y1 ) 

   1 # D7 MOVE,                        ( set DXD to 1 initially )
	03 WSIZE * d(SP) D3 L. MOVE,		( D3 = X2 )
	01 WSIZE * d(SP) D3 L. SUB, 		( D3 = W = X2 - X1 Get the increment )
   nowneg BGE,                         ( W > 0, ok )
   D3 L. NEG,                          ( else D3 = -D3 )
   D7 L. NEG,                          ( And DXD = -1 )
L: nowneg

   D7 D5 L. MOVE,                      ( DXYN = DXD )

( D7 = DXD = +-1 , D3 = W = ABS[ X2-X1 ], D5 = D7 = DXD )

   200 # D6 L. MOVE,                   ( set DyD to 512 initially )
	02 WSIZE * d(SP) D2 L. MOVE,		( D2 = Y2 )
	D4 D2 L. SUB, 		                ( D2 = H = Y2 - Y1, is NDINC / 2  )
   nohneg BGE,                         ( h > 0, ok )
   D2 NEG,                             ( and h = D2 = -D2 )
   D6 NEG,                             ( else DyD = -512 )
L: nohneg

( D2 = H = ABS[ Y2 - Y1], D5 = D7 = DXD, D6 = DYD )

   D2 D3 L. CMP,                       ( W < H ? use biggest and set )
   nowhswap BGE,                       ( No, don't swap )
   D3 D2 EXG,                          ( Swap H / W )
   D6 D5 L. MOVE,                      ( DXYN = DYD else = DXD )

( IF W - H < 0 THEN SWAP D3 [W] AND D2 [H], D5 = DYD )

L: nowhswap 
   D7 D6 L. ADD,                       ( add deltas: DYD * 512 + DXD )   
   D2 D1 L. MOVE,                      ( Save NDINC )
	D1 D1 L. ADD,		 			    ( NDINC = H * 2 )
   D1 D4 L. MOVE,                      ( D = NDINC - W )
   D3 D4 L. SUB,                       
   D4 D2 L. MOVE,                      ( DINC = D - W )
   D3 D2 L. SUB,                       
   4 WSIZE * # SP ADDA,                ( POP STACK, EXCEPT FOR OPT PATTERN )

L:	drawloop					( this is the drawing loop for lines )
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	nodraw BLT,					( < 0, don't draw )
	#BYTES/PAGE	# D7 L. CMPI,	( check if out of range )
	nodraw BGE,
	D0 B. NOT,
	(A3) JSR,					( Call drawing routine )
	D0 B. NOT,
L: nodraw						( Don't draw entry )
	D4 L. TST,					( D < 0 ?? )
	stepdiag BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	D3 drawloop DBRA,
	NEXT,
L:	stepdiag					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstep
	D3 drawloop DBRA,
NEXT, END-CODE

PROC draw1
   D0 0 d(A1, D7) BSET,		( Put it in the displayed page ) 
	RTS,
END-PROC

PROC draw0
   D0 0 d(A1, D7) BCLR,		( Put it in the displayed page ) 
	RTS,
END-PROC

PROC draw2
   D0 0 d(A1, D7) BSET,		( Put it in the displayed page ) 
   D0 0 d(A2, D7) BSET,		( Put it in the alternate page ) 
	RTS,
END-PROC

PROC drawxor
   D0 0 d(A1, D7) BCHG,		( Put it in the displayed page ) 
	RTS,
END-PROC

PROC maskxor
	D0 0 d(A2, D7) BTST,			
	nomaskxor BEQ,
   D0 0 d(A1, D7) BCHG,		( Put it in the displayed page ) 
L:	nomaskxor 
	RTS,
END-PROC

PROC drawand
   D0 0 d(A1, D7) BCHG,		( Put it in the displayed page ) 
	RTS,
END-PROC

PROC drawmask					( uses alt draw page )
	D0 0 d(A2, D7) BTST,			
	nomaskdraw BNE,
   D0 0 d(A1, D7) BSET,		( Put it in the displayed page ) 
L:	nomaskdraw 
	RTS,
END-PROC

PROC patdraw1
	linepat d(A0) ROR,			( rotate pattern )
	nopatdraw BCC,				( pattern 1/0 ? )
   D0 0 d(A1, D7) BSET,		( Put it in the displayed page ) 
L: nopatdraw
	RTS,
END-PROC

PROC patdrawxor
	linepat d(A0) ROR,			( rotate pattern )
	nopatdraw BCC,				( pattern 1/0 ? )
   D0 0 d(A1, D7) BCHG,		( Put it in the displayed page ) 
	RTS,
END-PROC

PROC drawblit					( copy draw page to alt draw page address )
	D0 0 d(A2, D7) BTST,			
	noblitdraw BNE,
   D0 0 d(A1, D7) BSET,		( Put it in the displayed page ) 
	RTS,
   D0 0 d(A1, D7) BCLR,		( Put it in the displayed page ) 
L:	noblitdraw 
	RTS,
END-PROC

HEX

( FILL A RECTANGLE USING CURRENT MODE )

: RECTFILL
	CLIPFLAG @ IF CLIP NOT IF DROP EXIT THEN THEN 
	RECTMODE PERFORM
;	
PROC xyminmax
	(SP)+ D0 L. MOVE,			( Y HIGH )
	1$ BGE,						( don't clamp y )
	D0 L. CLR,					( clamp to lower )
1$:
	YPIXSIZE # D0 L. CMP,		( CHECK IF Y > XMAX )
	2$ BLT,						( OK )
	YPIXSIZE 1- # D0 L. MOVE,	( ELSE FIX Y POSITION )
2$:	

	(SP)+ D1 L. MOVE,			( X HIGH )
	3$ BGE,						( don't clamp y )
	D1 L. CLR,					( clamp to lower )
3$:
	XPIXSIZE # D1 L. CMP,		( CHECK IF Y > XMAX )
	4$ BLT,						( OK )
	XPIXSIZE 1- # D1 L. MOVE,	( ELSE FIX Y POSITION )
4$:	

	(SP)+ D2 L. MOVE,			( Y LOW )
	5$ BGE,						( don't clamp y )
	D2 L. CLR,					( clamp to lower )
5$:
	YPIXSIZE # D2 L. CMP,		( CHECK IF Y > XMAX )
	6$ BLT,						( OK )
	YPIXSIZE 1- # D2 L. MOVE,	( ELSE FIX Y POSITION )
6$:	

	(SP)  D3 L. MOVE,			( X LOW )
	7$ BGE,						( don't clamp y )
	D3 L. CLR,					( clamp to lower )
7$:
	XPIXSIZE # D3 L. CMP,		( CHECK IF Y > XMAX )
	8$ BLT,						( OK )
	XPIXSIZE 1- # D3 L. MOVE,	( ELSE FIX Y POSITION )
8$:	

	D2 D0 L. CMP,				( CHECK IF HI Y < LOW Y )
	yok BGE,					( OK )
	D0 D4 L. MOVE,
	D2 D0 L. MOVE,
	D4 D2 L. MOVE,				( FIX )
L: yok
	D3 D1 L. CMP,				( CHECK IF HI X < LOW X )
	xok BGE,					( OK )
	D1 D4 L. MOVE,
	D3 D1 L. MOVE,
	D4 D3 L. MOVE,				( FIX )
L:	xok
	D3  (SP) L. MOVE,			( SAVE X LOW )
	D2 -(SP) L. MOVE,			( Y LOW )
	D1 -(SP) L. MOVE,			( X HIGH )
	D0 -(SP) L. MOVE,			( Y HIGH )
	RTS,
	END-PROC

CODE XYMINMAX	( CORRECT X AND Y )
	xyminmax W. BSR,
 	NEXT,
END-CODE


 ( Pat, x1,y1,x2,y2 <-- TOS --> Pat, x1,y1,x2,y2, Ycount)
PROC rectprep
	xyminmax W. BSR,
   1 WSIZE * d(SP) D1 L. MOVE, 	( Xh )
   3 # D1 L. ASR,
   2 WSIZE * d(SP) D2 L. MOVE, 	( Yl )
   6 # D2 L. ASL,              	( YH * 64 )
  	ACTIVETASK L. , A5 MOVEA,		( get pointer to active task )
  	drawpage d(A5) A2 L. MOVEA,		( get starting address )
   D1 A2 L. ADDA,       
   D2 A2 L. ADDA,             		( SET UP ADDRESS )

   3 WSIZE * d(SP) D0 L. MOVE, 	( Xl )
   3 # D0 L. ASR,
   2 WSIZE * d(SP) D2 L. MOVE, 	( yl )
	D2 D7 L. MOVE,  	        	( Pattern offset  )
	07 # D7 W. ANDI, 				( setup pattern offset register )
   (SP) D5 L. MOVE,            	( Y HI )
   D2 D5 L. SUB,               	( YHI - YLOW = Y COUNT )
   6 # D2 L. ASL,              	( YL * 64 )
  	drawpage d(A5) A0 L. MOVEA,		( get starting address )
   D0 A0 L. ADDA,
   D2 A0 L. ADDA,              	( SET UP ADDRESS )
   A0 A1 L. MOVEA,             	( Left mask line )
   1 # A0 L. ADDQ,             	( XL / 8 + 1 )
   D0 D1 L. SUB,               	( XL/8 - YL/8 )
   D1 -(SP) L. MOVE,           	( save x count )
   
   4 WSIZE * d(SP) D0 L. MOVE, 	( Xl )
	7 # D0 L. ANDI,					( Mask upper bits )
	0FF # D3 L. MOVE,				( get complement of MASK )
	D0 D3 B. LSR,					( move 0's into position )
	0FF # D3 L. ANDI,				( Mask high bits )

   2 WSIZE * d(SP) D0 L. MOVE, 	( Xh )
	D0 B. NOT,						( negate count )
	7 # D0 L. ANDI,					( Mask upper bits )
	0FF # D4 L. MOVE,				( get complement of MASK )
	D0 D4 B. LSL,					( move 0's into position )
	0FF # D4 L. ANDI,				( Mask high bits )

	5 WSIZE * d(SP) A3 L. MOVEA, 	( Pattern base address )
	XSIZE # A4 L. MOVEA,			( constant for X screen size inc )
	A4 A5 L. MOVEA,	
	(SP) A5 L. SUBA,				( X INC = XSIZE - NPIX )

	RTS,
END-PROC

HEX
CODE PATRECTFILL
   M< A4-A6 >M -(RP) L. MOVEM,  ( push context on stack )
	rectprep W. BSR,
	( do left mid right )
	A1 A2 L. CMPA,					( check if a little rect, <= 8 X )
	littlefastfill W. BEQ,			( little, doit )
	A0 A2 L. CMPA,					( check if medimum rect on border )
	medfastfill W. BEQ,				( medimum, doit )
	2 WSIZE * d(SP) D0 L. MOVE,		( check for boundry condition )
	4 WSIZE * d(SP) D1 L. MOVE,  	( check for boundry condition )
	D1 B. NOT,						( negate a position )
	D0 D1 B. AND,					( Mask together )
	0F # D1 B. ANDI,				( And the masks )
	0F # D1 B. CMPI,   				( check if == )
	borderfastfill W. BEQ, 			( if on a boundry, fill fast else )
	D3 D2 B. MOVE,					( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,					( one less then actual )
L:	yscanloop						( start at top )
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D2 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. OR,					( Back on the screen )
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	(SP) D0 L. MOVE,				( X count )
L:	xscanloop						  
	D1 (A0)+ B. MOVE,				( Write to bitmap )
	D0 xscanloop DBRA,				( More to draw )

	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,					( mask byte, actual address )
	D1 (A2) B. OR,					( Back on the screen )
	A4 A2 L. ADDA,					( Next scan line, right )
	A5 A0 L. ADDA,					( Next scan line, Mid )
	A4 A1 L. ADDA,					( Next scan line, right )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 yscanloop  DBRA,				( Another line )
L:	ffilexit 
	(RP)+ M< A4-A6 >M L. MOVEM, ( restore context Whats happening ?? )
   5 WSIZE * # SP L. ADDA,
	NEXT, 

L: littlefastfill					( for 1 byte rect on x )
	D4 D3 B. AND,					( combine the masks )
	D3 D6 B. MOVE,					( setup complement mask )
	D6 B. NOT,
L: lyscanloop
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXNNNXX )
	D6 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. OR,					( Back on the screen )
	A4 A1 L. ADDA,					( Next scan line, Mid )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 lyscanloop  DBRA, 			( Another line )
	ffilexit B. BRA,

L: medfastfill						( medimum fast fill )
	D3 D0 B. MOVE,					( setup the complement masks )
	D0 B. NOT,
	D4 D2 B. MOVE,
	D2 B. NOT,
L:	myscanloop						( start at top )
	0 d(A3, D7) D6 B. MOVE,			( get the pattern )
	D6 D1 B. MOVE,					( get pattern )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D0 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. OR,					( Back on the screen )
	D6 D1 B. MOVE,					( get pattern )
	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D2 (A2) B. AND,					( mask byte, actual address )
	D1 (A2) B. OR,					( Back on the screen )
	A4 A2 L. ADDA,					( Next scan line, right )
	A4 A1 L. ADDA,					( Next scan line, right )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 myscanloop  DBRA,   			( Another line )
	ffilexit B. BRA,	   			( Exit )

L: borderfastfill
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,				( X count )
	1 # D2 W. ASR,					( COUNT / 2 )
L: yscanloopfil
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	D1 D0 B. MOVE,					( save pattern )
	8 # D1 W. LSL, 					( shift )
	D0 D1 B. OR,
	D2 D0 W. MOVE, 					( X count )
L:	xscanloopfil						  
	D1 (A1)+ W. MOVE,		   		( move pattern to bitmap )
	D0 xscanloopfil DBRA, 			( More to draw )
	A5 A1 L. ADDA,					( Next scan line, Mid )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 yscanloopfil DBRA,  			( Another line )
	ffilexit B. BRA,				( Exit )
END-CODE

CODE XORRECTFILL
    M< A4-A6 >M -(RP) L. MOVEM,  ( push context on stack )
	rectprep W. BSR,
	( do left mid right )
	A1 A2 L. CMPA,					( check if a little rect, <= 8 X )
	xlittlefastfill W. BEQ,			( little, doit )
	A0 A2 L. CMPA,					( check if medimum rect on border )
	xmedfastfill W. BEQ,				( medimum, doit )
	2 WSIZE * d(SP) D0 L. MOVE,		( check for boundry condition )
	4 WSIZE * d(SP) D1 L. MOVE,  	( check for boundry condition )
	D1 B. NOT,						( negate a position )
	D0 D1 B. AND,					( Mask together )
	0F # D1 B. ANDI,				( And the masks )
	0F # D1 B. CMPI,   				( check if == )
	xborderfastfill W. BEQ,  		( if on a boundry, fill fast else )
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,					( one less then actual )
L:	xyscanloop						( start at top )
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D1 (A1) B. EOR,					( Back on the screen )
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	(SP) D0 L. MOVE,				( X count )
L:	xxscanloop						  
	D1 (A0)+ B. EOR,				( Write to bitmap )
	D0 xxscanloop DBRA,				( More to draw )

	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D1 (A2) B. EOR,					( Back on the screen )
	A4 A2 L. ADDA,					( Next scan line, right )
	A5 A0 L. ADDA,					( Next scan line, Mid )
	A4 A1 L. ADDA,					( Next scan line, right )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 xyscanloop  DBRA,			( Another line )
L:	xffilexit 
	(RP)+ M< A4-A6 >M L. MOVEM, ( restore context Whats happening ?? )
   5 WSIZE * # SP L. ADDA,
	NEXT, 

L: xlittlefastfill					( for 1 byte rect on x )
	D4 D3 B. AND,					( combine the masks )
L: xlyscanloop
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXNNNXX )
	D1 (A1) B. EOR,					( Back on the screen )
	A4 A1 L. ADDA,					( Next scan line, Mid )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 xlyscanloop  DBRA, 			( Another line )
	xffilexit B. BRA,

L: xmedfastfill					( medimum fast fill )
L:	xmyscanloop						( start at top )
	0 d(A3, D7) D6 B. MOVE,			( get the pattern )
	D6 D1 B. MOVE,					( get pattern )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D1 (A1) B. EOR,					( Back on the screen )
	D6 D1 B. MOVE,					( get pattern )
	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D1 (A2) B. EOR,					( Back on the screen )
	A4 A2 L. ADDA,					( Next scan line, right )
	A4 A1 L. ADDA,					( Next scan line, right )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 xmyscanloop  DBRA,			( Another line )
	xffilexit B. BRA,				( Exit )

L: xborderfastfill
	(SP) D2 L. MOVE,				( X count )
	1 # D2 W. ASR,					( COUNT / 2 )
	1 # A5 L. SUBQ,
L: xyscanloopfil
	0 d(A3, D7) D1 B. MOVE,			( get the pattern )
	D1 D0 B. MOVE,					( save pattern )
	8 # D1 W. LSL, 					( shift )
	D0 D1 B. OR,
	D2 D0 L. MOVE, 					( X count )
L:	xxscanloopfil						  
	D1 (A1)+ W. EOR,		   		( move pattern to bitmap )
	D0 xxscanloopfil DBRA, 			( More to draw )
	A5 A1 L. ADDA,					( Next scan line, Mid )
	1 # D7 B. ADDQ,					( Inc the pattern pointer )
	07 # D7 B. ANDI,				( Mask for wrap around )
	D5 xyscanloopfil DBRA,  		( Another line )
	xffilexit B. BRA,				( Exit )
END-CODE

: XORRECTFILL2	  ( CODY SPECIAL )
	SWAPLOCK LOCK
	4>R DRAWPAGE DISPLAYPAGE EXCHANGE
   FILLPAT @ DUP R>4 4DUP 4>R
   XORRECTFILL
   DRAWPAGE DISPLAYPAGE EXCHANGE
   R>4 XORRECTFILL
	SWAPLOCK OFF
;

: RECTFILL2	  ( CODY SPECIAL )
   DRAWPAGE DISPLAYPAGE EXCHANGE
   SOLID-PAT DUP
   GETXY 2DUP >R >R
   GETXY 2DUP >R >R PATRECTFILL
   DRAWPAGE DISPLAYPAGE EXCHANGE
   R>4 PATRECTFILL
;

EXTENSIONS .IF
: COPYPAGE ( PAGEFROM PAGETO )
  PAGE>ADR SWAP PAGE>ADR SWAP PAGESIZE CMOVE
;

CODE TESTSCROLL
	M< A4-A6 >M -(RP) L. MOVEM,  	( push context on stack )
	(SP)+ M< A0-A5/D0-D7 >M MOVEM,  ( get scroll from stack )
	testscrlent BRA,				( try and scroll )
END-CODE
		
.THEN


CODE 
SCROLLUP
	M< A4-A6 >M -(RP) L. MOVEM,  	( push context on stack )
	rectprep W. BSR,
L:	testscrlent
   5 WSIZE * d(SP) D7 L. MOVE,     ( GET SIZE OF MOVE )
	( do left mid right )
	A1 A2 L. CMPA,					( check if a little rect, <= 8 X )
	littlefastscroll W. BEQ,		( little, doit )
	( WAS MEDFAST )
	2 WSIZE * d(SP) D0 L. MOVE,		( check for boundry condition )
	4 WSIZE * d(SP) D1 L. MOVE,  	( check for boundry condition )
	D1 B. NOT,						( negate a position )
	D0 D1 B. AND,					( Mask together )
	001F # D1 B. ANDI,				( And the masks )
	001F # D1 B. CMPI,  			( check if == )
	borderfastscroll W. BEQ, 		( if on a boundry, scroll fast else )
	D3 D2 B. MOVE,					( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,					( one less then actual )
L:	yscrollloop						( start at top )
	0 d(A1, D7) D1 B. MOVE,			( get the byte )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D2 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. OR,					( Back on the screen )
	(SP) D0 L. MOVE,				( X count )
L:	xscrollloop						  
	0 d(A0, D7) (A0)+ B. MOVE,	 	( Write to bitmap )
	D0 xscrollloop DBRA,			( More to draw )
	0 d(A2, D7) D1 B. MOVE,			( get the byte )
	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,					( mask byte, actual address )
	D1 (A2) B. OR,					( Back on the screen )
	A4 A2 L. ADDA,					( Next scroll line, right )
	A5 A0 L. ADDA,					( Next scroll line, Mid )
	A4 A1 L. ADDA,					( Next scroll line, right )
	D5 yscrollloop  DBRA,			( Another line )
L:	fscrlexit 
	(RP)+ M< A4-A6 >M L. MOVEM, ( restore context Whats happening ?? )
   5 WSIZE * # SP L. ADDA,
	NEXT, 

L: littlefastscroll				( for 1 byte rect on x )
	D4 D3 B. AND,					( combine the masks )
	D3 D6 B. MOVE,					( setup complement mask )
	D6 B. NOT,
L: lyscrollloop
	0 d(A1, D7) D1 B. MOVE,			( get the info )
	D3 D1 B. AND,					( Mask -> XXXNNNXX )
	D6 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. OR,					( Back on the screen )
	A4 A1 L. ADDA,					( Next scroll line, Mid )
	D5 lyscrollloop  DBRA, 			( Another line )
	fscrlexit W. BRA,

L: borderfastscroll
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,				( X count )
	2 # D2 L. LSR,					( COUNT / 4 )
	0 d(A1, D7) A2 LEA, 			( get address to move from )
L: yscrollloopfil
	D2 D0 L. MOVE, 					( X count )
L:	xscrollloopfil						  
	(A2)+ (A1)+ L. MOVE, 			( 4 uS. move to bitmap )
	D0 xscrollloopfil DBRA, 		( 1.8 uS. More to draw )
	A5 A1 L. ADDA,					( 1.2 uS. Next scroll line, Mid )
	A5 A2 L. ADDA,					( 1.2 uS. Next scroll line, Mid )
	D5 yscrollloopfil DBRA,  		( 1.8 uS. Another line )
	fscrlexit W. BRA,				( Exit )
END-CODE

( Scroll Down - ver 7.1.2 									11/07/91 )
CODE SCROLLDOWN
	M< A4-A5 >M -(RP) L. MOVEM,  	( push context on stack )
	rectprep W. BSR,
	D5 D7 L. MOVE,					( Get Y move size )
	XSIZE # D7 W. MULU,				( * 40  = offset )
	D7 A1 L. ADDA,					( A1 + offset )
	D7 A2 L. ADDA,					( A2 + offset )
   5 WSIZE * d(SP) D7 L. MOVE,     ( GET SIZE OF MOVE )
	( do left mid right )
	A1 A2 L. CMPA,					( check if a little rect, <= 8 X )
	dlittlefastscroll W. BEQ,		( little, doit )
	2 WSIZE * d(SP) D0 L. MOVE,		( check for boundry condition )
	4 WSIZE * d(SP) D1 L. MOVE,  	( check for boundry condition )
	D1 B. NOT,						( negate a position )
	D0 D1 B. AND,					( Mask together )
	001F # D1 B. ANDI,				( And the masks )
	001F # D1 B. CMPI,  			( check if == )
	dborderfastscroll W. BEQ, 		( if on a boundry, scroll fast else )
	D3 D2 B. MOVE,					( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	A2 A0 MOVEA,					( Get Source address = Right mask )
	2 # (SP) SUBQ,					( two less then actual )
	1 # A5 L. ADDA,					( 1 + for up movement )
L:	dyscrollloop   					( start at top )
	(A1) D1 B. MOVE,				( get the byte )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D2 0 d(A1, D7) B. AND,		   	( mask byte, actual address )
	D1 0 d(A1, D7) B. OR,		   	( Back on the screen )
	(SP) D0 L. MOVE,				( X count )
L:	dxscrollloop						  
	-(A0) 0 d(A0, D7) B. MOVE, 	 	( Write to bitmap )
	D0 dxscrollloop DBRA,			( More to draw )
	(A2) D1 B. MOVE,				( get the byte )
	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D6 0 d(A2, D7) B. AND,			( mask byte, actual address )
	D1 0 d(A2, D7) B. OR,	  		( Back on the screen )
	A4 A2 L. SUBA,					( Next scroll line, right )
	A5 A0 L. SUBA,					( Next scroll line, Mid )
	A4 A1 L. SUBA,					( Next scroll line, right )
	D5 dyscrollloop  DBRA,			( Another line )
L:	dfscrlexit 
	(RP)+ M< A4-A5 >M L. MOVEM, ( restore context Whats happening ?? )
   6 WSIZE * # SP L. ADDA,
	NEXT, 

L: dlittlefastscroll				( for 1 byte rect on x )
	D4 D3 B. AND,					( combine the masks )
	D3 D6 B. MOVE,					( setup complement mask )
	D6 B. NOT,
L: dlyscrollloop
	(A1) D1 B. MOVE,				( get the info )
	D3 D1 B. AND,					( Mask -> XXXNNNXX )
	D6 0 d(A1, D7) B. AND,			( mask byte, actual address )
	D1 0 d(A1, D7) B. OR,			( Back on the screen )
	A4 A1 L. SUBA,					( Next scroll line, Mid )
	D5 dlyscrollloop  DBRA, 			( Another line )
	dfscrlexit W. BRA,

L: dborderfastscroll
	(SP) A1 L. ADDA, 				( + X count )
	1 # A1 L. ADDQ,					( + 1 == addr * 40 + xcount + 1 )
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,				( X count )
	2 # D2 L. LSR,					( COUNT / 4 )
	0 d(A1, D7) A2 LEA, 			( get address to move to )
L: dyscrollloopfil
	D2 D0 L. MOVE, 					( X count )
L:	dxscrollloopfil						  
	-(A1) -(A2) L. MOVE, 			( 4 uS. move to bitmap )
	D0 dxscrollloopfil DBRA, 		( 1.8 uS. More to draw )
	A5 A1 L. SUBA,					( 1.2 uS. Next scroll line, Mid )
	A5 A2 L. SUBA,					( 1.2 uS. Next scroll line, Mid )
	D5 dyscrollloopfil DBRA,  		( 1.8 uS. Another line )
	dfscrlexit W. BRA,				( Exit )
END-CODE

: SCROLLDN		( Scroll the current window DOWN )
	CHARYSPACE @L >R R@ 64*	( compute size of move )
	YCLPL 2@ 2- YCLPH 2@ 2- DUP 2+ YCLPL @ - R@ MOD - R> - SCROLLDOWN
 	CLRPAT @L YMARGL 2@ XMARGH @L OVER CHARYSPACE @ + 1- PATRECTFILL 
;

: INSLINEDN ( INSERT A LINE AT THE CURSOR POSITION, Scroll Down )
	CHARYSPACE @L >R R@ 64*	( compute size of move )
	XCLPL @ YCURS @ YCLPH 2@ 2- DUP 2+ YCLPL @ - R@ MOD - R> - SCROLLDOWN
 	CLRPAT @L XCLPL @L YCURS @L CHARYSPACE @L + 
	XCLPH @L  OVER CHARYSPACE @L + 2- PATRECTFILL 
;

: DELLINEDN	( DELETE LINE AT THE CURSOR POSITION, Scroll down )
	CHARYSPACE @L >R R@ 64*	( compute size of move )
	XMARGL @L YCURS @L YMARGH 2@ R@ - SCROLLDOWN
	CLRPAT @L YMARGL 2@ R> - XMARGH @L YMARGL @L 1+ PATRECTFILL 
;

: SCROLL2DN	( Scroll 2 pages of windows down )
	DRAWPAGE @L 
	DISPLAYPAGE @L DRAWPAGE !L SCROLLDN
	DRAWPAGE !L SCROLLDN
;

CODE MASKRECTFILL
   M< A0-A6 >M -(RP) L. MOVEM,  	( push context on stack )
	rectprep W. BSR,
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	littlefastmfill W. BEQ,				( little, doit )
	8 WSIZE * d(SP) D0 L. MOVE,			( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  		( check for boundry condition )
	D1 B. NOT,							( negate a position )
	D0 D1 B. AND,						( Mask together )
	0F # D1 B. ANDI,					( And the masks )
	0F # D1 B. CMPI,   					( check if == )
	borderfastmfill W. BEQ, 			( if on a boundry, fill fast else )
	D3 D2 B. MOVE,						( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,						( one less then actual )
L:	yscanloopm							( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D2 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	(SP) D0 L. MOVE,					( X count )
L:	xscanloopm						  
	0 d(A0, D7) D1 B. MOVE,				( get the pattern )
	D1 (A0)+ B. MOVE,					( Write to bitmap )
	D0 xscanloopm DBRA,					( More to draw )
	0 d(A2, D7) D1 B. MOVE,				( get the pattern )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A5 A0 L. ADDA,						( Next scan line, Mid )
	A4 A1 L. ADDA,						( Next scan line, right )
	D5 yscanloopm  DBRA,				( Another line )
L:	ffilexitm 
	(RP)+ M< A0-A6/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
	NEXT, 

L: littlefastmfill					( for 1 byte rect on x )
	D4 D3 B. AND,					( combine the masks )
	D3 D6 B. MOVE,					( setup complement mask )
	D6 B. NOT,
L: lyscanloopm
	0 d(A1, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXNNNXX )
	D6 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. OR,					( Back on the screen )
	A4 A1 L. ADDA,					( Next scan line, Mid )
	D5 lyscanloopm  DBRA, 			( Another line )
	ffilexitm B. BRA,

L: borderfastmfill
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,				( X count )
	1 # D2 W. ASR,					( COUNT / 2 )
L: yscanloopfilm
	D2 D0 W. MOVE, 					( X count )
L:	xscanloopfilm						  
	0 d(A1, D7) D1 W. MOVE,			( get the pattern )
	D1 (A1)+ W. MOVE,		   		( move pattern to bitmap )
	D0 xscanloopfilm DBRA, 			( More to draw )
	A5 A1 L. ADDA,					( Next scan line, Mid )
	D5 yscanloopfilm DBRA,  		( Another line )
	ffilexitm B. BRA,				( Exit )
END-CODE

CODE XMASKRECTFILL
    M< A4-A6 >M -(RP) L. MOVEM,  	( push context on stack )
	rectprep W. BSR,
	( do left mid right )
	A1 A2 L. CMPA,					( check if a little rect, <= 8 X )
	littlefastxmfill W. BEQ,		( little, doit )
	8 WSIZE * d(SP) D0 L. MOVE,		( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  	( check for boundry condition )
	D1 B. NOT,						( negate a position )
	D0 D1 B. AND,					( Mask together )
	0F # D1 B. ANDI,				( And the masks )
	0F # D1 B. CMPI,   				( check if == )
	borderfastxmfill W. BEQ, 		( if on a boundry, fill fast else )
	D3 D2 B. MOVE,					( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,					( one less then actual )
L:	yscanloopxm						( start at top )
	0 d(A1, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXXNNNN )
	D2 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. EOR,					( Back on the screen )
	(SP) D0 L. MOVE,				( X count )
L:	xscanloopxm						  
	0 d(A0, D7) D1 B. MOVE,			( get the pattern )
	D1 (A0)+ B. EOR,				( Write to bitmap )
	D0 xscanloopxm DBRA,			( More to draw )
	0 d(A2, D7) D1 B. MOVE,			( get the pattern )
	D4 D1 B. AND,					( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,					( mask byte, actual address )
	D1 (A2) B. EOR,					( Back on the screen )
	A4 A2 L. ADDA,					( Next scan line, right )
	A5 A0 L. ADDA,					( Next scan line, Mid )
	A4 A1 L. ADDA,					( Next scan line, right )
	D5 yscanloopxm  DBRA,			( Another line )
L:	ffilexitxm 
	(RP)+ M< A4-A6 >M L. MOVEM, ( restore context Whats happening ?? )
	NEXT, 

L: littlefastxmfill				( for 1 byte rect on x )
	D4 D3 B. AND,					( combine the masks )
	D3 D6 B. MOVE,					( setup complement mask )
	D6 B. NOT,
L: lyscanloopxm
	0 d(A1, D7) D1 B. MOVE,			( get the pattern )
	D3 D1 B. AND,					( Mask -> XXXNNNXX )
	D6 (A1) B. AND,					( mask byte, actual address )
	D1 (A1) B. EOR,					( Back on the screen )
	A4 A1 L. ADDA,					( Next scan line, Mid )
	D5 lyscanloopxm  DBRA, 			( Another line )
	ffilexitxm B. BRA,

L: borderfastxmfill
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,				( X count )
	1 # D2 W. ASR,					( COUNT / 2 )
L: yscanloopfilxm
	D2 D0 W. MOVE, 					( X count )
L:	xscanloopfilxm						  
	0 d(A1, D7) D1 W. MOVE,			( get the pattern )
	D1 (A1)+ W. EOR,		   		( move pattern to bitmap )
	D0 xscanloopfilxm DBRA, 		( More to draw )
	A5 A1 L. ADDA,					( Next scan line, Mid )
	D5 yscanloopfilxm DBRA,  		( Another line )
	ffilexitxm B. BRA,				( Exit )
END-CODE

: PAGE>ADR NPAGES AND 4000 * 60000 + ;

: ADR>PAGE	60000 - 4000 / ;

HEX

: RECT	( x1,y1 x2,y2 <-- TOS, RECTANGLE outline, calls fastdraw )
	3PICK 3PICK 3PICK 1- 5 PICK  DRAW  ( X1,Y1 TO X2,Y1 )
	1 PICK 3PICK 3PICK 3PICK 1-  DRAW  ( X2,Y1 TO X2,Y2 )
	1 PICK 1 PICK 5 PICK 1+ 3PICK  DRAW  ( X2,Y2 TO X1,Y2 )
	3PICK 1 PICK 5 PICK 5 PICK 1+  DRAW  ( X1,Y2 TO X1,Y1 )
	4 NDROP
;

: SETDRAW	( PAGE 0-3 )
	PAGE>ADR DRAWPAGE !L 
;

: SETDISP
  DUP PAGE>ADR DISPLAYPAGE !L  
  LOCKSCREEN @L IF
	  DROP
  ELSE
		4 SHIFT DUP 5000F C! NOT 80 OR 5000E C!  ( display / tone fix )
  THEN
;

: FORCEDISP
  		DUP PAGE>ADR DISPLAYPAGE !L  
		4 SHIFT DUP 5000F C! NOT 80 OR 5000E C!  ( display / tone fix )
;

: SETMASK
  PAGE>ADR MASKPAGE !L  
;

: SETALT
  PAGE>ADR ALTDRAWPAGE !L  
;

EXTENSIONS .IF
: SETACT DUP SETDISP SETDRAW ;
.THEN

( CLS - clear screen )
: CLS
	CLRPAT @L YCLPL 2@ YCLPH 2@ PATRECTFILL 
;

EXTENSIONS .IF
: ERA
	CLRPAT @L 0 0 XPIXSIZE 1- YPIXSIZE 1- PATRECTFILL 
;
.THEN


( initialize the display and control variables for emerald emulation )

: INITDISP
	8 TABSPACE !L					( Set tab spacing to 8, 16, 24 ... )
	TABMAP1 TABMAP !L				( init tab map )
	INIT-TAB-MAP 					( Init the tab mapping, col 8 16 ... )
	CLEAR-PAT CLRPAT !L  			( set the clear pattern to erase )
	LOCKSCREEN OFF					( independent cursors for all screens )
	SOLID-PAT FILLPAT !L  			( fill pattern )
	CLEAR-PAT FILLPAT1 !L  			( fill pattern 1 )
	HALFTONE-LINEPAT LINEPAT !L   	( line pattern solid )
	LASTX OFF						( initialize lastx and y )
	LASTY OFF
	CLIPFLAG OFF		   			( TURN OFF CLIPPING )
	3 2 YSCALE 2! 					( set scaling factors for big char )
  	0 SETATTR
	0 0 01FF 0FF WDOINIT			( initialize the windows )
	10 0 01F0 0FF MARGINIT			( setup STANDARD margin )
	60000 DRAWPAGE !L 				( set the drawing page to the default )
  	0 3 DO 							( clear all the screens )
		I SETDRAW CLS I SETDISP 
	-1 +LOOP
  	0 3 DO 							( clear all the screens )
		I SETDRAW HOME I SETDISP 
	-1 +LOOP
	10 CSPEED !L  					( set cursor speed )
  	CURSORFLAG OFF             		( cursor is off )
	['] CURSOR-BAR CURSORMODE !L 	( setup cursor vector )
	['] SCROLL SCROLLUPVECT !L    	( set the scroll UP vector address )
	['] SCROLLDN SCROLLDNVECT !L    ( set the scroll DOWN vector address )
	['] DRAW1 DRAWMODE !L 			( set the drawing mode )
	['] PLOT1 PLOTMODE !L 			( and plot mode )
	['] PATRECTFILL RECTMODE !L 	( SET RECTANGLE MODE )
	['] PATRECTFILL POLYMODE !L 	( SET POLYGON MODE )
	1 SETMASK	 					( set the mask page )
	0 SETALT			 			( set the alternate page )
	1 SETDRAW						( SET DRAW PAGE )
	0 SETDISP
  	16000030 PRINTCTRL !L 			( set print control mode ) 
	( add initilization here )
;

EXTENSIONS .IF
CODE SCROLLFAST	( Scroll FULL SCREEN UP FAST )
	2700 # SR MOVE,	  	
 	ACTIVETASK L. , A0 MOVEA,		( get drawpage address )
	drawpage d(A0) A1 L. MOVEA,
	#BYTES/PAGE # D0 L. MOVE,		( get # words to move  )
	charyspace d(A0) D1 L. MOVE,   	( Get Y SPACING )
	6 # D1 L. LSL,					( Y * 64 )
	D1 D0 L. SUB,					( COUNT - BOTTOM Y )
	2 # D0 L. ASR,					( MAKE IT WORD COUNT )
	A1 A2 L. MOVEA,					( GET ADDRESS )
	D1 A2 L. ADDA,					( ADD OFFSET )
L:	movit
	(A2)+ (A1)+ L. MOVE,			( MOVE DATA )
	D0 movit DBRA,					( FOR FULL PAGE )
	clrpat d(A0) A0 L. MOVE,		( GET CLEAR PATTERN )
	(A0) D0 L. MOVE,				( PATTERN )
L: clrit
	D0 (A1)+ L. MOVE,				( CLEAR OUT PAGE )
	D1 clrit DBRA,					( LOOP TILL CLEAR )
	2000 # SR MOVE,	  	
	NEXT,
END-CODE
.THEN

: SCROLL	( Scroll the current window UP )
	CHARYSPACE @L >R R@ 64*	( compute size of move )
	YCLPL 2@ YCLPH 2@ R@ - SCROLLUP
	CLRPAT @L XCLPL @L YCLPH @L R> - XCLPH @L YCLPH @L PATRECTFILL
;

: SCROLL2	( Scroll 2 pages of windows UP )
	DRAWPAGE @L 
	DISPLAYPAGE @L DRAWPAGE !L SCROLL
	DRAWPAGE !L SCROLL
;

: INSLINE	( INSERT A LINE AT THE CURSOR POSITION )
	CHARYSPACE @L >R R@ 64*	( compute size of move )
	YMARGL 2@ XMARGH @L YCURS @L SCROLLUP
	CLRPAT @L XMARGL @L YCURS @L XMARGH @L YCURS @L R> + 1- PATRECTFILL 
;

: DELLINE	( DELETE LINE AT THE CURSOR POSITION )
	CHARYSPACE @L >R R@ 64*	( compute size of move )
	XMARGL @L YCURS @L YMARGH 2@ R@ - SCROLLUP
	CLRPAT @L XMARGL @L YMARGH @L R> - YMARGH 2@ 1+ PATRECTFILL 
;


: CURSOR-BAR	( UNDERBAR CURSOR )
	YCURS 2@ 
	CHARYSPACE @L +  2DUP 
	SWAP CHARXSPACE @L + 1- SWAP 
	DRAWXOR
;

: CURSOR-2BAR	( UNDERBAR, BOTH SCREEN CURSOR )
	YCURS 2@ 
	CHARYSPACE @L +  2DUP 
	SWAP CHARXSPACE @L + 1- SWAP 
	SWAPLOCK LOCK
   4DUP DRAWXOR 
   DRAWPAGE @ >R DISPLAYPAGE @ DRAWPAGE ! DRAWXOR R> DRAWPAGE !
   SWAPLOCK OFF
;

: CURSOR-BLOCK	( BLOCK CURSOR )
	AREAPAT 60 + 
	YCURS 2@ 
	OVER CHARXSPACE @L 
 	+ 
	OVER CHARYSPACE @L 1- +  
	XORRECTFILL
;


: CURSOR-DISPLAY		( DISPLAY TEXT CURSOR )
	CURSORFLAG @L NOT
	IF 
		CURSORFLAG ON
		CURSORMODE PERFORM
	THEN
;

: CURSOR-REMOVE	( REMOVE TEXT CURSOR )
	CURSORFLAG @L 
  	IF 
  		CURSORFLAG OFF
  		CURSORMODE PERFORM
  	THEN
;
-HEADERS

CODE CURSORMOTION	( CURSOR MOTION - +-X +-Y OFFSET, RESTORE IF OFF )
		ACTIVETASK , A0 L. MOVEA,	( get pointer to active task )
		(SP)+ D0 L. MOVE,			( GET Y direction )
		(SP)+ D2 L. MOVE,			( Get X direction )
		checkycurs BEQ,
		xcurs d(A0) D3 L. MOVE,		( Get cursor position )
		D3 D2 L. ADD,				( move cursor, internally )
		xmargl d(A0) D2 L. CMP,		( Less then low margin ? )
		noxlow BLT,					( Yes, cursor outside, correct )
		xmargh d(A0) D4 L. MOVE,	( Get marg position )
		charxspace d(A0) D4 L. SUB,	( Calculate max position )
		D2 D4 L. CMP,				( Check if X out of limit )
		setxcurs BGE,				( Ok, inside window )
L:	noxlow		
		D3 D2 L. MOVE,				( restore X cursor )
L:	setxcurs		
		D2 xcurs d(A0) L. MOVE,		( save cursor position )
L:	checkycurs		
		D0 L. TST,
		nosety BEQ,
		ycurs d(A0) D1 L. MOVE,		( Get cursor position )
		D1 D0 L. ADD,				( move cursor, internally )
		ymargl d(A0) D0 L. CMP,		( Less then low margin ? )
		noylow BGE,					( Yes, cursor outside, correct )
		D1 D0 L. MOVE,				( restore cursor )
		7 SCROLL-ENABLE - # printctrl d(A0) BTST, ( If true scrolling enabled  )
		cursok BEQ,					( Don't scroll )
		scrolldnvect d(A0) W MOVE, 	( perform the scrolling routine )
       (W)  A0 MOVE,   
		(A0) JMP,   
L:	noylow		
		ymargh d(A0) D4 L. MOVE,	( Get marg position )
		charyspace d(A0) D4 L. SUB,	( Calculate max position )
		D0 D4 L. CMP,				( Check if Y out of limit )
		cursok BGE,					( Ok, inside window )
		D1 D0 L. MOVE,				( restore cursor )
		7 SCROLL-ENABLE - # printctrl d(A0) BTST, ( If true scrolling enabled  )
		cursok BEQ,					( Don't scroll )
		scrollupvect d(A0) W MOVE, 	( perform the scrolling routine )
       (W)  A0 MOVE,   
		(A0) JMP,   
L:	cursok
		D0 ycurs d(A0) L. MOVE,		( save cursor position )
L: nosety
		NEXT,
END-CODE
HEADERS


		
DECIMAL

: CURSORUP		( Move cursor up a line, wrap at top )
	0 CHARYSPACE @ NEGATE CURSORMOTION
;			

: CURSORDN		( Move the cursor down a line )
	0 CHARYSPACE @ CURSORMOTION
;

: CLEAR-HOME
	CLEAR-ON-HOME PRINTCTRL BITTEST	IF
	CLS
	THEN
	HOME
;


: CURSORLEFT	( Move the cursor left )
	CHARXSPACE @ NEGATE 0 CURSORMOTION
;

: CURSORRIGHT	( Move the cursor right )
	CHARXSPACE @ 0 CURSORMOTION
;

: CURSORRET		( Move the cursor down and to left I.E. CRET )
  		CR-ENABLE PRINTCTRL BITTEST	 
		IF XMARGL @L XCURS !L 	THEN 			( CARRAGE RETURN )
		CR=CRLF	PRINTCTRL BITTEST  			( If true cr = crlf )
		IF CURSORDN THEN 					( DO Lf TOO )
;

HEX
CODE TAB		( Move the cursor to the next or last tab position )
		ACTIVETASK , A0 L. MOVEA,		( GET ACTIVETASK ADDRESS )
		(IP)+ W MOVE,   (W) A2 MOVE,  	( SETUP NEXT VECTOR )        
		tabmap d(A0) A1 L. MOVEA,		( GET POINTER TO TABMAP )
		ycurs d(A0) D2 L. MOVE,			( GET Y CURSOR )
		ymargl d(A0) D2 L. SUB,	 		( AND CALCULATE CHARACTER POS )
		charyspace 2+ d(A0) D2 W. DIVU,	( / CHARACTER Y SPACING )
		0FFFF # D2 L. ANDI,				( MASK REMAINDER )
		xcurs d(A0) D3 L. MOVE,			( XCURS )
		xmargl d(A0) D3 L. SUB,				
		charxspace 2+ d(A0) D3 W. DIVU,	( / CHARACTER Y SPACING )
		0FFFF # D3 L. ANDI,				( MASK REMAINDER )
		1 # D3 L. ADD,					( GET NEXT CHARACTER POSITION, fix )
		ymargh d(A0) D5 L. MOVE,		( CALC TOTAL # Y CHARS THIS WINDOW )
		ymargl d(A0) D5 L. SUB,			( max - min window )
		charyspace 2+ d(A0) D5 W. DIVU,	( [max-min] / char Y spacing )
		0FFFF # D5 L. ANDI,				( MASK REMAINDER )
		xmargh d(A0) D6 L. MOVE,		( CALC TOTAL # X CHARS THIS WINDOW )
		xmargl d(A0) D6 L. SUB,			( max - min window )
		charxspace 2+ d(A0) D6 W. DIVU,	( [max-min] / char X spacing )
		0FFFF # D6 L. ANDI,				( MASK REMAINDER )
		D5 D4 L. MOVE,					( Terminal count, did'nt find it )
		D6 D4 W. MULU,					( Calculate # characters in window )
		
L: checktab
		D2 D0 L. MOVE,					( GET Y CURSOR )
		D6 D0 W. MULU,					( CURSOR * 80 CHARS )
		D3 D0 L. ADD,					( YCURS * 80 + XCURS )
		D0 D1 L. MOVE, 					( CALC THE BITMAP ADDRESS )
		3 # D0 L. ASR,
		0 d(A1, D0) B. TST,				( ANY TABs SET This byte ? )
		foundtab BNE,					( found a tab )
		8 # D3 L. ADDQ,					( GET NEXT BYTE )
		00FFFF8 # D3 L. ANDI,		 	( MASK LOWER BITS )
		8 # D4 L. SUBQ,					( DEC TABCOUNT BY 8 )
		nexttbyte BRA,					( check next byte )
L:	foundtab
		D1 NOT,
		7 # D1 L. ANDI, 
		D1 0 d(A1, D0) BTST,			( TAB SET HERE ? )
		atatab BNE,						( FOUND A TAB ) 
		1 # D3 L. ADDQ,					( inc the cursor )
L: nexttbyte
		D6 D3 L. CMP,	 				( >= max ? )
		nexttab BLT,
		D3 L. CLR,						( reset x )
		1 # D2 L. ADDQ,					( increment y )
		D5 D2 L. CMP,					( > Y max )
		nexttab BLT, 					( <= MAX )
		scrollupvect d(A0) W MOVE, 		( scrolling on NEXT )
       (W) A2 MOVE,   
		WSIZE # IP SUBQ,				( CORRECT ADDRESS )
		1 # D2 L. SUBQ,					( fix y )
L:	nexttab
		D4 checktab DBRA,	   			( FOR 2000 TABS POTENTALLY )
		(A2) JMP,						( No tabs set, blow )
L:	atatab			( found a tab )
		charyspace 2+ d(A0) D2 W. MULU,	( / CHARACTER Y SPACING )
		ymargl d(A0) D2 L. ADD,			( AND CALCULATE CHARACTER POS )
		D2 ycurs d(A0) L. MOVE,			( Set xcurs )						
		charxspace 2+ d(A0) D3 W. MULU,	( CALC Character X spacing )
		xmargl d(A0) D3 L. ADD,			( position )
		D3 xcurs d(A0) L. MOVE,			( Set xcurs )						
		(A2) JMP,						( No tabs set, blow )
END-CODE				


CODE CURSORNEXT
L:	cursnext	( Move the cursor to the next character )
		ACTIVETASK , A0 L. MOVEA,	( get pointer to active task )
		xcurs d(A0) D0 L. MOVE,		( get xcurs )
		ycurs d(A0) D2 L. MOVE,		( get ycurs )
		charxspace d(A0) D0 L. ADD, ( move cursor to left )
		xmargh d(A0) D1 L. MOVE, 	( get xclip high )
		charxspace d(A0) D1 L. SUB, ( get maximum allowable position for x )
		D0 D1 L. CMP,				( check if out of bounds )
		xcurok BGE,					( x position ok )
		xmargl d(A0) D0 L. MOVE,	( position cursor to left )
		charyspace d(A0) D2 L. ADD, ( move cursor down )
		ymargh d(A0) D1 L. MOVE,	( get yclip high )
		charyspace d(A0) D1 L. SUB, ( get maximum allowable position for y )
		D2 D1 L. CMP,				( check if out of bounds )
		xcurok BGT,					( y position ok )
		ycurs d(A0) D2 L. MOVE,		( restore ycurs )
		D0 xcurs d(A0) L. MOVE,		( restore the cursor, x position  )
		D2 ycurs d(A0) L. MOVE,		( restore x cursor )
		7 SCROLL-ENABLE - # printctrl d(A0) BTST, ( true=scrolling enabled  )
		xcurok BEQ,					( Don't scroll )
		scrollupvect d(A0) W MOVE, 	( perform the scrolling routine )
       (W)  A0 MOVE,   
		(A0) JMP,   				( EXECUTE SCROLLING VECTOR )
L:		xcurok		
		D0 xcurs d(A0) L. MOVE,		( restore the cursor, x position  )
		D2 ycurs d(A0) L. MOVE,		( restore x cursor )
NEXT,
END-CODE

EXTENSIONS .IF
: CURSORADDR	( Move cursor to character address, window relative )
	CHARYSPACE @L * YMARGL @L + 
	SWAP
	CHARXSPACE @L * XMARGL @L + 
	SWAP
	LIMXY
	YCURS !L 
	XCURS !L 
;
.THEN

HEX

: WDOINIT ( XL,YL,XH,YH <- TOS, INITIALIZE WINDOW )
	2OVER 2OVER MARGINIT
	YCLPH 2! 
	2DUP YCLPL 2!
	YCURS 2! 
;

CODE MARGINIT ( XL,YL,XH,YH <- TOS, INITIALIZE TEXT MARGINS )
	ACTIVETASK , A0 L. MOVE,		( GET LOCAL BASE ADDRESS )
	(SP)+ D0 L. MOVE,
	D0 ymargh d(A0) L. MOVE,  
	(SP)+ D0 L. MOVE,
	D0 xmargh d(A0) L. MOVE,
	(SP)+ D0 L. MOVE,
	D0 ymargl d(A0) L. MOVE, 
	D0 ycurs  d(A0) L. MOVE,
	(SP)+ D0 L. MOVE,
	D0 xmargl d(A0) L. MOVE,
	D0 xcurs  d(A0) L. MOVE,
	NEXT,
END-CODE


CODE PUSH-WINDOW
	ACTIVETASK , A0 L. MOVE,	( GET POINTER TO LOCAL AREA )
	9 # D0 L. MOVE,
	chset d(A0) A0 LEA,			( get address of window )
1$:
	-(A0) -(SP) L. MOVE,		( POP STUFF OFF STACK, TO LOCAL AREA )
	D0 1$ DBRA,					( FOR 8 WORDS )
	NEXT,
END-CODE

CODE POP-WINDOW
	ACTIVETASK , A0 L. MOVE,	( GET POINTER TO LOCAL AREA )
	9 # D0 L. MOVE,
	ycurs d(A0) A0 LEA,			( get address of window / text cursor )
1$:
	(SP)+ (A0)+ L. MOVE,		( PUSH STUFF ON STACK )
	D0 1$ DBRA,					( FOR 8 WORDS )
	NEXT,
END-CODE

CODE MASKCHXY
	07F # (SP) ANDI,
	ACTIVETASK , A0 L. MOVE,	( GET POINTER TO LOCAL AREA )
	xcurs d(A0) -(SP) L. MOVE,
	ycurs d(A0) -(SP) L. MOVE,
	NEXT,
END-CODE

: PUTCH				( put character on the screen )
       MASKCHXY CHARMODE PERFORM CURSORNEXT
;

: PUTCHX				( put EXTENDED character on the screen )
       XCURS @ YCURS @ CHARMODE PERFORM  CURSORNEXT
;

( DO TABLE LOOKUP AND VECTOR USING CHARACTER POINTER )

( ANSI / ESCAPE CODE CHARACTER VECTOR HANDLER )

CODE PUTC
	(SP) D0 L. MOVE,					( GET CHARACTER )
	0FF # D0 L. ANDI,					( MASK IT )
	2 # D0 L. ASL,						( * 4 )
	ACTIVETASK , A0 L. MOVEA,			( GET ACTIVETASK ADDRESS )
	decodetbl d(A0) A1 L. MOVEA, 		( GET DECODER TABLE ADDR )
	0 d(A1, D0) D0 L. MOVE,        		( WORD POINTER ADDRESS )
	D0 lastcmd d(A0) L. MOVE,			( SAVE LAST COMMAND )
	dkey-perform BGE,					( IF NEG SET, DROP STACK ENTRY)
	WSIZE # SP ADDA,					( FIX STACK, POP CHAR OFF )
L: dkey-perform
	D0 W L. MOVEA,				
	ANSI-DECODE-TABLE # A1 L. MOVEA, 	( RESTORE DECODE TABLE TO ANSI )
	A1 decodetbl d(A0) L. MOVE,			( LOCATION OF ANSI DECODE TABLE )
   (W) A0 MOVE,   						( CFA ADDRESS )
	(A0) JMP,   						( DO THE CODE )
END-CODE    

EXTENSIONS .IF
CODE CHECK-ERROR	( CHECK ERROR COUNT, IF ERRORS POP FLAG, RETURN -1 )
	ACTIVETASK , A0 L. MOVEA,			( GET ACTIVETASK ADDRESS )
	errorcount d(A0) D0 L. MOVE,		( GET ERROR COUNT )
	D0 (SP) L. OR,						( SET FLAG, ERROR )
	NEXT,
END-CODE
.THEN


: HOME
		XMARGL @L XCURS !L YMARGL @L YCURS !L  ( HOME ) 
;

( PUTCHAR - PUT CHARACTER OF SELECTED SET AT X Y POSITION )

( PREP AND COMPUTE ADDRESSES FOR CHARACTER HANDLER )
PROC putchar
	(SP)+ D2 L. MOVE,			( get y position )
	(SP)+ D1 L. MOVE,			( get x position )
	8 # D2 L. LSL,			   	( compute the screen address )
	D2 D2 L. ADD, 			   	( y * 40 * 8, )
	D1 D2 L. ADD, 			   	( compute screen address, discard low 3 bits )
	03 # D2 L. LSR,			   	( divide by 08 = # of bit positions )
	ACTIVETASK L. , A4 MOVEA,	( get the char set base address )
	drawpage d(A4) A0 L. MOVEA,	( get drawing address )
	D2 A0 L. ADDA,			   	( get correct screen address )
	chset d(A4) A3 L. MOVEA,   	( Get the character set address )
   (A3)+ D5 W. MOVE,          	( Get character X size )
	(A3)+ D4 W. MOVE,		   	( get the Y count for charset )
   (A3)+ D6 W. MOVE,          	( get block count )
	(SP)+ D3 L. MOVE,		   	( Get character position )
	20 # D3 B. SUBI,		   	( Char - 31 )
   D4 D3 W. MULU, 			   	( Index character )
	07 # D1 W. ANDI,		   	( mask rotation bits )
   08 # D7 MOVEQ,             	( Get right mask )
   D1 D7 W. SUB,              	( 8 - xpos = right shift )
	(A3)+ D5 W. MOVE,		   	( mask for writeover )
	D5 D0 W. MOVE,			   	( mask for writeover )
	D7 D5 W. LSL,			   	( get right mask )
   D1 D0 W. LSR,               ( get left mask )
	D3 A3 L. ADDA,			   	( get the address )
	1 # D4 L. SUBQ,				( decrement count )
	RTS,					   	( DONE )
END-PROC


CODE PUTCHAR		( CHAR X Y <-- TOS )
   A4 -(RP) L. MOVE,  ( push context on stack )
	putchar BSR,
	D5 B. NOT,					( complement masks )
	D0 B. NOT,					( complement masks )
	XSIZE 1- # A2 L. MOVEA,		( increment Count, 1+ pre inc )
L: csloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          	( For high and low )
   D1 D2 B. LSR,           	( move into position )
   D7 D3 B. LSL,           	( Bottom of character )
   D0 (A0)  B. AND,			( clear out area to write into ) 
   D2 (A0)+ B. OR, 			( Put it in the displayed page )
   D5 (A0)  B. AND, 			( clear out area to write into ) 
   D3 (A0) B. OR,  			( Put it in the displayed page ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
	D4 csloop DBRA,   			( until done )
	nofilblock BRA,				( enter at end )
L: clrblock
   D0 (A0)+  B. AND, 			( clear out area to write into ) 
   D5 (A0)  B. AND, 			( clear out area to write into ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
L: nofilblock
	D6 clrblock DBRA,  			( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTINVCHAR  ( inverse character drawing, clears background )
   A4 -(RP) L. MOVE,  			( push context on stack )
	putchar W. BSR,				( prep the registers - setup )
L: csinvloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          	( For high and low )
   D1 D2 B. LSR,           	( move into position )
   D7 D3 B. LSL,           	( Bottom of character )
   D0 (A0)  B. OR,				( clear out area to write into ) 
   D2 (A0)+ B. EOR, 			( Put it in the displayed page )
   D5 (A0)  B. OR,				( clear out area to write into ) 
   D3 (A0) B. EOR,  			( Put it in the displayed page ) 
	XSIZE 1- # A0 L. ADDA,		( increment Count, 1+ pre inc )
	D4 csinvloop DBRA, 			( until done )
	inofilblock BRA,   			( enter at end )
L: iclrblock
   D0 (A0)+  B. OR, 			( clear out area to write into ) 
   D5 (A0)  B. OR, 			( clear out area to write into ) 
	XSIZE 1- # A0 L. ADDA,		( increment Count, 1+ pre inc )
L: inofilblock
	D6 iclrblock DBRA,  		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTMASKCHAR
   A4 -(RP) L. MOVE,  			( push context on stack )
	putchar W. BSR,
	maskpage d(A4) A2 L. MOVEA,	( get mask drawing address )
	D2 A2 L. ADDA,				( add to mask )
L: andcsloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          	( For high and low )
   D1 D2 B. LSR,           	( move into position )
   D7 D3 B. LSL,           	( Bottom of character )
   (A2)+ D2 B. AND, 			( Put it in the displayed page ) 
   (A2)+ D3 B. AND, 			( Put it in the displayed page ) 
   D2 (A0)+ B. OR, 			( Put it in the displayed page ) 
   D3 (A0)+ B. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	XSIZE 2 - #  A2 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 andcsloop DBRA,   		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUT2CHAR
   A4 -(RP) L. MOVE,  			( push context on stack )
	putchar W. BSR,
	displaypage d(A4) A1 L. MOVEA,	( get drawing address )
	D2 A1 L. ADDA,			   	( get correct screen address )
	D5 B. NOT,					( complement masks )
	D0 B. NOT,					( complement masks )
	XSIZE 1- # A2 L. MOVEA,		( increment Count, 1+ pre inc )
L: 2csloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          	( For high and low )
   D1 D2 B. LSR,           	( move into position )
   D7 D3 B. LSL,           	( Bottom of character )
   D0 (A0)  B. AND,			( clear out area to write into ) 
   D2 (A0)+ B. OR, 			( Put it in the displayed page )
   D5 (A0)  B. AND, 			( clear out area to write into ) 
   D3 (A0) B. OR,  			( Put it in the displayed page ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
   D0 (A1)  B. AND,			( clear out area to write into ) 
   D2 (A1)+ B. OR, 			( Put it in the displayed page )
   D5 (A1)  B. AND, 			( clear out area to write into ) 
   D3 (A1) B. OR,  			( Put it in the displayed page ) 
	A2 A1 L. ADDA,				( increment Count, 1+ pre inc )
	D4 2csloop DBRA,   			( until done )
	nofil2block BRA,		  	( enter at end )
L: clr2block
   D0 (A0)+  B. AND, 			( clear out area to write into ) 
   D5 (A0)  B. AND, 			( clear out area to write into ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
   D0 (A1)+  B. AND, 			( clear out area to write into ) 
   D5 (A1)  B. AND, 			( clear out area to write into ) 
	A2 A1 L. ADDA,				( increment Count, 1+ pre inc )
L: nofil2block
	D6 clr2block DBRA,  	  	( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTORCHAR		
   A4 -(RP) L. MOVE,  			( push context on stack )
	putchar W. BSR,
L: orcsloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          	( For high and low )
   D1 D2 B. LSR,           	( move into position )
   D7 D3 B. LSL,           	( Bottom of character )
   D2 (A0)+ B. OR,				( Put it in the displayed page ) 
   D3 (A0)+ B. OR,				( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 orcsloop DBRA,  			( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTXORCHAR		( X Y char <-- TOS, XOR character writing )
   A4 -(RP) L. MOVE,  			( push context on stack )
	putchar W. BSR,
L: xorcsloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          	( For high and low )
   D1 D2 B. LSR,           	( move into position )
   D7 D3 B. LSL,           	( Bottom of character )
   D2 (A0)+ B. EOR, 			( Put it in the displayed page ) 
   D3 (A0)+ B. EOR, 			( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 xorcsloop DBRA,   		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

EAFB NOT .IF	( REMOVED FOR EAFB PROJECT )

PROC putbchar
	ACTIVETASK L. , A4 MOVEA, 	( get the char set base address )
   chset d(A4) A3 L. MOVEA, 	( Get the character set address )
   (A3)+ D5 W. MOVE,       	( Get character X size )
	(A3)+ D4 W. MOVE,			( get the Y count for charset ) 
   (A3)+ D6 W. MOVE,       	( Get block control )
	(SP)+ D2 L. MOVE,			( get y position )
	(SP)+ D1 L. MOVE,			( get x position )
	(SP)+ D3 L. MOVE,			( Get character )
	20 # D3 B. SUBI,			( Char - 31 )
   (A3)+ D3 W. MULU,			( Shift up for correct charcter, C * 20 )
	8 # D2 L. LSL,				( compute the screen address )
	1 # D2 L. LSL, 				( y * 40 * 8, )
   D1 D2 L. ADD, 				( compute screen address, discard low 3 bits )
	04 # D2 L. LSR,				( divide by 08 = # of bit positions )
   01 # D2 L. LSL,            	( Remove LSB )
	drawpage d(A4) A0 L. MOVEA,
	D2 A0 L. ADDA,				( get correct screen address )
	0F # D1 W. ANDI,			( mask rotation bits )
   10 # D7 MOVEQ,             	( Get right mask )
   D1 D7 W. SUB,              	(  F - xpos = right shift )  
	(A3)+ D5 W. MOVE,			( mask for writeover )
	D5 D0 W. MOVE,				( mask for writeover )
   D1 D0 W. LSR,              	( get left mask )
	D7 D5 W. LSL,				( get right mask )
	D3 A3 L. ADDA,				( get the address )
	RTS,
END-PROC


CODE PUTBCHAR		( CHAR X Y  <-- TOS )
   A4 -(RP) L. MOVE,  			( push context on stack )
	putbchar W. BSR,
	D5 L. NOT,					( inverse of drawing mask )
	D0 L. NOT,					( inverse of drawing mask )
L: bcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          	( For high and low )
   D1 D2 W. LSR,           	( move into position )
   D7 D3 W. LSL,           	( Bottom of character )
   D0 (A0)  W. AND, 			( clear out area to write into ) 
   D2 (A0)+ W. OR, 			( Put it in the displayed page )
   D5 (A0)  W. AND,			( clear out area to write into ) 
   D3 (A0)  W. OR,  			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
	D4 bcsloop DBRA,   			( until done )
	bnofilblock BRA,			( enter at end )
L: bcclrblock
   D0 (A0)+ W. AND, 			( clear out area to write into ) 
   D5 (A0) W. AND, 			( clear out area to write into ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
L: bnofilblock
	D6 bcclrblock DBRA,  		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE


CODE PUTBINVCHAR  ( inverse character drawing, clears background )
    A4 -(RP) L. MOVE,  		( push context on stack )
	putbchar W. BSR,
L:  bcsinvloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          	( For high and low )
   D1 D2 W. LSR,           	( move into position )
   D7 D3 W. LSL,           	( Bottom of character )
   D0 (A0)  W. OR,				( clear out area to write into ) 
   D2 (A0)+ W. EOR, 			( Put it in the displayed page )
   D5 (A0)  W. OR,				( clear out area to write into ) 
   D3 (A0) W. EOR,  			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
	D4 bcsinvloop DBRA,   		( until done )
	binofilblock BRA, 			( enter at end )
L: clriblock
   D0 (A0)+  W. OR, 			( clear out area to write into ) 
   D5 (A0)  W. OR, 			( clear out area to write into ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
L: binofilblock
	D6 clriblock DBRA, 			( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTBORCHAR		
   A4 -(RP) L. MOVE,  			( push context on stack )
	putbchar W. BSR,
L: orbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          	( For high and low )
   D1 D2 W. LSR,           	( move into position )
   D7 D3 W. LSL,           	( Bottom of character )
   D2 (A0)+ W. OR,				( Put it in the displayed page ) 
   D3 (A0)  W. OR,				( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
	D4 orbcsloop DBRA,  		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTBMASKCHAR
   A4 -(RP) L. MOVE,  			( push context on stack )
	putbchar W. BSR,
	maskpage d(A4) A2 L. MOVEA,	( get mask drawing address )
	D2 A2 L. ADDA,				( add screen base address )
L: andbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          	( For high and low )
   D1 D2 W. LSR,           	( move into position )
   D7 D3 W. LSL,           	( Bottom of character )
   (A2)+ D2 W. AND, 			( mask the display character ) 
   (A2) D3 W. AND, 			( mask the display character ) 
   D2 (A0)+ W. OR, 			( Put it in the displayed page ) 
   D3 (A0)  W. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
	XSIZE 2 - # A2 L. ADDA,		( increment Count, 1+ pre inc )
	D4 andbcsloop DBRA,   		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

CODE PUTB2CHAR
   A4 -(RP) L. MOVE,  			( push context on stack )
	putbchar W. BSR,
	altdrawpage d(A4) A1 L. MOVEA,	( get drawing address )
	D2 A1 L. ADDA,				( add screen base address )
L: maskbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          	( For high and low )
   D1 D2 W. LSR,           	( move into position )
   D7 D3 W. LSL,           	( Bottom of character )
   D2 (A1)+ W. OR, 			( Put it in the aux displayed page ) 
   D3 (A1)  W. OR, 			( Put it in the aux displayed page ) 
   D2 (A0)+ W. OR, 			( Put it in the displayed page ) 
   D3 (A0)  W. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
	XSIZE 2 - # A1 L. ADDA,		( increment Count, 1+ pre inc )
	D4 maskbcsloop DBRA,   		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE


CODE PUTBXORCHAR		( CHAR X Y <-- TOS, XOR character writing )
   A4 -(RP) L. MOVE,  			( push context on stack )
	putbchar W. BSR,
L: xorbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          	( For high and low )
   D1 D2 W. LSR,           	( move into position )
   D7 D3 W. LSL,           	( Bottom of character )
   D2 (A0)+ W. EOR, 			( Put it in the displayed page ) 
   D3 (A0)  W. EOR, 			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,		( increment Count, 1+ pre inc )
	D4 xorbcsloop DBRA,   		( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE

: PUT2BCHAR/SCROLL	( 2 CHAR DISPLAY, FOR 16 BIT WIDE CHARS, WITH SCROLL )
		DRAWPAGE @L >R
		3DUP
		DISPLAYPAGE @L DRAWPAGE !L 	( SET ALL ATTRIBS FOR THIS PAGE )
		PUTBCHAR 
		YCURS 2@
		PRINTCTRL @L				( SAVE PRINTCTRL )
		SCROLL-ENABLE PRINTCTRL BITCLR		( If true scrolling enabled  )
		CURSORNEXT
		PRINTCTRL !L 				( RESTORE PRINT CONTROL )
		YCURS !L XCURS !L 
		R> DRAWPAGE !L 	( RESTORE DRAWING PAGE )
		PUTBCHAR 
;
.THEN		( END OF EAFB EXCLUSION )

EXTENSIONS .IF
( PUTCHAR - PUT CHARACTER OF SELECTED SET AT X Y POSITION )
( PREP AND COMPUTE ADDRESSES FOR CHARACTER HANDLER )
PROC putchar1
	(SP)+ D2 L. MOVE,			( get y position )
	(SP)+ D1 L. MOVE,			( get x position )
	ACTIVETASK L. , A4 MOVEA,	( get the char set base address )
	drawpage d(A4) A0 L. MOVEA,	( get drawing address )
	chset d(A4) A3 L. MOVEA,   	( Get the character set address )
   (A3)+ D5 W. MOVE,          	( Get character X size )
	(A3)+ D4 W. MOVE,		   	( get the Y count for charset )
   (A3)+ D6 W. MOVE,          	( get block count )
	(SP)+ D3 L. MOVE,		   	( Get character )
	20 # D3 B. SUBI,		   	( Char - 31 )
   (A3)+ D3 W. MULU, 		   	( Shift up for correct charcter, C * size )

	8 # D2 L. LSL,			   	( compute the BIT screen address )
	D2 D2 L. ADD, 			   	( y * 40 * 8, )
	D1 D2 L. ADD, 			   	( compute screen address, discard low 3 bits )
	03 # D2 L. LSR,			   	( divide by 8 = # of bit positions )
	0FFFFFE # D2 L. ANDI,  		( Mask lower bit )
	D2 A0 L. ADDA,			   	( get correct screen address )
	D1 B. NOT,					( complement shift count )
	01F # D1 W. ANDI,		   	( mask rotation bits )
	D5 D1 W. SUB,				( sub out character size )
	(A3)+ D0 W. MOVE,		   	( mask for writeover )
   D1 D0 L. LSL,               ( get mask )
	D3 A3 L. ADDA,			   	( get the address )
	RTS,					   	( DONE )
END-PROC

CODE PUTCHAR1		( CHAR X Y <-- TOS )
   A4 -(RP) L. MOVE,  			( push IP on stack )
	putchar1 BSR,
	XSIZE # A2 L. MOVEA,		( Y line increment )
L: csloop1
	D2 CLR,
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D1 D2 L. LSL,           	( move into position )
   (A0) D5 L. MOVE,			( GET PIXEL AREA )
	D0 L. NOT,					( INVERT MASK )
	D0 D5 L. AND,				( MASK )
	D0 L. NOT,
	D2 D5 L. OR,				( PUT CHARACTER IN HOLE )
   D5 (A0) L. MOVE,			( SAVE PIXEL AREA )
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
	D4 csloop1 DBRA,   			( until done )
	D0 L. NOT,
	nofilblock1 BRA,				( enter at end )
L: clrblock1
   D0 (A0)  L. AND, 			( clear out area to write into ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
L: nofilblock1
	D6 clrblock1 DBRA,  			( until done )
	(RP)+ A4 L. MOVEA, 			( restore )
	NEXT, 
END-CODE
.THEN

EXTENSIONS .IF
: CHRTOADR						( XSIZE, YSIZE, COUNT CHARADR <- TOS )
	>R CHSET @L >R
	R@ UW@						( x size )
	R@ 2+ UW@					( y size )
	R@ 6 + UW@					( X count )
	R> R> 41 - 2PICK *	+  		( get the character, compute address )
;
.THEN

HEX

: ARC 			( XSIZE, YSIZE, XCEN, YCEN, ABEG, AEND )
	LASTY ON
	2DUP  > IF SWAP THEN 1+
	OVER		( STARTING POSITION )
	BEGIN
		( XS ,YS, X0, Y0, START, END, CNT )
		DUP B4 + SIN 7 PICK 7FFF */ 5 PICK +	( X AXIS )
		OVER B4 + COS 7 PICK 7FFF */ 5 PICK +	( Y AXIS )
		DRAWTO 
		2DUP -
		5 < IF
			1+
		ELSE
			5+
		THEN
	2DUP =
	UNTIL
		DUP B4 + SIN 7 PICK 7FFF */ 5 PICK +	( X AXIS )
		OVER B4 + COS 7 PICK 7FFF */ 5 PICK +	( Y AXIS )
		DRAWTO 
	7 NDROP
;

EXTENSIONS .IF
: PUTBIGC	   ( CHAR, X,Y - ZOOM IN ON A BITMAP CHARACTER )
	YCURS !L 	XCURS !L 
   20 -  ( CALCULATE OFFSET FROM SPACE - X,Y,C )
   CHSET @ 6+ W@ * CHSET @ + 10+ ( GET INTO CHARACTER SET )
   CHSET @ 6+ W@ 0			( PTR )
       DO  ( SCAN LOOP )
       DUP I +  ( GET CHARACTER BITMAP POINTER )
       CHSET @ W@ 
			0 	( X,Y,PTR,CHAR-SCAN-LINE-ADDR )
           DO ( BITMAP LOOP )
           I OVER BITTEST           
           IF
             FILLPAT @ ELSE AREAPAT  
           THEN
             XSCALE @ I * XCURS @ + 
             YSCALE @ J * YCURS @ +
             OVER XSCALE @ + OVER YSCALE @ +
             RECTMODE PERFORM
          LOOP
       DROP
   LOOP
   DROP
;

.THEN
	




