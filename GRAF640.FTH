( Graphics and character bitmap routines for the emerald display, 640 * 400 )
( Copyright, Industrial Control Resources, 1989 By JD )
( algorithm derived from )
( PRINCIPALS OF INTERACTIVE COMPUTER GRAPHICS )
( Neuman and Sproull, Mc Graw Hill and )
( FUNDMENTALS OF INTERACTIVE COMPUTER GRAPHICS )
( Foley and VanDam, A/Westly )

( BIG FAT WARNING!!! all of these routines with exception of the seedfill )
( and polygons are coded for reentrancy, Don't use global variables )
( if you plan on modifying these routines. Local variable space is defined )
( in the module TASK68KP.FTH and is local for each task, If you really )
( need structures or variables, use the local area or the heap space )

HEX

( bitmapped character driver routine )

50 	CONSTANT XSIZE			( screen x size in bytes )
280 	CONSTANT XPIXSIZE		( screen x size in pixels )
190 	CONSTANT YPIXSIZE		( screen y size )
1 		CONSTANT NPAGES 		( 0-3 PAGES OR # PAGES - 1 ) 
VARIABLE DISPLAYPAGE 			( selects page to display to, phys addr )
VARIABLE ACTIVEPAGE   			( active page )
VARIABLE CURSORFLAG 			( cursor up / down flag )
VARIABLE CURSORMODE 			( vector to cursor drawing routine )
VARIABLE CSPEED      			( cursor speed, blinking )                  

( access flags for printctrl )

3 EQU SCROLL-ENABLE			( If true scrolling enabled  )
4 EQU CR=CRLF	   				( If true cr = crlf )
5 EQU CR-ENABLE				( If false cr = disabled )
6 EQU LF-ENABLE				( if false lf = disabled )
7 EQU CLEAR-ON-HOME			( if true = clear on home else home )

XPIXSIZE YPIXSIZE * 8 / EQU PAGESIZE	( # BYTES A PAGE OCCUPIES ) 

PROC plotprep
	7 # D0 LSL,
	D0 D2 L. MOVE,				( save n * 80 )
	2 # D0 LSL, 				( y * 200h )
	D2 D0 L. ADD,				( D0 = Y * 280 )
	D1 D0 L. ADD, 				( compute screen address, discard low 3 bits )
	03 # D0 L. LSR,				( divide by 08 = # of bit positions )
 	ACTIVETASK # A0 L. MOVEA,	( get drawpage address )
	(A0) A0 L. MOVEA,
	drawpage d(A0) A0 L. MOVEA,
	D1 B. NOT,					( Complement bit address )
	RTS,


CODE PLOT1		( X Y <-- TOS )
	checkxy BSR,				( check if valid )
	noplot1 BNE,				( off screen )
	plotprep BSR,				( calc position )
   D1 0 d(A0, D0) BSET,		( Put it in the displayed page ) 
L:	noplot1
NEXT, END-CODE

CODE PLOT0		( X Y <-- TOS )
	checkxy BSR,				( check if valid )
	noplot0 BNE,				( off screen )
	plotprep BSR,				( calc position )
   D1 0 d(A0, D0) BCLR,		( Put it in the displayed page ) 
L:	noplot0
NEXT, END-CODE

CODE XORPLOT	( X Y <-- TOS )
	checkxy BSR,				( check if valid )
	noplotx BNE,				( off screen )
	plotprep BSR,				( calc position )
   D1 0 d(A0, D0) BCHG,		( Put it in the displayed page ) 
L:	noplotx
NEXT, END-CODE

CODE RPIXEL	( X Y <-- TOS, PIXEL-1/0 <-- TOS )
	checkxy BSR,				( check if valid )
	norpix BNE,					( outside of screen )
	plotprep W. BSR,			( calc position )
	-(SP) L. CLR,				( zero bit flag )
   D1 0 d(A0, D0) BTST,		( get the pixel from draw page page ) 
	bitclr BEQ,					( Bit cleared )
	1 # (SP) L. MOVE,			( set bit flag )
L: bitclr
NEXT, 
L:	norpix
	-(SP) L. CLR,				( zero bit flag )
NEXT, 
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

: PLOT
	PLOTMODE PERFORM 
;	

: SETLASTXY
	LASTY ! LASTX !
;

: DRAW1	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	DRAWPREP
( Stack = X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	DRAWON
	0F NDROP	( Clean up the stack )
;

: DRAW0	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	DRAWPREP
( Stack = X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	DRAWOFF
	0F NDROP	( Clean up the stack )
;

: DRAWTHRU	( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	DRAWPREP
( Stack = X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	DRAWTHRU2
	0F NDROP	( Clean up the stack )
;

: XORDRAW  ( x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	DRAWPREP
( Stack = X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	XDRAW
	0F NDROP	( Clean up the stack )
;

: DRAWTO	( x1,y1 <-- TOS This sets it up to call DRAW )
	LASTY @ -1 = IF
		SETLASTXY
	ELSE
		>R >R LASTX @L LASTY @L R> R@ OVER >R
		DRAW
		['] XORDRAW DRAWMODE @L =
		IF
			LASTX @L LASTY @L XORPLOT
		THEN
		R> R> LASTY !L LASTX !L 
	THEN
;


: DRAW 
		DRAWMODE PERFORM  	( do drawing operation selected )
;

: PATDRAW	( pattern, x2,y2 x1,y1 <-- TOS This sets it up to call FASTDRAW )
	DRAWPREP
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	PDRAW
	0F NDROP	( Clean up the stack, leaves the pattern for line following )
;

: XORPATDRAW	( pattern, x2,y2 x1,y1 <-- TOS This sets up to call FASTDRAW )
	DRAWPREP
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	XPDRAW
	0F NDROP	( Clean up the stack, leaves the pattern for line following )
;

: XYMINMAX	( CORRECT X AND Y FOR RECTANGLES )
	3 PICK 2 PICK > IF 3 1 PSWAP THEN	( IF XL > XH SWAP X AND X )
	2 PICK 1 PICK > IF 2 0 PSWAP THEN	( IF YL > YH SWAP Y AND Y )
;

: FILLSCAN	( PAT,X1,X2,Y1 <-TOS, Fill a scan line with pattern )
	SCANPREP
	scanfill
;

: LIMXYXY	 ( LIMIT YX PAIRS FOR RECTANGLE / POLYGONS )
	LIMITXY >R >R LIMITXY R> R>
;


( CHECK XY FOR MAX AND MIN ALLOWABLE VALUES )
CODE LIMITXY 
	(SP)+ D0 L. MOVE,	  		( get y and x for check )
	(SP) D1 L. MOVE,			
  
	D0 L. TST,					( check y for low out of bounds )
	noclpyl B. BGE,				( ok for lower limit )
	D0 L. CLR,					( set to min low limit )
L: noclpyl

	D1 L. TST,					( check x for low out of bounds )
	noclpxl B. BGE,				( ok for lower limit )
	D1 L. CLR,					( set to min low limit )
L: noclpxl

	YPIXSIZE # D0 L. CMP,		( check y for high out of bounds )
	noclpyh B. BLT,				( ok for  high limit )
	YPIXSIZE 1- # D0 L. MOVE,	( set to max high limit )
L: noclpyh

	XPIXSIZE # D1 L. CMP,		( check x for high out of bounds )
	noclpxh B. BLT,				( ok for high limit )
	XPIXSIZE 1- # D1 L. MOVE, 	( set to max high limit )
L: noclpxh
	D1 (SP) L. MOVE,	  		( save y and x for check )
	D0 -(SP) L. MOVE,			
	NEXT,
	END-CODE



( FORMAT Optional line pattern, X1, Y1, X2, Y2 <-- TOS )
: DRAWPREP  ( compute proper drawing commands )
	2DUP			( x=x1, y=y1, start of line )
	5 PICK 4 PICK -	( w=x2-x1, width domain of line )
	5 PICK 4 PICK - ( h=y2-y1, height domain of line )
	( determine drawing direction )
	OVER 0 < IF SWAP NEGATE SWAP -1 ELSE 1 THEN
	OVER 0 < IF SWAP NEGATE SWAP -1 ELSE 1 THEN
	( Determine major axis )
	3 PICK 3 PICK 
		< IF 2 3 PSWAP	( SWAP Height and width )
			0 1 PICK	( Set major axis )
		ELSE
			1 PICK 0
		THEN
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN <-- TOS )
	4 PICK 2*		( NDINC = h * 2 )
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC <-- TOS )
	DUP 7 PICK -	( D = NDINC - W )	
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D <-- TOS )
	DUP 8 PICK -	( DINC = D - W )
( On exit the stack is thus : )
( Stack = opt pat, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
;

( bresenhams #2, forth setup / machine code draw )

( calculate the error deltas for the drawing routime )

PROC  deltacalc
	ACTIVETASK # A1 L. MOVEA,		( get drawpage address )
	(A1) A1 L. MOVEA,
	drawpage d(A1) A0 L. MOVEA,

	PAGESIZE # A1 L. MOVEA,				( get size of page for clipping )	

	02 WSIZE * d(SP) D1 L. MOVE,		( D = D + NDINC )
	00 WSIZE * d(SP) D2 L. MOVE,		( D = D + DINC )

	03 WSIZE * d(SP) D5 L. MOVE,		( DYN*512+DXN )
	7 # D5 LSL,
	D5 D4 L. MOVE,						( save n * 80 )
	2 # D5 LSL, 						( y * 200h )
	D4 D5 L. ADD,						( D0 = Y * 280 )
	04 WSIZE * d(SP) D5 L. ADD,			( X = X + DXN ) 

	05 WSIZE * d(SP) D6 L. MOVE,		( DYD*512+DXD )
	7 # D6 LSL,
	D6 D4 L. MOVE,						( save n * 80 )
	2 # D6 LSL, 						( y * 200h )
	D4 D6 L. ADD,						( D0 = Y * 280 )
	06 WSIZE * d(SP) D6 L. ADD,			( X = X + DXD ) 

	09 WSIZE * d(SP) D0 L. MOVE,		( get y position )
	7 # D0 LSL,
	D0 D4 L. MOVE,						( save n * 80 )
	2 # D0 LSL, 						( y * 200h )
	D4 D0 L. ADD,						( D0 = Y * 280 )
	0A WSIZE * d(SP) D0 L. ADD,			( get x position, inside pixel )

	08 WSIZE * d(SP) D3 L. MOVE,		( Get the increment )
	01 WSIZE * d(SP) D4 L. MOVE,		( Get Displacement )
	RTS,
END-PROC


CODE DRAWON

    M< A0-A1/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	deltacalc W. BSR,
L:	drawloop					( this is the drawing loop for lines )
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	nodrawon BMI,				( off screen ? )
	A1 D7 L. CMP,				( check if off screen )
	nodrawon BGE,				( off screen ? )
	D0 B. NOT,
   D0 0 d(A0, D7) BSET,		( Put it in the displayed page ) 
	D0 B. NOT,
L: nodrawon	
	D4 W. TST,					( D < 0 ?? )
	stepdiag BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	nextstep BRA,
L:	stepdiag					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstep
	D3 drawloop DBRA,
    (RP)+ M< A0-A1/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
NEXT, END-CODE


CODE DRAWOFF

    M< A0-A1/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	deltacalc W. BSR,
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
L:	drawloop0					( this is the drawing loop for lines )
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	nodrawoff BMI,				( off screen ? )
	A1 D7 L. CMP,				( check if off screen )
	nodrawoff BGE,				( off screen ? )
	D0 B. NOT,
    D0 0 d(A0, D7) BCLR,	( Put it in the displayed page ) 
	D0 B. NOT,
L: nodrawoff	
	D4 W. TST,					( D < 0 ?? )
	stepdiag0 BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	nextstep0 BRA,
L:	stepdiag0					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstep0
	D3 drawloop0 DBRA,
    (RP)+ M< A0-A1/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
NEXT, END-CODE

CODE DRAWTHRU2	( DRAW THRU TO TWO PLANES )

    M< A0-A1/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	deltacalc W. BSR,
	altdrawpage d(A1) A1 L. MOVEA,		
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
L:	drawloop2					( this is the drawing loop for lines )
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	nodrawt2 BMI,				( off screen ? )
	A1 D7 L. CMP,				( check if off screen )
	nodrawt2 BGE,				( off screen ? )
	D0 B. NOT,
    D0 0 d(A0, D7) BSET,	( Put it in the displayed page ) 
    D0 0 d(A1, D7) BSET,	( Put it in the alternate page ) 
	D0 B. NOT,
L: nodrawt2	
	D4 W. TST,					( D < 0 ?? )
	stepdiag2 BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	nextstep2 BRA,
L:	stepdiag2					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstep2
	D3 drawloop2 DBRA,
    (RP)+ M< A0-A1/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
NEXT, END-CODE



CODE XDRAW
    M< A0-A1/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	deltacalc W. BSR,
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
L:	drawloopx					( this is the drawing loop for lines )
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	nodrawx BMI,				( off screen ? )
	A1 D7 L. CMP,				( check if off screen )
	nodrawx BGE,				( off screen ? )
	D0 B. NOT,
    D0 0 d(A0, D7) BCHG,		( Put it in the displayed page ) 
	D0 B. NOT,
L: nodrawx	
	D4 W. TST,					( D < 0 ?? )
	stepdiagx BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	nextstepx BRA,
L:	stepdiagx					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstepx
	D3 drawloopx DBRA,
    (RP)+ M< A0-A1/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
NEXT, END-CODE


CODE PDRAW
   M< A0-A2/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	deltacalc W. BSR,
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
	0F WSIZE * d(SP) A2 L. MOVEA,	( get pattern )
L:	drawloopp					( this is the drawing loop for lines )
	D7 A2 EXG,
	1 # D7 L. ROL,				( rotate pattern )
	D7 A2 EXG,
	nopatdraw BCC,
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	nopatdraw BMI,				( off screen ? )
	A1 D7 L. CMP,				( check if off screen )
	nopatdraw BGE,				( off screen ? )
	D0 B. NOT,
   D0 0 d(A0, D7) BSET,		( Put it in the displayed page ) 
	D0 B. NOT,
L:	nopatdraw
	D4 W. TST,					( D < 0 ?? )
	stepdiagp BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	nextstepp BRA,
L:	stepdiagp					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstepp
	D3 drawloopp DBRA,
	A2 0F WSIZE * d(SP) MOVE,	( save pattern )
    (RP)+ M< A0-A2/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
NEXT, END-CODE



CODE XPDRAW
    M< A0-A2/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	deltacalc W. BSR,
	0F WSIZE * d(SP) A2 L. MOVEA,	( get pattern )
( Stack = pattern, X2 Y2 X1 Y1 X Y W H DXD DYD DXN DYN NDINC D DINC <-- TOS )
L:	drawloopxp					( this is the drawing loop for lines )
	D7 A2 EXG,
	1 # D7 L. ROL,				( rotate pattern )
	D7 A2 EXG,
	noxpatdraw BCC,
	D0 D7 L. MOVE,				( get position )
	03 # D7 L. ASR,				( divide by 08 = # of bit positions )
	noxpatdraw BMI,				( off screen ? )
	A1 D7 L. CMP,				( check if off screen )
	noxpatdraw BGE,				( off screen ? )
	D0 B. NOT,
    D0 0 d(A0, D7) BCHG,		( Put it in the displayed page ) 
	D0 B. NOT,
L: noxpatdraw					( don't do pattern entry )
	D4 W. TST,					( D < 0 ?? )
	stepdiagxp BPL,				( Step NON diagonal )
	D5 D0 L. ADD,				( POS = Y+X+ DYN )
	D1 D4 L. ADD,				( D = D + NDINC )
	nextstepxp BRA,
L:	stepdiagxp					( stepping diag )
	D6 D0 L. ADD,				( POS = Y+X + DXD ) 
	D2 D4 L. ADD,				( D = D + DINC )
L:	nextstepxp
	D3 drawloopxp DBRA,
	A2 0F WSIZE * d(SP) MOVE,	( save pattern )
    (RP)+ M< A0-A2/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
NEXT, END-CODE


HEX

( RECTPREP, Calculates size, edge masks, control vals for rect, scroll )

: RECTPREP	( checks edges and applies scaling and offsets )
	( AUXLONG, x1,y1,x2,y2 <-- TOS )
   LIMXYXY	
	rectprep
;

( RECTPREP, Calculates size, edge masks, control vals for rect, scroll )

: rectprep	
	( AUXLONG, x1,y1,x2,y2 <-- TOS )
   XYMINMAX
	3 PICK 8/ 1+ 3 PICK 
		80* 
	+ DRAWPAGE @L + 	( Main Address )
	( Pat, x1,y1,x2,y2,mainadd <-- TOS )
	4 PICK 8/ 4 PICK 
		80* 
	+ DRAWPAGE @L +			( Floored left mask line )
	( Pat, x1,y1,x2,y2,mainadd,maskAl <-- TOS )
	3 PICK 8/ 5 PICK 
		80* 
	+ DRAWPAGE @L + 	( Ceiling Right mask line )
	( Pat, x1,y1,x2,y2,mainadd,maskAl,maskAr <-- TOS )
	6 PICK LEFTMASK
	5 PICK RIGHTMASK
	( Pat, x1,y1,x2,y2,mainadd,maskAl,maskAr,Lmask,Rmask <-- TOS )
	5 PICK 8 PICK - 		( Y line count )
	( Pat, x1,y1,x2,y2,mainadd,maskAl,maskAr,Lmask,Rmask,ycnt <-- TOS )
	7 PICK 8/ 0A PICK 8/ ( X byte count )
	 - ( XMAX - XMIN, With boundry correction )

	( Pat, x1,y1,x2,y2,mainadd,maskAl,maskAr,Lmask,Rmask,ycnt,xcnt <-- TOS )
;

HEX
CODE FASTFILL
    M< A0-A6/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	6 WSIZE * d(SP) A0 L. MOVEA,		( Main address )
	5 WSIZE * d(SP) A1 L. MOVEA,		( Left mask line ) 
	4 WSIZE * d(SP) A2 L. MOVEA,		( Right mask address )
	0B WSIZE * d(SP) A3 L. MOVEA,		( Pattern base address )
	3 WSIZE * d(SP) D3 L. MOVE,			( Left mask byte ) 
	2 WSIZE * d(SP) D4 L. MOVE,			( Right mask byte )
	1 WSIZE * d(SP) D5 L. MOVE,	  		( Y line count, Dec down )
	09 WSIZE * d(SP) D7 L. MOVE,  		( Pattern offset  )
	07 # D7 W. ANDI, 					( setup pattern offset register )
	XSIZE # A4 L. MOVEA,				( constant for X screen size inc )
	A4 A5 L. MOVEA,	
	(SP) A5 L. SUBA,					( X INC = XSIZE - NPIX )
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	littlefastfill W. BEQ,				( little, doit )
	A0 A2 L. CMPA,						( check if medimum rect on border )
	medfastfill W. BEQ,					( medimum, doit )
	8 WSIZE * d(SP) D0 L. MOVE,			( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  		( check for boundry condition )
	D1 B. NOT,							( negate a position )
	D0 D1 B. AND,						( Mask together )
	0F # D1 B. ANDI,					( And the masks )
	0F # D1 B. CMPI,   					( check if == )
	borderfastfill W. BEQ, 				( if on a boundry, fill fast else )
	D3 D2 B. MOVE,						( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,						( one less then actual )
L:	yscanloop							( start at top )
	0 d(A3, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D2 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	0 d(A3, D7) D1 B. MOVE,				( get the pattern )
	(SP) D0 L. MOVE,					( X count )
L:	xscanloop						  
	D1 (A0)+ B. MOVE,					( Write to bitmap )
	D0 xscanloop DBRA,					( More to draw )

	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A5 A0 L. ADDA,						( Next scan line, Mid )
	A4 A1 L. ADDA,						( Next scan line, right )
	1 # D7 B. ADDQ,						( Inc the pattern pointer )
	07 # D7 B. ANDI,					( Mask for wrap around )
	D5 yscanloop  DBRA,					( Another line )
L:	ffilexit 
	(RP)+ M< A0-A6/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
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

CODE MASKFASTFILL
    M< A0-A6/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	6 WSIZE * d(SP) A0 L. MOVEA,		( Main address )
	5 WSIZE * d(SP) A1 L. MOVEA,		( Left mask line ) 
	4 WSIZE * d(SP) A2 L. MOVEA,		( Right mask address )
	ACTIVETASK # A3 L. MOVEA,			( GET MASK PAGE )
	(A3) A3 L. MOVEA,				
	maskpage d(A3) D7 L. MOVE,
	drawpage d(A3) D7 L. SUB,			( compute mask page )
	3 WSIZE * d(SP) D3 L. MOVE,			( Left mask byte ) 
	2 WSIZE * d(SP) D4 L. MOVE,			( Right mask byte )
	1 WSIZE * d(SP) D5 L. MOVE,	  		( Y line count, Dec down )
	XSIZE # A4 L. MOVEA,				( constant for X screen size inc )
	A4 A5 L. MOVEA,	
	(SP) A5 L. SUBA,					( X INC = XSIZE - NPIX )
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	littlefastmfill W. BEQ,				( little, doit )
	A0 A2 L. CMPA,						( check if medimum rect on border )
	medfastmfill W. BEQ,				( medimum, doit )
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

L: littlefastmfill						( for 1 byte rect on x )
	D4 D3 B. AND,						( combine the masks )
	D3 D6 B. MOVE,						( setup complement mask )
	D6 B. NOT,
L: lyscanloopm
	0 d(A1, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXNNNXX )
	D6 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	A4 A1 L. ADDA,						( Next scan line, Mid )
	D5 lyscanloopm  DBRA, 				( Another line )
	ffilexitm B. BRA,

L: medfastmfill						( medimum fast fill )
	D3 D0 B. MOVE,						( setup the complement masks )
	D0 B. NOT,
	D4 D2 B. MOVE,
	D2 B. NOT,
L:	myscanloopm							( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D0 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	0 d(A2, D7) D1 B. MOVE,				( get the pattern )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D2 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A4 A1 L. ADDA,						( Next scan line, left )
	D5 myscanloopm  DBRA,   			( Another line )
	ffilexitm B. BRA,	   				( Exit )

L: borderfastmfill
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,					( X count )
	1 # D2 W. ASR,						( COUNT / 2 )
L: yscanloopfilm
	D2 D0 W. MOVE, 						( X count )
L:	xscanloopfilm						  
	0 d(A1, D7) D1 W. MOVE,				( get the pattern )
	D1 (A1)+ W. MOVE,		   			( move pattern to bitmap )
	D0 xscanloopfilm DBRA, 				( More to draw )
	A5 A1 L. ADDA,						( Next scan line, Mid )
	D5 yscanloopfilm DBRA,  			( Another line )
	ffilexitm B. BRA,					( Exit )
END-CODE

CODE XMASKFASTFILL
    M< A0-A6/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	6 WSIZE * d(SP) A0 L. MOVEA,		( Main address )
	5 WSIZE * d(SP) A1 L. MOVEA,		( Left mask line ) 
	4 WSIZE * d(SP) A2 L. MOVEA,		( Right mask address )
	ACTIVETASK # A3 L. MOVEA,			( GET MASK PAGE )
	(A3) A3 L. MOVEA,				
	maskpage d(A3) D7 L. MOVE,
	drawpage d(A3) D7 L. SUB,		( compute mask page )
	3 WSIZE * d(SP) D3 L. MOVE,			( Left mask byte ) 
	2 WSIZE * d(SP) D4 L. MOVE,			( Right mask byte )
	1 WSIZE * d(SP) D5 L. MOVE,			( Y line count, Dec down )
	XSIZE # A4 L. MOVEA,				( constant for X screen size inc )
	A4 A5 L. MOVEA,	
	(SP) A5 L. SUBA,					( X INC = XSIZE - NPIX )
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	littlefastxmfill W. BEQ,			( little, doit )
	A0 A2 L. CMPA,						( check if medimum rect on border )
	medfastxmfill W. BEQ,				( medimum, doit )
	8 WSIZE * d(SP) D0 L. MOVE,			( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  		( check for boundry condition )
	D1 B. NOT,							( negate a position )
	D0 D1 B. AND,						( Mask together )
	0F # D1 B. ANDI,					( And the masks )
	0F # D1 B. CMPI,   					( check if == )
	borderfastxmfill W. BEQ, 			( if on a boundry, fill fast else )
	D3 D2 B. MOVE,						( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,						( one less then actual )
L:	yscanloopxm							( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D2 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. EOR,						( Back on the screen )
	(SP) D0 L. MOVE,					( X count )
L:	xscanloopxm						  
	0 d(A0, D7) D1 B. MOVE,				( get the pattern )
	D1 (A0)+ B. EOR,					( Write to bitmap )
	D0 xscanloopxm DBRA,				( More to draw )
	0 d(A2, D7) D1 B. MOVE,				( get the pattern )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. EOR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A5 A0 L. ADDA,						( Next scan line, Mid )
	A4 A1 L. ADDA,						( Next scan line, right )
	D5 yscanloopxm  DBRA,				( Another line )
L:	ffilexitxm 
	(RP)+ M< A0-A6/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
	NEXT, 

L: littlefastxmfill					( for 1 byte rect on x )
	D4 D3 B. AND,						( combine the masks )
	D3 D6 B. MOVE,						( setup complement mask )
	D6 B. NOT,
L: lyscanloopxm
	0 d(A1, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXNNNXX )
	D6 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. EOR,						( Back on the screen )
	A4 A1 L. ADDA,						( Next scan line, Mid )
	D5 lyscanloopxm  DBRA, 				( Another line )
	ffilexitxm B. BRA,

L: medfastxmfill						( medimum fast fill )
	D3 D0 B. MOVE,						( setup the complement masks )
	D0 B. NOT,
	D4 D2 B. MOVE,
	D2 B. NOT,
L:	myscanloopxm						( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D0 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. EOR,						( Back on the screen )
	0 d(A2, D7) D1 B. MOVE,				( get the pattern )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D2 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. EOR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A4 A1 L. ADDA,						( Next scan line, left )
	D5 myscanloopxm  DBRA,   			( Another line )
	ffilexitxm B. BRA,	   	( Exit )

L: borderfastxmfill
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,					( X count )
	1 # D2 W. ASR,						( COUNT / 2 )
L: yscanloopfilxm
	D2 D0 W. MOVE, 						( X count )
L:	xscanloopfilxm						  
	0 d(A1, D7) D1 W. MOVE,				( get the pattern )
	D1 (A1)+ W. EOR,		   			( move pattern to bitmap )
	D0 xscanloopfilxm DBRA, 			( More to draw )
	A5 A1 L. ADDA,						( Next scan line, Mid )
	D5 yscanloopfilxm DBRA,  			( Another line )
	ffilexitxm B. BRA,					( Exit )
END-CODE

CODE XORFASTFILL
    M< A0-A6/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	6 WSIZE * d(SP) A0 L. MOVEA,		( Main address )
	5 WSIZE * d(SP) A1 L. MOVEA,		( Left mask line ) 
	4 WSIZE * d(SP) A2 L. MOVEA,		( Right mask address )
	0B WSIZE * d(SP) A3 L. MOVEA,		( Pattern base address )
	3 WSIZE * d(SP) D3 L. MOVE,			( Left mask byte ) 
	2 WSIZE * d(SP) D4 L. MOVE,			( Right mask byte )
	1 WSIZE * d(SP) D5 L. MOVE,	  		( Y line count, Dec down )
	09 WSIZE * d(SP) D7 L. MOVE,  		( Pattern offset, LOCKED TO Y AXIS  )
	07 # D7 W. ANDI, 					( setup pattern offset register )
	XSIZE # A4 L. MOVEA,				( constant for X screen size inc )
	A4 A5 L. MOVEA,						
	(SP) A5 L. SUBA,					( X INC = XSIZE - NPIX )
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	xlittlefastfill W. BEQ,				( little, doit )
	A0 A2 L. CMPA,						( check if medimum rect on border )
	xmedfastfill W. BEQ,				( medimum, doit )
	8 WSIZE * d(SP) D0 L. MOVE,			( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  		( check for boundry condition )
	D1 B. NOT,							( negate a position )
	D0 D1 B. AND,						( Mask together )
	0F # D1 B. ANDI,					( And the masks )
	0F # D1 B. CMPI,   					( check if == )
	xborderfastfill W. BEQ,  			( if on a boundry, fill fast else )
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,						( one less then actual )
L:	xyscanloop							( start at top )
	0 d(A3, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D1 (A1) B. EOR,						( Back on the screen )
	0 d(A3, D7) D1 B. MOVE,				( get the pattern )
	(SP) D0 L. MOVE,					( X count )
L:	xxscanloop						  
	D1 (A0)+ B. EOR,					( Write to bitmap )
	D0 xxscanloop DBRA,					( More to draw )

	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D1 (A2) B. EOR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A5 A0 L. ADDA,						( Next scan line, Mid )
	A4 A1 L. ADDA,						( Next scan line, right )
	1 # D7 B. ADDQ,						( Inc the pattern pointer )
	07 # D7 B. ANDI,					( Mask for wrap around )
	D5 xyscanloop  DBRA,				( Another line )
L:	xffilexit 
	(RP)+ M< A0-A6/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
	NEXT, 

L: xlittlefastfill						( for 1 byte rect on x )
	D4 D3 B. AND,						( combine the masks )
L: xlyscanloop
	0 d(A3, D7) D1 B. MOVE,				( get the pattern )
	D3 D1 B. AND,						( Mask -> XXXNNNXX )
	D1 (A1) B. EOR,						( Back on the screen )
	A4 A1 L. ADDA,						( Next scan line, Mid )
	1 # D7 B. ADDQ,						( Inc the pattern pointer )
	07 # D7 B. ANDI,					( Mask for wrap around )
	D5 xlyscanloop  DBRA, 				( Another line )
	xffilexit B. BRA,

L: xmedfastfill						( medimum fast fill )
L:	xmyscanloop							( start at top )
	0 d(A3, D7) D6 B. MOVE,				( get the pattern )
	D6 D1 B. MOVE,						( get pattern )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D1 (A1) B. EOR,						( Back on the screen )
	D6 D1 B. MOVE,						( get pattern )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D1 (A2) B. EOR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scan line, right )
	A4 A1 L. ADDA,						( Next scan line, right )
	1 # D7 B. ADDQ,						( Inc the pattern pointer )
	07 # D7 B. ANDI,					( Mask for wrap around )
	D5 xmyscanloop  DBRA,				( Another line )
	xffilexit B. BRA,					( Exit )

L: xborderfastfill
	(SP) D2 L. MOVE,					( X count )
	1 # D2 W. ASR,						( COUNT / 2 )
	1 # A5 L. SUBQ,
L: xyscanloopfil
	0 d(A3, D7) D1 B. MOVE,				( get the pattern )
	D1 D0 B. MOVE,						( save pattern )
	8 # D1 W. LSL, 						( shift )
	D0 D1 B. OR,
	D2 D0 L. MOVE, 						( X count )
L:	xxscanloopfil						  
	D1 (A1)+ W. EOR,		   			( move pattern to bitmap )
	D0 xxscanloopfil DBRA, 				( More to draw )
	A5 A1 L. ADDA,						( Next scan line, Mid )
	1 # D7 B. ADDQ,						( Inc the pattern pointer )
	07 # D7 B. ANDI,					( Mask for wrap around )
	D5 xyscanloopfil DBRA,  			( Another line )
	xffilexit B. BRA,					( Exit )
END-CODE


CODE scrollup
	M< A0-A6/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	6 WSIZE * d(SP) A0 L. MOVEA,		( Main address )
	5 WSIZE * d(SP) A1 L. MOVEA,		( Left mask line ) 
	4 WSIZE * d(SP) A2 L. MOVEA,		( Right mask address )
	0B WSIZE * d(SP) D7 L. MOVE,		( screen offset )
	3 WSIZE * d(SP) D3 L. MOVE,			( Left mask byte ) 
	2 WSIZE * d(SP) D4 L. MOVE,			( Right mask byte )
	1 WSIZE * d(SP) D5 L. MOVE,			( Y line count, Dec down )
	XSIZE # A4 L. MOVEA,				( constant for X screen size inc )
	A4 A5 L. MOVEA,	
	(SP) A5 L. SUBA,					( X INC = XSIZE - NPIX )
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	littlefastscroll W. BEQ,			( little, doit )
	A0 A2 L. CMPA,						( check if medimum rect on border )
	medfastscroll W. BEQ,				( medimum, doit )
	8 WSIZE * d(SP) D0 L. MOVE,			( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  		( check for boundry condition )
	D1 B. NOT,							( negate low x )
	D0 D1 B. AND,						( Mask together )
	01F # D1 B. ANDI,					( And the masks )
	01F # D1 B. CMPI,  					( check if == )
	borderfastscroll W. BEQ, 			( if on a boundry, scroll fast else )
	D3 D2 B. MOVE,						( make edge masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,						( one less then actual )
L:	yscrollloop							( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the byte )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D2 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	(SP) D0 L. MOVE,					( X count )
L:	xscrollloop						  
	0 d(A0, D7) (A0)+ B. MOVE,			( Write to bitmap )
	D0 xscrollloop DBRA,				( More to draw )

	0 d(A2, D7) D1 B. MOVE,				( get the byte )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scroll line, right )
	A5 A0 L. ADDA,						( Next scroll line, Mid )
	A4 A1 L. ADDA,						( Next scroll line, right )
	D5 yscrollloop  DBRA,				( Another line )
L:	fscrlexit 
	(RP)+ M< A0-A6/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
	NEXT, 

L: littlefastscroll					( for 1 byte rect on x )
	D4 D3 B. AND,						( combine the masks )
	D3 D6 B. MOVE,						( setup complement mask )
	D6 B. NOT,
L: lyscrollloop
	0 d(A1, D7) D1 B. MOVE,				( get the info )
	D3 D1 B. AND,						( Mask -> XXXNNNXX )
	D6 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	A4 A1 L. ADDA,						( Next scroll line, Mid )
	D5 lyscrollloop  DBRA, 				( Another line )
	fscrlexit W. BRA,

L: medfastscroll						( medimum fast scroll )
	D3 D0 B. MOVE,						( setup the complement masks )
	D0 B. NOT,
	D4 D2 B. MOVE,
	D2 B. NOT,
L:	myscrollloop						( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the info )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D0 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	0 d(A2, D7) D1 B. MOVE,				( get the info )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D2 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. ADDA,						( Next scroll line, right )
	A4 A1 L. ADDA,						( Next scroll line, right )
	D5 myscrollloop  DBRA,				( Another line )
	fscrlexit W. BRA,					( Exit )

L: borderfastscroll
	1 # A5 L. SUBQ,
	(SP) D2 L. MOVE,					( X count )
	2 # D2 L. LSR,						( COUNT / 4 )
	0 d(A1, D7) A2 LEA, 				( get address to move from )
L: yscrollloopfil
	D2 D0 L. MOVE, 						( X count )
L:	xscrollloopfil						  
	(A2)+ (A1)+ L. MOVE, 				( 4 uS. move to bitmap )
	D0 xscrollloopfil DBRA, 			( 1.8 uS. More to draw )
	A5 A1 L. ADDA,						( 1.2 uS. Next scroll line, Mid )
	A5 A2 L. ADDA,						( 1.2 uS. Next scroll line, Mid )
	D5 yscrollloopfil DBRA,  			( 1.8 uS. Another line )
	fscrlexit W. BRA,					( Exit )
END-CODE

CODE scrolldown
	M< A0-A6/D4-D7 >M -(RP) L. MOVEM,  	( push context on stack )
	6 WSIZE * d(SP) A0 L. MOVEA,		( Main address )
	5 WSIZE * d(SP) A1 L. MOVEA,		( Left mask line ) 
	4 WSIZE * d(SP) A2 L. MOVEA,		( Right mask address )
	1 WSIZE * d(SP) D5 L. MOVE,  		( Y line count, Dec down )
	XSIZE # D0 L. MOVE,					( get size of screen x )
	D5 D0 MULU,							( # y lines * size = bytes offset )
	D0 A0 L. ADDA,						( Main address )
	D0 A1 L. ADDA,						( Left mask line ) 
	D0 A2 L. ADDA,						( Right mask address )
	0B WSIZE * d(SP) D7 L. MOVE,		( screen offset )
	3 WSIZE * d(SP) D3 L. MOVE,			( Left mask byte ) 
	2 WSIZE * d(SP) D4 L. MOVE,			( Right mask byte )
	1 WSIZE * d(SP) D5 L. MOVE,	  		( Y line count, Dec down )
	XSIZE # A4 L. MOVEA,				( constant for X screen size inc )
	A4 A5 L. MOVEA,	
	(SP) A5 L. SUBA,					( X INC = XSIZE - NPIX )
	( do left mid right )
	A1 A2 L. CMPA,						( check if a little rect, <= 8 X )
	dlittlefastscroll W. BEQ,			( little, doit )
	A0 A2 L. CMPA,						( check if medimum rect on border )
	dmedfastscroll W. BEQ,				( medimum, doit )
	8 WSIZE * d(SP) D0 L. MOVE,			( check for boundry condition )
	0A WSIZE * d(SP) D1 L. MOVE,  		( check for boundry condition )
	D1 B. NOT,							( negate a position )
	D0 D1 B. AND,						( Mask together )
	0F # D1 B. ANDI,					( And the masks )
	0F # D1 B. CMPI,   					( check if == )
	dborderfastscroll W. BEQ, 			( if on a boundry, scroll fast else )
	D3 D2 B. MOVE,						( make masks )
	D2 B. NOT,
	D4 D6 B. MOVE,
	D6 B. NOT,
	1 # A5 L. ADDA,
	2 # (SP) SUBQ,						( one less then actual )
L:	dyscrollloop						( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the byte )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D2 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	(SP) D0 L. MOVE,					( X count )
L:	dxscrollloop						  
	0 d(A0, D7) (A0)+ B. MOVE,	 		( Write to bitmap )
	D0 dxscrollloop DBRA,				( More to draw )

	0 d(A2, D7) D1 B. MOVE,				( get the byte )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D6 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. SUBA,						( Next scroll line, right )
	A5 A0 L. SUBA,						( Next scroll line, Mid )
	A4 A1 L. SUBA,						( Next scroll line, right )
	D5 dyscrollloop  DBRA,				( Another line )
L:	dfscrlexit 
	(RP)+ M< A0-A6/D4-D7 >M L. MOVEM, ( restore context Whats happening ?? )
	NEXT, 

L: dlittlefastscroll					( for 1 byte rect on x )
	D4 D3 B. AND,						( combine the masks )
	D3 D6 B. MOVE,						( setup complement mask )
	D6 B. NOT,
L: dlyscrollloop
	0 d(A1, D7) D1 B. MOVE,				( get the info )
	D3 D1 B. AND,						( Mask -> XXXNNNXX )
	D6 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	A4 A1 L. SUBA,						( Next scroll line, Mid )
	D5 dlyscrollloop  DBRA, 			( Another line )
	dfscrlexit B. BRA,

L: dmedfastscroll						( medimum fast scroll )
	D3 D0 B. MOVE,						( setup the complement masks )
	D0 B. NOT,
	D4 D2 B. MOVE,
	D2 B. NOT,
L:	dmyscrollloop						( start at top )
	0 d(A1, D7) D1 B. MOVE,				( get the info )
	D3 D1 B. AND,						( Mask -> XXXXNNNN )
	D0 (A1) B. AND,						( mask byte, actual address )
	D1 (A1) B. OR,						( Back on the screen )
	0 d(A2, D7) D1 B. MOVE,				( get the info )
	D4 D1 B. AND,						( Mask pattern -> XXXXNNNN )
	D2 (A2) B. AND,						( mask byte, actual address )
	D1 (A2) B. OR,						( Back on the screen )
	A4 A2 L. SUBA,						( Next scroll line, right )
	A4 A1 L. SUBA,						( Next scroll line, right )
	D5 dmyscrollloop  DBRA,				( Another line )
	dfscrlexit B. BRA,					( Exit )

L: dborderfastscroll
	1 # A5 L. ADDA,
	(SP) D2 L. MOVE,					( X count )
	1 # D2 W. ASR,						( COUNT / 2 )
L: dyscrollloopfil
	D2 D0 L. MOVE, 						( X count )
L:	dxscrollloopfil						  
	-(A1) 0 d(A1, D7) W. MOVE, 			( move to bitmap )
	D0 dxscrollloopfil DBRA, 			( More to draw )
	A5 A1 L. SUBA,						( Next scroll line, Mid )
	D5 dyscrollloopfil DBRA,  			( Another line )
	dfscrlexit B. BRA,					( Exit )
END-CODE

: SCANPREP
	( AUXLONG, x1,x2,y1 <-- TOS )
	>R	( save Y )
	2DUP > IF SWAP THEN	( IF XL > XH SWAP X AND X )
	OVER 8/ R@ 80* + DRAWPAGE @L + 	( Main Address )
	2 PICK LEFTMASK
	2 PICK RIGHTMASK
	3 PICK 8/ 5 PICK 8/ ( X byte count )
	 - 1- ( XMAX - XMIN, With boundry correction )
	R> ( PATaddr X1,X2,ADDR,LEFTMASK,RIGHTMASK, XCOUNT, Y ) 
;


CODE scanfill	   ( fill a scan line, with edge correction )
    M< A0-A5/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	(SP)+ D3 L. MOVE,					( y position ) 
	(SP)+ D6 L. MOVE,					( x count ) 
	(SP)+ D0 L. MOVE,					( Left mask byte ) 
	(SP)+ D1 L. MOVE,					( Right mask byte )
	(SP)+ A0 L. MOVEA,					( Main address )
	2 WSIZE * # SP L. ADDA,				( fix stack )
	(SP)+ A1 L. MOVEA,					( pattern byte address )
	7 # D3 L. ANDI,						( mask pattern offset )
	0 d(A1, D3) D2 B. MOVE,				( get pattern )
	D0 D4 B. MOVE,						( get mask complements )
	D4 B. NOT,							( Complement MASK -> NNNNXXXX )
	D1 D5 B. MOVE,						( get mask complements )
	D5 B. NOT,							( Restore MASK -> XXXXNNNN )
	D6 L. TST,
	scanloop BPL,						( normal condition )
	D0 D1 B. AND,						( combine edge masks, 1 byte fill )
	D4 D5 B. AND,						( center masks )
	D5 D2 B. AND,						( pattern Mask -> XXNNNNXX )
	(A0) D3 B. MOVE,					( Get byte, screen address )
	D1 D3 B. AND,						( Mask edges -> NNXXXXNN )
	D2 D3 B. OR,						( COMBINE -> MMMMNNNN ) 
	D3 (A0) B. MOVE,					( Back on the screen )
	NEXT,								( Done )
L:	scanloop							( start )
	(A0) D3 B. MOVE,					( Get byte, screen address )
	D0 D3 B. AND,						( Mask edges -> NNXXXXNN )
	D2 D4 B. AND,						( pattern Mask -> XXNNNNXX )
	D4 D3 B. OR,						( COMBINE -> MMMMNNNN ) 
	D3 (A0) B. MOVE,					( Back on the screen )
	1 # A0 L. ADDA,						( get to next byte )
L:	xscnloop						  
	D2 (A0)+ B. MOVE,					( Write to bitmap )
	D6 xscnloop DBRA, 					( More to draw )
L:	xscninc								(  decrement the count )
	(A0) D3 B. MOVE,					( Get byte, screen address )
	D1 D3 B. AND,						( Mask edges -> NNXXXXNN )
	D2 D5 B. AND,						( pattern Mask -> XXNNNNXX )
	D5 D3 B. OR,						( COMBINE -> MMMMNNNN ) 
	D3 (A0) B. MOVE,					( Back on the screen )
L: noxcnt								( entry for special case interbyte )
    (RP)+ M< A0-A5/D4-D7 >M L. MOVEM, 	( restore context Whats happening ?? )
	NEXT, 
END-CODE

( left and right bit mask operators - returns left / right mask )

CODE LEFTMASK
	(SP) D0 L. MOVE,					( get Mask size )
	7 # D0 L. ANDI,						( Mask upper bits )
	0FF # D1 L. MOVE,					( get complement of MASK )
	D0 D1 B. LSR,						( move 0's into position )
	0FF # D1 L. ANDI,					( Mask high bits )
	D1 (SP) L. MOVE,					( save bit mask )
NEXT, END-CODE

CODE RIGHTMASK
	(SP) D0 L. MOVE,					( get Mask size )
	D0 B. NOT,							( negate count )
	7 # D0 L. ANDI,						( Mask upper bits )
	0FF # D1 L. MOVE,					( get complement of MASK )
	D0 D1 B. LSL,						( move 0's into position )
	0FF # D1 L. ANDI,					( Mask high bits )
	D1 (SP) L. MOVE, 					( save bit mask )
NEXT, END-CODE

( PAGE ADDRESS <-> PAGE # CONVERSION ROUTINES )

: PAGE>ADR NPAGES AND 8000 * 60000 + ;

: ADR>PAGE	60000 - 8000 / ;

HEX

: RECT	( x1,y1 x2,y2 <-- TOS, RECTANGLE outline, calls fastdraw )
   XYMINMAX  ( get x and y in proper order )
	3 PICK 3 PICK 3 PICK 1- 5 PICK  DRAW  ( X1,Y1 TO X2,Y1 )
	1 PICK 3 PICK 3 PICK 3 PICK 1-  DRAW  ( X2,Y1 TO X2,Y2 )
	1 PICK 1 PICK 5 PICK 1+ 3 PICK  DRAW  ( X2,Y2 TO X1,Y2 )
	3 PICK 1 PICK 5 PICK 5 PICK 1+  DRAW  ( X1,Y2 TO X1,Y1 )
	4 NDROP
;
				( Pattern_addr, x1,y1,x2,y2 )
: RECTFILL		( FAST DRAW RECTANGLE FILL )
	RECTPREP
	FASTFILL
	0C NDROP
; 

				( Pattern_addr, x1,y1,x2,y2 )
: XORRECTFILL		( FAST DRAW XOR RECTANGLE FILL )
	RECTPREP
	XORFASTFILL
	0C NDROP
; 

: MASKRECTFILL		( FAST DRAW RECTANGLE FILL USING MASK PAGE )
	RECTPREP
	MASKFASTFILL
	0B NDROP
; 

: XMASKRECTFILL		( FAST DRAW XOR RECTANGLE FILL USING MASK PAGE )
	RECTPREP
	XMASKFASTFILL
	0B NDROP
;				     

: SETDRAW
	( SAVE CURRENT SCREEN PARAMETERS, CURSXY, GRAFXY, CHSET )
	DRAWPAGE @L ADR>PAGE	 
	LASTCHMODE @L OVER LASTCHATR + C!
	4*
	LASTX @L OVER LASTXY + W!
	LASTY @L OVER 2+ LASTXY + W!
	XCURS @L OVER LASTCURS + W!
	YCURS @L SWAP 2+ LASTCURS + W!
	( RESTORE PREVIOUS PARAMETERS )
	DUP	LASTCHATR + C@ SETATTR
	DUP 4* 
	DUP LASTXY + UW@ LASTX !L
	DUP 2+ LASTXY + UW@ LASTY !L 
	DUP LASTCURS + UW@ XCURS !L 
	2+ LASTCURS + UW@ YCURS !L  
	PAGE>ADR DRAWPAGE !L 
;

: SETDISP
  DUP PAGE>ADR DISPLAYPAGE !L  
	5 SHIFT DUP 5000F C!L NOT 80 OR 5000E C!L
;

: SETMASK
  PAGE>ADR MASKPAGE !L  
;

: SETALT
  PAGE>ADR ALTDRAWPAGE !L  
;

: SETACT DUP SETDISP SETDRAW ;

( CLEAR_SCREEN - clear screen )

: INITDISP
	0 XOFFSET W!	   ( OFFSET FROM 0.0 )
	0 YOFFSET W!	    
	10001 XSCALE !	   				( 1 TO 1 RATIO )
	10001 YSCALE !	   				( 1 TO 1 RATIO )
	AREAPAT CLRPAT !L  				( set the clear pattern to erase )
	AREAPAT 30 + FILLPAT !			( fill pattern )
	LINEPAT LINPAT !				( line pattern )
	LASTX OFF						( initialize lastx and y )
	LASTY OFF
  	0 SETATTR
	0 0 27F 18F WDOINIT				( initialize the windows )
	60000 DRAWPAGE !				( set the drawing page to the default )
	60000 DISPLAYPAGE !				( set the drawing page to the default )
	CLS
	68000 DRAWPAGE !				( set the drawing page to the default )
	68000 DISPLAYPAGE !				( set the drawing page to the default )
	CLS
	0 0 280 190 MARGINIT			( setup margin )
	10 CSPEED !  					( set cursor speed )
  	CURSORFLAG OFF             		( cursor is off )
	['] CURSOR_BAR CURSORMODE !L 	( setup cursor vector )
	['] SCROLL SCROLLVECT !L   		( set the scroll vector address )
	['] DRAW1 DRAWMODE !L			( set the drawing mode )
	['] PLOT1 PLOTMODE !L			( and plot mode )
	0 SETMASK	 					( set the mask page )
	1 SETALT			 			( set the alternate page )
  	16000030 PRINTCTRL !L			( set print control mode ) 
	( add initilization here )
;

: CLS ( full screen, no check for out of bounds )
	CLRPAT @L XCLPL @L YCLPL @L XCLPH @L YCLPH @L 
	RECTFILL
;				     

: ERA
	CLRPAT @L 0 0 XPIXSIZE 1- YPIXSIZE 1- RECTFILL 
;

				( offset,x1,y1,x2,y2 )
: SCROLLUP		( scroll a bitfield UP )
	rectprep
	( x1,y1,x2,y2,mainadd,maskAl,maskAr,Lmask,Rmask,ycnt,xcnt <-- TOS )
	scrollup
	C NDROP
;

: SCROLL	( Scroll the current window )
	CHARYSPACE @L >R R@ 80*	( compute size of move )
	XCLPL @L YCLPL @L XCLPH @L YCLPH @L R@ - SCROLLUP
	CLRPAT @L XCLPL @L YCLPH @L R> - XCLPH @L YCLPH @L RECTFILL
;

: INSLINE	( INSERT A LINE AT THE CURSOR POSITION )
	CHARYSPACE @L >R R@ 80*	( compute size of move )
	XMARGL @L YMARGL @L XMARGH @L YCURS @L SCROLLUP
	CLRPAT @L XMARGL @L YCURS @L XMARGH @L YCURS @L R> + 1- RECTFILL 
;

: DELLINE	( DELETE LINE AT THE CURSOR POSITION )
	CHARYSPACE @L >R R@ 80*	( compute size of move )
	XMARGL @L YCURS @L XMARGH @L YMARGH @L R@ - SCROLLUP
	CLRPAT @L XMARGL @L YMARGH @L R> - XMARGH @L YMARGH @L 1+ RECTFILL 
;


: CURSOR_BAR	( UNDERBAR CURSOR )
	XCURS @L YCURS @L CHARYSPACE @L + 1- 2DUP SWAP CHARXSPACE @L + 1- SWAP 
	XORDRAW
;

: CURSOR_BLOCK	( BLOCK CURSOR )
	AREAPAT 60 + 
	XCURS @L YCURS @L 1+ 2DUP CHARYSPACE @L + 1- SWAP CHARXSPACE @L + 1- SWAP 
	XORRECTFILL
;

: CURSOR_DISPLAY		( DISPLAY TEXT CURSOR )
	CURSORFLAG @L NOT
	IF 
		CURSORFLAG ON
		CURSORMODE PERFORM
	THEN
;

: CURSOR_REMOVE	( REMOVE TEXT CURSOR )
	CURSORFLAG @L 
		IF 
			CURSORFLAG OFF
			CURSORMODE PERFORM
		THEN
;

DECIMAL

: CHECKXCURS	 ( check the X cursor position returns T/Fx )
	    XCURS @L DUP XMARGH @L CHARXSPACE @L  - > ( compute limit of window )
		SWAP XMARGL @L < ( outside limit of window )
		OR		( outside if true )
;
		
: CHECKYCURS	 ( check the Y cursor position returns T/Fy )
	    YCURS @L DUP YMARGH @L CHARYSPACE @L - > ( compute limit of window )
		SWAP YMARGL @L < ( outside limit of window )
		OR		( outside if true )
;

: CURSORUP		( CSET<-  Move cursor up a line, wrap at top )
		CHARYSPACE @L NEGATE YCURS +!
		CHECKYCURS			( Check if out of bounds )
		IF
			YMARGL @L YCURS !L
		THEN
;			

: SCROLL? 	( IF SCROLLING ENABLED, SCROLL )
	SCROLL-ENABLE PRINTCTRL BITTEST ( If true scrolling enabled  )
	IF
			SCROLLVECT PERFORM
	THEN
;

: CURSORDN		( Move the cursor down a line )
		YCURS @L DUP CHARYSPACE @L + YCURS !L
		CHECKYCURS			( Check if out of bounds )
		IF
			YCURS !L SCROLL?
		ELSE
			DROP
		THEN
;


: CURSORLEFT	( Move the cursor left )
		CHARXSPACE @L NEGATE XCURS +!
		CHECKXCURS			( Check if out of bounds )
		IF
			XMARGL @L XCURS !L
		THEN
;

: CURSORRIGHT	( Move the cursor right )
		CHARXSPACE @L XCURS +!
		CHECKXCURS			( Check if out of bounds )
		IF
		   XMARGH @L CHARXSPACE @L - XCURS !L
		THEN
;

: CURSORRET		( Move the cursor down and to left I.E. CRET )
		XMARGL @L XCURS !L
		CURSORDN
;

: TAB		( Move the cursor to the next or last tab position )
	PRINTCTRL 2+ UW@ XCURS @L OVER MOD -
	PRINTCTRL 2+ UW@ 0< IF NEGATE THEN	( FOR REVERSE TABS )
	XCURS +!
	CURSORNEXT	( FIX CURSOR POSITION )
;


CODE CURSNEXT	( Move the cursor to the next character, RETURN 1 OR 0 )
		D3 L. CLR,							( flag register )
		ACTIVETASK # A0 L. MOVEA,		( get pointer to active task )
		(A0) A0 L. MOVEA,					( get pointer to cutrrent task in queue )
		xcurs d(A0) D0 L. MOVE,			( get xcurs )
		ycurs d(A0) D2 L. MOVE,			( get ycurs )
		charxspace d(A0) D0 L. ADD,	( move cursor to left )
		xmargh d(A0) D1 L. MOVE,		( get xmarg high )
		charxspace d(A0) D1 L. SUB,	( get maximum allowable position for x )
		D0 D1 L. CMP,						( check if out of bounds )
		curok BGE,							( x position ok )
		xmargl d(A0) D0 L. MOVE,		( position cursor to left )
		charyspace d(A0) D2 L. ADD,	( move cursor down )
		ymargh d(A0) D1 L. MOVE,		( get ymarg high )
		charyspace d(A0) D1 L. SUB,	( get maximum allowable position for y )
		D2 D1 L. CMP,						( check if out of bounds )
		curok BGE,							( y position ok )
		D3 L. NOT,							( set flag for scroll )
		ycurs d(A0) D2 L. MOVE,			( restore ycurs )
L:		curok		
		D0 xcurs d(A0) L. MOVE,			( restore the cursor, x position  )
		D2 ycurs d(A0) L. MOVE,			( restore x cursor )
		D3 -(SP) L. MOVE,					( push scroll flag to stack )
NEXT,
END-CODE


: CURSORNEXT
	CURSNEXT IF SCROLL? THEN ;


: CURSORADDR	( Move cursor to address, window relative )
	DUP @L UW@ 3 PICK * XMARGL @L +	XCURS !L	( Get X position )
	DUP @L 2+ UW@ 3 PICK * YMARGL @L + YCURS !L	( Y position )
	CHECKXCURS CHECKYCURS 
	AND IF YCURS !L XCURS !L ELSE DROP DROP THEN
;


HEX

: WDOINIT ( XL,YL,XH,YH <- TOS, INITIALIZE WINDOW )
	2OVER 2OVER MARGINIT
	YCLPH ! XCLPH !
	2DUP YCLPL ! XCLPL !
	YCURS ! XCURS !
;

: MARGINIT ( XL,YL,XH,YH <- TOS, INITIALIZE TEXT MARGINS )
   1+ YMARGH ! 1+ XMARGH !
	2DUP YMARGL ! XMARGL !
	YCURS ! XCURS !
;

: PUTCH				( put character on the screen )
       XCURS @L YCURS @L CHARMODE PERFORM
		CURSORNEXT
;

: HOME XMARGL @ XCURS ! YMARGL @ YCURS !  ( HOME ) ;


( Generic ansi window driver, usage - ['] PUTC UEMIT ! for redirection )

: PUTC                             ( ANSI window driver )
   DUP 20 >= OVER 80 < AND 
	IF							( NORMAL ASCII CHARACTER )
       			XCURS @L YCURS @L CHARMODE PERFORM
					CURSORNEXT EXIT
	    ELSE						( a control character )
					DUP 0B = IF	CURSORUP
		 ELSE 
					DUP 0A = LF-ENABLE PRINTCTRL BITTEST AND
					IF	CURSORDN
		  ELSE
					DUP 08 = IF	CURSORLEFT
		   ELSE
					DUP C = IF	CURSORRIGHT
		    ELSE
					DUP 01E = IF
 					CLEAR-ON-HOME PRINTCTRL BITTEST	IF
					CLS
					THEN
					HOME
		     ELSE
					DUP CRET = IF 
					CR-ENABLE PRINTCTRL BITTEST	 
					IF XMARGL @ XCURS !	THEN ( CARRAGE RETURN )
					CR=CRLF	PRINTCTRL BITTEST  ( If true cr = crlf )
					IF CURSORDN THEN ( DO Lf TOO )
		      ELSE
					DUP 01F = IF	CURSORRET 			( carrage return )
		       ELSE
					DUP 07 = IF BEEP
		        ELSE
					DUP 09 = IF TAB
					ELSE
						DUP 18 = IF CLS  	( CLEAR THE SCREEN )
					THEN
		        THEN
		       THEN
		      THEN
		     THEN
		    THEN
		   THEN
		  THEN
		 THEN
		THEN
	THEN
DROP
;

PROC putbchar
	ACTIVETASK # A4 L. MOVEA, 	( get the char set base address )
	(A4) A4 L. MOVEA,
   chset d(A4) A3 L. MOVEA,   ( Get the character set address )
   (A3)+ D5 W. MOVE,          ( Get character X size )
	(A3)+ D4 W. MOVE,				( get the Y count for charset ) 
   (A3)+ D6 W. MOVE,          ( Get block control )
	(SP)+ D2 L. MOVE,				( get y position )
	(SP)+ D1 L. MOVE,				( get x position )
	(SP)+ D3 L. MOVE,				( Get character position )
	20 # D3 B. SUBI,				( Char - 31 )
   (A3)+ D3  MULU,				( Shift up for correct charcter, C * 20 )
	7 # D2 L. LSL,
	D2 D0 L. MOVE,					( save n * 80 )
	2 # D2 L. LSL, 				( y * 200h )
	D0 D2 L. ADD,					( D0 = Y * 280 )
   D1 D2 L. ADD, 					( compute screen address, discard low 3 bits )
	04 # D2 L. LSR,				( divide by 08 = # of bit positions )
   01 # D2 L. LSL,            ( Remove LSB )
	drawpage d(A4) A0 L. MOVEA,
	D2 A0 L. ADDA,					( get correct screen address )
	0F # D1 W. ANDI,				( mask rotation bits )
   10 # D7 MOVEQ,             ( Get right mask )
   D1 D7 W. SUB,              (  F - xpos = right shift )  
	(A3)+ D5 W. MOVE,				( mask for writeover )
	D5 D0 W. MOVE,					( mask for writeover )
   D1 D0 W. LSR,              ( get left mask )
	D7 D5 W. LSL,					( get right mask )
	D3 A3 L. ADDA,					( get the address )
	RTS,
END-PROC

CODE PUTBCHAR		( CHAR X Y  <-- TOS )
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putbchar W. BSR,
	D5 L. NOT,					( inverse of drawing mask )
	D0 L. NOT,					( inverse of drawing mask )
L: bcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          ( For high and low )
   D1 D2 W. LSR,           ( move into position )
   D7 D3 W. LSL,           ( Bottom of character )
   D0 (A0)  W. AND, 			( clear out area to write into ) 
   D2 (A0)+ W. OR, 			( Put it in the displayed page )
   D5 (A0)  W. AND,			( clear out area to write into ) 
   D3 (A0)  W. OR,  			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
	D4 bcsloop DBRA,   		( until done )
	bnofilblock BRA,			( enter at end )
L: bcclrblock
   D0 (A0)+ W. AND, 			( clear out area to write into ) 
   D5 (A0) W. AND, 			( clear out area to write into ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
L: bnofilblock
	D6 bcclrblock DBRA,  	( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE


CODE PUTBINVCHAR  ( inverse character drawing, clears background )
    M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putbchar W. BSR,
L:  bcsinvloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          ( For high and low )
   D1 D2 W. LSR,           ( move into position )
   D7 D3 W. LSL,           ( Bottom of character )
   D0 (A0)  W. OR,			( clear out area to write into ) 
   D2 (A0)+ W. EOR, 			( Put it in the displayed page )
   D5 (A0)  W. OR,			( clear out area to write into ) 
   D3 (A0) W. EOR,  			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
	D4 bcsinvloop DBRA,   	( until done )
	binofilblock BRA, 		( enter at end )
L: clriblock
   D0 (A0)+  W. OR, 			( clear out area to write into ) 
   D5 (A0)  W. OR, 			( clear out area to write into ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
L: binofilblock
	D6 clriblock DBRA, 		( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE


CODE PUTBORCHAR		
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putbchar W. BSR,
L: orbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          ( For high and low )
   D1 D2 W. LSR,           ( move into position )
   D7 D3 W. LSL,           ( Bottom of character )
   D2 (A0)+ W. OR,			( Put it in the displayed page ) 
   D3 (A0)  W. OR,			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
	D4 orbcsloop DBRA,  		( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE

CODE PUTBMASKCHAR
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putbchar W. BSR,
	maskpage d(A4) A2 L. MOVEA,	( get mask drawing address )
	D2 A2 L. ADDA,				( add screen base address )
L: andbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          ( For high and low )
   D1 D2 W. LSR,           ( move into position )
   D7 D3 W. LSL,           ( Bottom of character )
   (A2)+ D2 W. AND, 			( mask the display character ) 
   (A2) D3 W. AND, 			( mask the display character ) 
   D2 (A0)+ W. OR, 			( Put it in the displayed page ) 
   D3 (A0)  W. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
	XSIZE 2 - # A2 L. ADDA,	( increment Count, 1+ pre inc )
	D4 andbcsloop DBRA,   	( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE

CODE PUTB2CHAR
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putbchar W. BSR,
	altdrawpage d(A4) A1 L. MOVEA,	( get drawing address )
	D2 A1 L. ADDA,				( add screen base address )
L: maskbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          ( For high and low )
   D1 D2 W. LSR,           ( move into position )
   D7 D3 W. LSL,           ( Bottom of character )
   D2 (A1)+ W. OR, 			( Put it in the aux displayed page ) 
   D3 (A1)  W. OR, 			( Put it in the aux displayed page ) 
   D2 (A0)+ W. OR, 			( Put it in the displayed page ) 
   D3 (A0)  W. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
	XSIZE 2 - # A1 L. ADDA,	( increment Count, 1+ pre inc )
	D4 maskbcsloop DBRA,   	( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE


CODE PUTBXORCHAR		( CHAR X Y <-- TOS, XOR character writing )
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putbchar W. BSR,
L: xorbcsloop
	(A3)+ D2 W. MOVE,			( get character scan line for draw )
   D2 D3 W. MOVE,          ( For high and low )
   D1 D2 W. LSR,           ( move into position )
   D7 D3 W. LSL,           ( Bottom of character )
   D2 (A0)+ W. EOR, 			( Put it in the displayed page ) 
   D3 (A0)  W. EOR, 			( Put it in the displayed page ) 
	XSIZE 2 - # A0 L. ADDA,	( increment Count, 1+ pre inc )
	D4 xorbcsloop DBRA,   	( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE
	

( PREP AND COMPUTE ADDRESSES FOR CHARACTER HANDLER )
PROC putchar
	(SP)+ D2 L. MOVE,					( get y position )
	(SP)+ D1 L. MOVE,					( get x position )
	ACTIVETASK # A4 L. MOVEA,		( get the char set base address )
	(A4) A4 L. MOVEA,
	drawpage d(A4) A0 L. MOVEA,	( get drawing address )
	chset d(A4) A3 L. MOVEA,   	( Get the character set address )
   (A3)+ D5 W. MOVE,          	( Get character X size )
	(A3)+ D4 W. MOVE,					( get the Y count for charset )
   (A3)+ D6 W. MOVE,           	( get block count )
	(SP)+ D3 L. MOVE,					( Get character position )
	20 # D3 B. SUBI,					( Char - 31 )
   (A3)+ D3 MULU,						( Shift up for correct charcter, C * size )
	7 # D2 LSL,
	D2 D0 L. MOVE,						( save n * 80 )
	2 # D2 LSL, 						( y * 200h )
	D0 D2 L. ADD,						( D0 = Y * 280 )
	D1 D2 L. ADD, 						( compute screen address, discard low 3 bits )
	03 # D2 L. LSR,					( divide by 08 = # of bit positions )
	D2 A0 L. ADDA,						( get correct screen address )
	07 # D1 W. ANDI,					( mask rotation bits )
   08 # D7 MOVEQ,            		( Get right mask )
   D1 D7 W. SUB,             		( 8 - xpos = right shift )
	(A3)+ D5 W. MOVE,					( mask for writeover )
	D5 D0 W. MOVE,						( mask for writeover )
	D7 D5 W. LSL,						( get right mask )
   D1 D0 W. LSR,             		( get left mask )
	D3 A3 L. ADDA,						( get the address )
	RTS,						( DONE )
END-PROC

( PUTCHAR - PUT CHARACTER OF SELECTED SET AT X Y POSITION )

CODE PUTCHAR		( CHAR X Y <-- TOS )
   M< A2-A4/D6-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putchar B. BSR,
	D5 B. NOT,					( complement masks )
	D0 B. NOT,					( complement masks )
	XSIZE 1- # A2 L. MOVEA,	( increment Count, 1+ pre inc )
L: csloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          ( For high and low )
   D1 D2 B. LSR,           ( move into position )
   D7 D3 B. LSL,           ( Bottom of character )
   D0 (A0)  B. AND,			( clear out area to write into ) 
   D2 (A0)+ B. OR, 			( Put it in the displayed page )
   D5 (A0)  B. AND, 			( clear out area to write into ) 
   D3 (A0) B. OR,  			( Put it in the displayed page ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
	D4 csloop DBRA,   		( until done )
	nofilblock BRA,			( enter at end )
L: clrblock
   D0 (A0)+  B. AND, 		( clear out area to write into ) 
   D5 (A0)  B. AND, 			( clear out area to write into ) 
	A2 A0 L. ADDA,				( increment Count, 1+ pre inc )
L: nofilblock
	D6 clrblock DBRA,  			( until done )
	(RP)+ M< A2-A4/D6-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE


CODE PUTINVCHAR  ( inverse character drawing, clears background )
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putchar W. BSR,
L: csinvloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          ( For high and low )
   D1 D2 B. LSR,           ( move into position )
   D7 D3 B. LSL,           ( Bottom of character )
   D0 (A0)  B. OR,			( clear out area to write into ) 
   D2 (A0)+ B. EOR, 			( Put it in the displayed page )
   D5 (A0)  B. OR,			( clear out area to write into ) 
   D3 (A0) B. EOR,  			( Put it in the displayed page ) 
	XSIZE 1- # A0 L. ADDA,	( increment Count, 1+ pre inc )
	D4 csinvloop DBRA, 		( until done )
	inofilblock BRA,   		( enter at end )
L: iclrblock
   D0 (A0)+  B. OR, 			( clear out area to write into ) 
   D5 (A0)  B. OR, 			( clear out area to write into ) 
	XSIZE 1- # A0 L. ADDA,	( increment Count, 1+ pre inc )
L: inofilblock
	D6 iclrblock DBRA,  			( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE

CODE PUTMASKCHAR
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putchar W. BSR,
	maskpage d(A4) A2 L. MOVEA,	( get mask drawing address )
	D2 A2 L. ADDA,				( add to mask )
L: andcsloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          ( For high and low )
   D1 D2 B. LSR,           ( move into position )
   D7 D3 B. LSL,           ( Bottom of character )
   (A2)+ D2 B. AND, 			( Put it in the displayed page ) 
   (A2)+ D3 B. AND, 			( Put it in the displayed page ) 
   D2 (A0)+ B. OR, 			( Put it in the displayed page ) 
   D3 (A0)+ B. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	XSIZE 2 - #  A2 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 andcsloop DBRA,   			( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE

CODE PUT2CHAR
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putchar W. BSR,
	altdrawpage d(A4) A1 L. MOVEA,	( get drawing address )
	D2 A1 L. ADDA,				( add to mask )
L: 2csloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          ( For high and low )
   D1 D2 B. LSR,           ( move into position )
   D7 D3 B. LSL,           ( Bottom of character )
   D2 (A1)+ B. OR, 			( Put it in the displayed page ) 
   D3 (A1)+ B. OR, 			( Put it in the displayed page ) 
   D2 (A0)+ B. OR, 			( Put it in the displayed page ) 
   D3 (A0)+ B. OR, 			( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	XSIZE 2 - #  A1 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 2csloop DBRA,   			( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE

CODE PUTORCHAR		
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putchar W. BSR,
L: orcsloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          ( For high and low )
   D1 D2 B. LSR,           ( move into position )
   D7 D3 B. LSL,           ( Bottom of character )
   D2 (A0)+ B. OR,			( Put it in the displayed page ) 
   D3 (A0)+ B. OR,			( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 orcsloop DBRA,  			( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE

CODE PUTXORCHAR		( X Y char <-- TOS, XOR character writing )
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	putchar W. BSR,
L: xorcsloop
	(A3)+ D2 B. MOVE,			( get character scan line for draw )
   D2 D3 B. MOVE,          ( For high and low )
   D1 D2 B. LSR,           ( move into position )
   D7 D3 B. LSL,           ( Bottom of character )
   D2 (A0)+ B. EOR, 			( Put it in the displayed page ) 
   D3 (A0)+ B. EOR, 			( Put it in the displayed page ) 
	XSIZE 2 - #  A0 L. ADDA,  	( increment Count, 1+ pre inc )
	D4 xorcsloop DBRA,   	( until done )
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT, 
END-CODE


: CHRTOADR						( XSIZE, YSIZE, COUNT CHARADR <- TOS )
	>R CHSET @L >R
	R@ UW@						( x size )
	R@ 2+ UW@					( y size )
	R@ 6 + UW@				( X count )
	R> R> 41 - 2 PICK *	+ ( get the character, compute address )
;

HEX


HEX
CODE FINDPIX 	( D1 = X, D0 = Y, D3 = FILLCOLOR, D2 = DIR )
   M< A0-A4/D4-D7 >M -(RP) L. MOVEM,  ( push context on stack )
	ACTIVETASK # A0 L. MOVEA,			( GET DRAWING PAGE )
	(A0) A0 L. MOVEA,		
	drawpage d(A0) A0 L. MOVEA,
	(SP)+ D2 L. MOVE,		  		( DIRECTION )
	(SP)+ D3 L. MOVE,  	  		( COLOR FLAG )
	(SP)+ D0 L. MOVE,		  		( Y )
	(SP)+ D1 L. MOVE,		  		( X )
L:	nextpix
	D0 D4 L. MOVE,
	7 # D4 LSL,
	D4 D5 L. MOVE,					( save n * 80 )
	2 # D4 LSL, 					( y * 200h )
	D5 D4 L. ADD,					( D4 = Y * 280 )
	D1 D4 L. ADD, 					( compute screen address, discard low 3 bits )
	03 # D4 L. LSR,				( divide by 08 = # of bit positions )
   D1 L. NOT,                 ( invert mask )
   D1 0 d(A0, D4) BTST,			( get the pixel from draw page ) 
	pixtrue BNE,					( found pixel )
	D3 L. TST,						( check if correct color )
	foundpix BEQ,					( yes, done )
	nextpixchk BRA,
L: pixtrue
	D3 L. TST,
	foundpix BNE,				( valid pixel, stop )
L:	nextpixchk
   D1 L. NOT,              ( invert mask )
	D2 D1 L. ADD,				( get next pixel address )
	outpix BEQ,					( to far, exit )
	XPIXSIZE # D1 L. CMPI,	( check if pixel out of bounds )
	outpix BEQ,					( to far, exit )
	nextpix	BRA,
L:	foundpix
   D1 L. NOT,              ( invert mask )
L:	outpix
	D1 -(SP) L. MOVE,
	(RP)+ M< A0-A4/D4-D7 >M L. MOVEM, ( restore )
	NEXT,
END-CODE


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
	3 NDROP
;

DECIMAL

: ROTATE  ( X,Y, ROTATION )
	>R		( SAVE THETA )
	2DUP	( MAKE COPY OF X AND Y )
	( Y' = -Xsin[theta]+Ycos[theta] )
	R@ COS 32767 */ SWAP NEGATE R@ SIN 32767 */ + 
	R> SWAP >R >R ( SAVE NEW Y )
	( X' = Xcos[theta]+Ysin[theta] )
	R@ SIN 32767 */ SWAP R> COS 32767 */ +  	
	R>	( stack contains new x and y )
;

HEX



	
