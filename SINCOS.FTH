( SINTAB - SIN / COS table for rotation and circles )

EVEN

( SIN / COS, From 0 - 1023 points )
DECIMAL
L: sintbl
0 DW,		   	572 DW,
1144 DW,	   	1715 DW,
2286 DW,	   	2856 DW,
3425 DW,	   	3993 DW,
4560 DW,	   	5126 DW,
5690 DW,	   	6252 DW,
6813 DW,	   	7371 DW,
7927 DW,	   	8481 DW,
9032 DW,	   	9580 DW,
10126 DW,	   10668 DW,
11207 DW,	   11743 DW,
12275 DW,	   12803 DW,
13328 DW,	   13848 DW,
14364 DW,	   14876 DW,
15383 DW,	   15886 DW,
16383 DW,	   16876 DW,
17364 DW,	   17846 DW,
18323 DW,	   18794 DW,
19260 DW,	   19720 DW,
20173 DW,	   20621 DW,
21062 DW,	   21497 DW,
21925 DW,	   22347 DW,
22762 DW,	   23170 DW,
23571 DW,	   23964 DW,
24351 DW,	   24730 DW,
25101 DW,	   25465 DW,
25821 DW,	   26169 DW,
26509 DW,	   26841 DW,
27165 DW,	   27481 DW,
27788 DW,	   28087 DW,
28377 DW,	   28659 DW,
28932 DW,	   29196 DW,
29451 DW,	   29697 DW,
29934 DW,	   30162 DW,
30381 DW,	   30591 DW,
30791 DW,	   30982 DW,
31163 DW,	   31335 DW,
31498 DW,	   31650 DW,
31794 DW,	   31927 DW,
32051 DW,	   32165 DW,
32269 DW,	   32364 DW,
32448 DW,	   32523 DW,
32587 DW,	   32642 DW,
32687 DW,	   32722 DW,
32747 DW,	   32762 DW,
32767 DW,	   

EVEN

CODE SIN	( Returns scaled sin -32767 > 0 < 32767 )
	(SP) D0 L. MOVE,		( Get number )
	33020 DW, 90 DW,   ( DIVIDE TEST )
	D0 D2 L. MOVE, 			( save bits )
	D0 SWAP, 				( get remainder )
	0127 # D0 L. ANDI, 		( mask )
	0 # D2 BTST,			( check for inversion )
	notblinv B. BEQ, 		( no table inversion )
	90 # D1 L. MOVE,  		( invert table access )
	D0 D1 L. SUB,			( 90 - deg mod 90 = )
	D1 D0 L. MOVE,			( restore )
L:	notblinv
	1 # D0 L. ASL,		   	( index * 2 )
	sintbl # A0 L. MOVEA,	( get the sin table index )
	D1 L. CLR,				( clear high word of register )
	0 d(A0, D0) D1 W. MOVE,	( get sin into table )
	1 # D2 L. BTST,			( check for negation )
	nonegatsin B. BEQ, 		( don't negate, not 3-4 quadrant )
	D1 L. NEG, 				( else negate )
L:	nonegatsin
	D1 (SP) L. MOVE,		( ON THE STACK )
	NEXT, 
	END-CODE

: COS 90 + SIN ;         ( 45 Degrees out of phase )

