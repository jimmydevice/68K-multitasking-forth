( 32-bit ANSI Standard 680x0 FORTH 86      	  01:30 04/21/92 )
( Copyright 1989 RealTime Engineering Inc. all rights reserved  )      

( VERSION / REVISION #'S ------------------------------------------------- )
FORTH DEFINITIONS HEX BYTESWAP                                 
DECIMAL

( Release 7 	- new tasker, faster bitmap routines, new emerald decoder )
( Version 2 	- For Edwards Air Force Base - Denis Coty, Keyboard special )

( Revision history ------------------------------------------------------- )

( Revision 1 	- New release - beta for Denis Coty )
( Revision 2 	- second pass )
( Revision 3 	- final release )

 7 EQU RTE-REL           2 EQU RTE-VER     4 EQU RTE-REV        
 9 EQU REL-MON           23 EQU REL-DAY    92 EQU REL-YR         
HEX


( META COMPILER DIRECTIVES ----------------------------------------------- )

( EQUATES FOR TOUCHPANELS ) 
0	EQU DALE			   	(  DALE Touchscreen  )
1	EQU ELOGRAPHICS  	   	(  Elographic Touchscreen )
2	EQU CAROL			   	(  CARROLL Touchscreen )
3  EQU DALE/CARROLL		(  BOTH, FOR EAFB )

( SYSTEM CONFIGURATION INFORMATION )

TRUE 			EQU COMPILER?        	(  build in compiler layer?  )
TRUE 			EQU MULTITASK?       	(  build in multitasker layer?  )
TRUE  			EQU GRAPHICS?        	(  include graphics routines? )
TRUE			EQU PANEL=640X400    	(  Panel size for graphics terminal )
TRUE 			EQU EMERALD?		   	(  Emerald terminal emulation )
DALE/CARROLL	EQU TOUCHPANEL?			(  Select 1 of 3 Touchpanels )
( ELOGRAPHICS	EQU TOUCHPANEL?			(  Select 1 of 3 Touchpanels )
TRUE			EQU DEBUG
FALSE			EQU EXTENSIONS			( Add extension words to system )
FALSE			EQU OMEGA
TRUE			EQU	EAFB				( EDWARDS AFB - CODY VERSION )

( MEMORY DECLARATIONS ---------------------------------------------------- )

( memory assignments                             01:30 04/21/92 )
OMEGA .IF

000000 010000 ROM                     ( origin & length of ROM )
7C0000 01000  RAM                     ( origin & length of RAM )
07C1000 EQU   EM                     ( top addr to use in RAM )

.ELSE

000000 010000 ROM                     ( origin & length of ROM )
010000 08000  RAM                     ( origin & length of RAM )
017FFC EQU     EM                     ( top addr to use in RAM )
.THEN

( COMPILE TIME EQUATES --------------------------------------------------- )
                                                             
TRUE EQU DOUBLES?                     ( include double number support 		)
                                                               
FALSE EQU 68010?                      ( 68010 support )
FALSE EQU 68020?                      ( 68020 support )
FALSE EQU 68332?                      ( 68332 support )


( SIGNAL DEFINITIONS -----------------------------------------------------	)
0	EQU	running				( task is executing                             )
-1 EQU sleeping            ( Task is in normal sleep mode 					)	
-2 EQU blocked-input  		( Task is waiting for input from handler 		)
-3 EQU signal				( Task is waiting for external signal           )
-4 EQU quesig				( Task is waiting for queue to fill             )
-5 EQU timer-sleep			( Sleeping timer task, continue to count down 	)
-6 EQU proc-crashed		( Process had a fatal error, undefined          )
-7 EQU proc-crashed-spuv	( Process had a fatal error, sp underflow       )
-8 EQU proc-crashed-spov	( Process had a fatal error, sp overflow        )
-9 EQU proc-crashed-rpuv 	( Process had a fatal error, rp underflow       )
-10 EQU proc-crashed-rpov	( Process had a fatal error, rp overflow        )
-11 EQU proc-crashed-ill	( Process had a fatal error, illegal ins        )

( memory assignments                         RTE 01:30 04/21/92            )

( BUFFER DEFINITIONS -----------------------------------------------------	)
( equates to buffers and stacks                  01:30 04/21/92            )
                                                               
100   EQU TIB-LEN              ( size of terminal input buffer )
300   EQU RTSIZE               ( depth of return stack )
300   EQU DSSIZE               ( depth of data stack )

EM 100 -        EQU  ^STR      ( string buffer )
^STR TIB-LEN -  EQU  ^TIB      ( text input buffer )
^TIB 4 -        EQU  ^R0       ( top of return stack )
^R0 RTSIZE -    EQU  ^S0       ( top of data stack )
^S0 DSSIZE -    EQU  ^LIMIT    ( last+1 addr for dict )
                                                               
( REGISTER USAGE --------------------------------------------------------- )
                                                               
( register usage:                                               )
(                                                               )
(   CPU             Forth                                       )
(   A4               IP                                         )
(   A5               W                                          )
(   A6               RP                                         )
(   A7 [USP]         SP                                         )
(                                                               )

( 680x0 macros -------------------------------------------------------- )
                                                               
MACRO NEXT, (IP)+ W MOVE,   (W) A0 MOVE,   (A0) JMP,           
END-MACRO                                          

( CHARACTER EQUATES --------------------------------------------------- )


3		EQU CTRL-C				( Break character, not used now )
5		EQU ENQ					( Enquire )
6		EQU	ACK					( Acknowledge )
7  	EQU BELL				( CTRL-G, The bell )
8  	EQU BSIN				( backspace )
11		EQU CTRL-Q		 		( Flow control characters for FIFO )
13		EQU CTRL-S				( DC3, stop output )
7F		EQU DLE					( DLE CHARACTER FOR MACROS )
7F		EQU CHARMASK	 		( mask for 7 bit chars )
08		EQU	BSP					( BACKSPACE )
1B		EQU	ESC					( ESCAPE )
0D     EQU CRET				( CARRIAGE RETURN )
0A     EQU LF					( LINE FEED )
20     EQU BL					( BLANK - SPACE )
09		EQU	VTAB				( VERTICAL TAB )



( SYSTEM VECTOR TABLE ------------------------------------------------ )

( Guaranteed locations and vectors           RTE 01:30 04/21/92)
( Address 0000000h )
    ^R0 , 				 ( Initial stack pointer position )
    ECLD ,              ( set stack ptr and cold vectors )
    BUSTRAP , 			 ( buss error trap vector )
    ADRTRAP ,			 ( address error trap vector )
    ILLTRAP , 			 ( illegal instruction error trap vector )
    DIV00 ,			 ( Division by 0 error trap vector )
    CHKTRAP ,			 ( Address check trap vector )
    OVTRAP ,  			 ( Overflow trap vector )
    PRIVTRAP ,			 ( Priviliged instruction trap vector, user mode )
    TRACETRAP , 		 ( Trace instruction trap vector )

    3C HERE - GAP 		( set the unitialized interrupt trap )
    UNINITTRAP ,		( NULL trap )

    60 HERE - GAP 		( set the interrupt page )

    SPURIOUSTRAP ,		( interrupt level 0 )
    SPURIOUSTRAP , 	( interrupt level 1 )
    SPURIOUSTRAP ,     ( parallel input level # 2, NO INPUT FOR NOW )
    BUGTRAP3 ,			( restart the system 3 )
    BUGTRAP4 ,			( funny interrupt )
    SIOIRQ , 			( serial and timer interrupt level # 5 )
    BUGTRAP6 ,			( restart the system 6 )
    BUGTRAP7 ,			( restart the system 7 non maskable )

( trap exception vector tables )
( user trap 0 , used to implement PAUSE on the multitasker )

    pause , ( Pause interrupt vector, user vector #0 )

( add user vectors here )
                                                               
FORTH          

( GLOBAL VARIABLE DEFAULTS ----------------------------------------------- )
( global system variable initialization )
                                                               
EVEN

L: INIT-FORTH        0 ,         ( link to top of FORTH voc )  
L: INIT-S0           ^S0 ,       ( initial stack pointer )     
L: INIT-R0           ^R0 ,       ( initial return stack ptr )  
L: INIT-TIB          ^TIB ,      ( addr of text input buffer)  
L: INIT-DP           0 ,         ( initial HERE for target )   
L: INIT-VOC-LINK     0 ,         ( link to last voc in chain ) 
L: INIT-LAST         0 ,         ( nfa last defined word )     

( ROOT'S TCB IMAGE FOR COLDSTART ---------------------------------------- )

HERE EQU root-tcb-block
	0 ,    			( Task status ) 
	' QUIT , 		( BASE TASK )
	^R0 ,			( return stack pointer ) 
	^R0 ,			( initial value of parameter stack)      
	^S0 ,			( initial value of return stack)         
   ' PUTCOM , 		( OUTPUT VECTOR )
   ' GETCOM , 		( INPUT VECTOR )
   ' ?terminal , 	( TERMINAL SIGNAL )
	' uabortq ,		( STDERR VECTOR )	
	1 ,				( Task priority, Weight of bid for this tick, )
	-1 ,  			( timer count, Stopped, no comms timeout )
	0 ,				( initial timer count, for auto restart )
	-1 ,			( Countdown / comms timeout timer )
	0 ,				( out )
	0 ,				( hld )
	0A ,			( Base )
HERE root-tcb-block - EQU size-of-root-tcb-block

( COLD START ROUTINE ---------------------------------------------------- )

( Cold start                             01:30 04/21/92 )
                                                               
ASSEMBLER                                                      
                                                               
L: ECLD     
			2700 # SR MOVE,	   		( Turn off the interrupts )
			050002 # A0 MOVEA,		( turn off duart, all COMMS )
           0C0 # (A0) B. MOVE, 
           D0 L. CLR, D1 L. CLR, D2 L. CLR, D3 L. CLR,
           D4 L. CLR, D5 L. CLR, D6 L. CLR, D7 L. CLR,
           CLD1 # IP MOVE,                                 
           ^S0 # SP MOVE, ( restore stacks, if a restart for break )                                
           ^R0 # RP MOVE,                                 
L: NEXT    NEXT,                                              

( System Constants ---------------------------------------------------- )

4          EQU WSIZE
^TIB       EQU TIB        (  terminal input buffer address   )
30000 		EQU DIPSWITCH		( DIP SWITCH ADDRESS )

( create a local variable, usage - offset LOCAL VARNAME )
( Note: The user / programmer must supply the offset at present, see above )
( Maximum # of local variables = 2^16, if all were byte )

ASSEMBLER

( LOCAL VARIABLES ---------------------------------------------------- )

-HEADERS

( local variable builder )
EVEN
CODE local
	ACTIVETASK # A0 L. MOVEA,		( Get task PCB )
	(A0) D0 L. MOVE,				( Get activetask address )
	(SP) A0 L. MOVEA,				( GET POINTER TO STRUCTURE )
	(A0) D0 W. ADD,					( get offset for variable )
	D0 (SP) L. MOVE,  				( local address = [activetask] + [offset] )
	NEXT,
END-CODE

HEADERS

: LOCAL  CREATE W,  DOES>  local ;                 

: >LOCAL ' >BODY W@ ;

( This information is local to the process, another task can access this 	)
( information by indexing from the TCB base + offset of var 				)
( Local variables are located in the TCB and are allocated to the process. )
( The system initializes the variables by copying the spawning task local	)
( The system accesses the local variables by computing the address from 	)
( the base [ ACTIVETASK ] and the offset location, see below: 				)
( Table of offsets for local variables, also used in assembly programming 	)
( TCB base address + offset = local variable address 						)
( in the form	Ax=activetask-address,  local d[Ax] Dx L. OPR				)

( the minimum local space a task needs is from link to cdtimer - COUNTDOWN )
( No graphics, serial character I/O only, no formatted output 				)

( TCB base address + offset = local variable address )

( PROCESS VARIABLES ----------------------------------------------------)
0  DUP EQU link       		( link to next task )
4+ DUP EQU taskstate  		( state of current task )
4+ DUP EQU basetask   		( base task CFA )
4+ DUP EQU rpswap     		( return pointer on swap )
4+ DUP EQU r0 				( initial value of parameter stack)       
4+ DUP EQU s0 				( initial value of return stack)          
4+ DUP EQU uemit      		( uemit vector )
4+ DUP EQU ukey       		( ukey vector )
4+ DUP EQU u?terminal 		( u?terminal vector ) 
4+ DUP EQU uabort     		( uabort vector )
4+ DUP EQU priority		( Task priority, Weight of bid for this tick, )
4+ DUP EQU timer-count		( timer count, for auto restart )
4+ DUP EQU timer-init		( initial timer count, for auto restart )
4+ DUP EQU cdtimer			( Non swapped countdown timer )
4+ DUP EQU out 			( output buffer pointer )                 
4+ DUP EQU hld 			( holds addr latest char of text )        
4+ DUP EQU base 			( current system radix )                  
4+ DUP EQU lastcmd			( LAST COMMAND FOR ERROR REPORTING )
4+ DUP EQU lasterror		( LAST ERROR DETECTED )
4+ DUP EQU errorcount		( NUMBER OF ERRORS DETECTED )
4+ DUP EQU stderr			( standard error reporting for emerald )
4+	DUP EQU permission		( Permission bits for graphics / extra )
4+ DUP EQU decodetbl		( command decoder table selected )
4+ DUP EQU drawmode 		( Draw mode vector )
4+ DUP EQU plotmode 		( Plot mode vector )
4+ DUP EQU rectmode       	( Rectangle mode for big characters )
4+ DUP EQU polymode       	( Rectangle mode for big characters )
4+ DUP EQU charmode 		( Character vector for user plotting )
4+ DUP EQU grafmode   		( graphics character mode ena )
4+ DUP EQU errmode   		( Terminal emulation error reporting vector )
4+ DUP EQU scrollupvect 	( Scrolling up vector for this task )
4+ DUP EQU scrolldnvect 	( Scrolling down vector for this task )
4+ DUP EQU lasty 	 		( Last y position for drawing )
4+ DUP EQU lastx 	 		( Last x position for drawing )
4+ DUP EQU lastchmode 		( last char mode )
4+ DUP EQU printctrl		( print and tab stop parameters )
4+ DUP EQU ycurs 	 		( Y text cursor )
4+ DUP EQU xcurs 	 		( X text cursor )
4+ DUP EQU yclpl 	 		( Y clip rectangle Low )
4+ DUP EQU xclpl 	 		( X clip rectangle Low )
4+ DUP EQU yclph 	 		( Y clip rectangle High ) 
4+ DUP EQU xclph 	 		( X clip rectangle High )
4+ DUP EQU ymargl 	 		( Y margin rectangle Low )
4+ DUP EQU xmargl 	 		( X margin rectangle Low )
4+ DUP EQU ymargh 	 		( Y margin rectangle High ) 
4+ DUP EQU xmargh 	 		( X margin rectangle High )
4+ DUP EQU chset 	 		( Character set pointer )
4+ DUP EQU charyspace 		( Character y spacing )
4+ DUP EQU charxspace 		( Character x spacing )
4+ DUP EQU tabmap			( pointer to tabmap )
4+ DUP EQU yscale			( big character Y scale )
4+ DUP EQU xscale			( big character X scale )
4+ DUP EQU clrpat 			( Clear pattern 0=clear ff=white 55 = gray )
4+ DUP EQU fillpat			( Fill pattern )
4+ DUP EQU fillpat1		( Fill pattern 1 )
4+ DUP EQU maskpage 		( Mask page base address for fast draw )
4+ DUP EQU drawpage 		( Selects page to write to )
4+ DUP EQU displaypage 	( Selects page to write to )
4+ DUP EQU altdrawpage 	( Alternate drawing page )
4+ DUP EQU linepat 	    ( Current line pattern )
4+ DUP EQU macroptr		( points into the macro/button buffer )
4+ DUP EQU cursenaflag 	( cursor 0 = disabled, 1 = enabled )
4+ DUP EQU cursorflag 		( cursor up / down flag )
4+ DUP EQU cursormode 		( vector to cursor drawing routine )
4+ DUP EQU cspeed      	( cursor speed, blinking )                  
4+ DUP EQU clipflag		( clipping enabled )
4+ DUP EQU eotchar			( End of text character, for macro / evt )
4+ DUP EQU eomchar 		( end of macro/button termination characters )
4+ DUP EQU redirchar 		( Macro redirection character )
4+ DUP EQU enachar 		( port 2 enable character )
4+ DUP EQU dischar 		( port 2 disable character )
4+ DUP EQU monitormode 	( monitor mode enable flag )
4+ DUP EQU tone 			( FREQ of beep )
4+ DUP EQU delcnt			( number continuous deletes )
32 + DUP EQU pad          	( PAD buffer location )
32 +  EQU tcb-end          ( End of tcb - size of )

( GLOBAL NON-INITED VARIABLES ---------------------------------------- )

VARIABLE TPINIT-DONE	( TOUCHPAD HAS BEEN INITIALIZED )
VARIABLE INITIALIZED	( SYSTEM IS INITIALIZED )
12345678 CONSTANT INITFLAG

( index to local variable ---------------------------------------------- )

link       	LOCAL  LINK       	( link to next task )
taskstate  	LOCAL  TASKSTATE  	( state of current task )
basetask   	LOCAL  BASETASK   	( base task CFA )
rpswap     	LOCAL  RPSWAP     	( return pointer on swap )
r0 			LOCAL  R0 			( initial value of parameter stack)       
s0 			LOCAL  S0 			( initial value of return stack)          
uemit      	LOCAL  UEMIT      	( uemit vector )
ukey       	LOCAL  UKEY       	( ukey vector )
u?terminal 	LOCAL  U?TERMINAL 	( u?terminal vector ) 
uabort     	LOCAL  UABORT     	( uabort vector )
priority		LOCAL  PRIORITY		( Task priority, Weight of bid for this tick, )
timer-count	LOCAL  TIMER-COUNT	( timer count, for auto restart )
timer-init		LOCAL  TIMER-INIT	( initial timer count, for auto restart )
out 			LOCAL  OUT 			( output buffer pointer )                 
hld 			LOCAL  HLD 			( holds addr latest char of text )        
base 			LOCAL  BASE 		( current system radix )                  
cdtimer   		LOCAL  CDTIMER		( Non swapped countdown timer )
lastcmd		LOCAL  LASTCMD		( LAST COMMAND FOR ERROR REPORTING )
lasterror		LOCAL  LASTERROR	( LAST ERROR DETECTED )
errorcount		LOCAL  ERRORCOUNT	( NUMBER OF ERRORS DETECTED )
stderr			LOCAL  STDERR		( standard error reporting for emerald )
permission		LOCAL  PERMISSION  	( Permission bits for graphics / extra )
decodetbl		LOCAL  DECODETBL	( command decoder table selected )
drawmode 		LOCAL  DRAWMODE 	( Draw mode vector )
plotmode 		LOCAL  PLOTMODE 	( Plot mode vector )
rectmode      	LOCAL  RECTMODE     ( Rectangle mode for big characters )
polymode      	LOCAL  POLYMODE     ( Rectangle mode for big characters )
charmode 		LOCAL  CHARMODE 	( Character vector for user plotting )
grafmode   	LOCAL  GRAFMODE   	( graphics character mode ena )
errmode   		LOCAL  ERRMODE   	( Terminal emulation error reporting vector )
scrollupvect 	LOCAL  SCROLLUPVECT ( Scrolling up vector for this task )
scrolldnvect 	LOCAL  SCROLLDNVECT ( Scrolling down vector for this task )
lasty 	 		LOCAL  LASTY 	 	( Last y position for drawing )
lastx 	 		LOCAL  LASTX 	 	( Last x position for drawing )
lastchmode 	LOCAL  LASTCHMODE 	( last char mode )
printctrl		LOCAL  PRINTCTRL	( print and tab stop parameters )
ycurs 	 		LOCAL  YCURS 	 	( Y text cursor )
xcurs 	 		LOCAL  XCURS 	 	( X text cursor )
yclpl 	 		LOCAL  YCLPL 	 	( Y clip rectangle Low )
xclpl 	 		LOCAL  XCLPL 	 	( X clip rectangle Low )
yclph 	 		LOCAL  YCLPH 	 	( Y clip rectangle High ) 
xclph 	 		LOCAL  XCLPH 	 	( X clip rectangle High )
ymargl 	 	LOCAL  YMARGL 	 	( Y margin rectangle Low )
xmargl 	 	LOCAL  XMARGL 	 	( X margin rectangle Low )
ymargh 	 	LOCAL  YMARGH 	 	( Y margin rectangle High ) 
xmargh 	 	LOCAL  XMARGH 	 	( X margin rectangle High )
chset 	 		LOCAL  CHSET 	 	( Character set pointer )
charyspace 	LOCAL  CHARYSPACE 	( Character y spacing )
charxspace 	LOCAL  CHARXSPACE 	( Character x spacing )
tabmap			LOCAL  TABMAP		( pointer to tabmap )
yscale			LOCAL  YSCALE		( big character Y scale )
xscale			LOCAL  XSCALE		( big character X scale )
clrpat 		LOCAL  CLRPAT 		( Clear pattern 0=clear ff=white 55 = gray )
fillpat		LOCAL  FILLPAT		( Fill pattern )
fillpat1		LOCAL  FILLPAT1		( Fill pattern 1 )
maskpage 		LOCAL  MASKPAGE 	( Mask page base address for fast draw )
drawpage 		LOCAL  DRAWPAGE 	( Selects page to write to )
displaypage 	LOCAL  DISPLAYPAGE 	( Selects page to write to )
altdrawpage 	LOCAL  ALTDRAWPAGE 	( Alternate drawing page )
linepat 	  	LOCAL  LINEPAT 	    ( Current line pattern )
macroptr		LOCAL  MACROPTR		( points into the macro/button buffer )
cursenaflag 	LOCAL  CURSENAFLAG 	( cursor 0 = disabled, 1 = enabled )
cursorflag 	LOCAL  CURSORFLAG 	( cursor up / down flag )
cursormode 	LOCAL  CURSORMODE 	( vector to cursor drawing routine )
cspeed      	LOCAL  CSPEED       ( cursor speed, blinking )                  
clipflag		LOCAL  CLIPFLAG		( clipping enabled )
eotchar		LOCAL  EOTCHAR		( End of text character, for macro / evt )
eomchar 		LOCAL  EOMCHAR 		( end of macro/button termination characters )
redirchar 		LOCAL  REDIRCHAR 	( Macro redirection character )
enachar 		LOCAL  ENACHAR 		( port 2 enable character )
dischar 		LOCAL  DISCHAR 		( port 2 disable character )
monitormode 	LOCAL  MONITORMODE 	( monitor mode enable flag )
tone 			LOCAL  TONE 		( FREQ of beep )
delcnt			LOCAL  DELCNT		( number continuous deletes )
pad          	LOCAL  PAD          ( PAD buffer location )

( Global Variables ---------------------------------------------------- )
( system variables and constants ----------------------------------------- )

EVEN FORTH

VARIABLE #TIB 			        ( length of input stream in TIB )         
VARIABLE LIMIT					( dp limit )                                        
VARIABLE NO-SKIP       		( <>0 if special WORD for ." etc)      
VARIABLE DP			 		( dictionary pointer )
VARIABLE SWITCH				( dip switch, read at cold boot )
VARIABLE COMLOCK				( Communications port output lock )

( communications interrupt structure )

VARIABLE COMINSIG 	            ( PID for wait SERIAL IN ) 
VARIABLE TAIL			 	    ( input buffer, queue tail relative )
VARIABLE HEAD 			        ( input buffer, queue head relative )
VARIABLE QUEBUF				( quebuf head pointer )
VARIABLE QUEBUFSIZE			( quebuf size )
VARIABLE INSTOPPED 	  		( serial input stopped )
VARIABLE BREAKFLAG 			( break flag, @ interrupt handler )
VARIABLE OUTSTOPPED 	 		( serial output stopped )

( Aux port interrupt structure  )

VARIABLE AUXINSTOPPED 	        ( aux serial input stopped )
VARIABLE AUXOUTSTOPPED 	 	( aux serial output stopped )
VARIABLE AUXINSIG 	            ( PID for wait SERIAL IN ) 
VARIABLE AUXTAIL 		  	    ( aux serial buffer, queue tail relative )
VARIABLE AUXHEAD 		  	    ( aux serial buffer, queue head relative )
VARIABLE AUXBUF				( quebuf head pointer )
VARIABLE AUXBUFSIZE	 		( quebuf size )
VARIABLE AUXBREAKFLAG 		    ( break flag, @ interrupt handler )

COMPILER? .IF                                                  
VARIABLE VOC-LINK       ( ptr to top of vocab chain )          
VARIABLE LAST           ( nfa most recent definition )         
VARIABLE CONTEXT        ( 1st vocab in search order )          
VARIABLE CURRENT        ( compilation vocabulary )             
VARIABLE STATE       	( <>0 if compiling )                  
VARIABLE >IN         	( input stream pointer )              
VARIABLE CSP         	( stack ptr, compiler security )      
VARIABLE DPL         	( decimal places, input conversion )  
VARIABLE SPAN        	( length of last input via EXPECT )   
VARIABLE LASTDP 		( LAST DP ADDRESS )


( runtime routines ------------------------------------------------- )

FORTH                                                          
                                                               
L: CLD1  ] COLD [                                              
                                                               
( runtime routines                               01:30 04/21/92 )
                                                               
PROC does>  IP A0 MOVEA,       ( runtime for DOES> )
            (RP)+ IP MOVE,     ( get new IP )
            A0 -(RP) MOVE,     ( save old IP )
            2 # IP ADDQ,       ( ALIGN  does> , JSR, )
            4 # W  ADDQ,       ( push BODY address of )
            W -(SP) MOVE,      ( word being executed )
            NEXT, END-PROC                                     

                                                               
PROC nest   IP -(RP) MOVE,  4 d(W) IP LEA,   NEXT,  END-PROC   
PROC var    4 d(W) -(SP) MOVE,  ( ROM version)  NEXT, END-PROC 
PROC create 4 # W ADDQ,   W -(SP) MOVE,  NEXT,   END-PROC      
PROC const  4 d(W) -(SP) MOVE,  NEXT,   END-PROC               
PROC 2const 8 d(W) -(SP) MOVE,   4 d(W) -(SP) MOVE,            
            NEXT,   END-PROC                                   
-HEADERS
                                                               
EVEN                                                           
L: vocab    ASSEMBLER  does> , JSR,   FORTH EVEN               
            COMPILER? .IF    ] 0E + @ CONTEXT ! EXIT [         
                      .ELSE  ] EXIT [  .THEN                   

( runtime routines  ------------------------------------------------------ )
                                                               
: litq      R@ DUP C@ 1+ R> + ALIGN >R ;                       
  
: abortq        
				UABORT PERFORM ;

: uabortq    SWAP  ( get flag )                                 
            IF     CR CR ASCII " EMIT                          
                   HERE COUNT TYPE  ASCII " EMIT               
                   SPACE SPACE COUNT TYPE CR ABORT             
            ELSE   DROP THEN ;                                 
                                                               
: dotq      COUNT TYPE ;                                       
                                                               
COMPILER? .IF                                                  
                                                               
: runtime   LAST @ NAME> ! ;                                   
                                                               
: ;code     R> LAST @ NAME> ! ;                                
                                                               
.THEN                                                          
                                                               

CODE lit    (IP)+ -(SP) MOVE,   NEXT,  END-CODE                
                                                               

CODE dlit   (IP)+ -(SP) MOVE, (IP)+ -(SP) MOVE,   NEXT,  END-CODE                
                                                               
( limit start --- )                                            

CODE do    (SP)+ D0 MOVE,                                     
           (SP)+ D1 MOVE,                                     
L: (do1  	(IP)+ -(RP) MOVE,       ( push exit address)       
           80000000 # D2 MOVE,                                
           D1 D2 SUB,                                         
           D2 -(RP) MOVE,          ( push limit)              
           D2 D0 ADD,                                         
           D0 -(RP) MOVE,          ( start+difference)        
           NEXT,  
END-CODE                                    

( limit start --- )                                            

CODE ?do    (SP)+ D0 MOVE,                                     
            (SP)+ D1 MOVE,                                     
            D0 D1 CMP,                                         
            (do1 BNE,                                          
            (IP) IP MOVE,                                      
            NEXT,  
END-CODE                                    

                                                               
CODE leave  8 # RP ADDQ,   (RP)+ IP MOVE,                      
            NEXT,  
END-CODE                                    
                                                               

CODE loop  1 # (RP) ADDQ,   
			loop1 BVS,                        
           (IP) IP ADDA,
			NEXT,                             
L: loop1 	0C # RP ADD,    
			4 # IP ADDQ,                       
           NEXT,  
END-CODE                                    
                                                               

CODE +loop (SP)+ D0 MOVE,   
			D0 (RP) ADD,                      
           loop1 BVS,       
			(IP) IP ADDA,                     
           NEXT,  
END-CODE                                    

                                                               
CODE branch (IP) IP ADDA,   NEXT,  END-CODE                    
                                                               

CODE 0branch  	
			(SP)+ TST,
			1$ BNE,                  
           (IP) IP ADDA,   
			NEXT,                              
1$: 		4 # IP ADDQ,    
			NEXT,  
END-CODE                    

CODE +branch  	
			(SP)+ TST,
			1$ BGE,                  
           (IP) IP ADDA,   
			NEXT,                              
1$: 		4 # IP ADDQ,    
			NEXT,  
END-CODE                    

EXTENSIONS .IF

CODE of     
			(SP)+ D0 MOVE,   
			(SP) D0 CMP,   
			1$ BNE,            
           4 # SP ADDQ,   
			4 # IP ADDQ,   
			NEXT,                
1$:    	(IP) IP ADDA,                 
			NEXT,  
END-CODE      
.THEN
                                                               

CODE unnest (RP)+ IP MOVE,   NEXT,  END-CODE                   

HEADERS
                                                               
( digit> >digit   									01:30 04/21/92 )
                                                               
( char base --- FALSE | value TRUE )                           

CODE DIGIT>
			(SP)+ D0 MOVE,    
			(SP)+ D1 MOVE,                   
           0 # D2 MOVEQ,     
			30 # D1 SUBI,        (  < "0"   ? )
           2$ BMI,           
			0A # D1 CMPI,        (  "0"-"9" ? )
           1$ BMI,           
			7 # D1 SUBQ,         (  >= "A " ? )
           0A # D1 CMPI,     
			2$ BMI,        (  < "A" & > "9" ? )
1$: 		D0 D1 B. CMP,     
			2$ BGE,              (  >= base ? )
           1 # D2 SUBQ,      
			D1 -(SP) MOVE,                   
2$: 		D2 -(SP) MOVE,    
			NEXT,  
END-CODE                  
                                                               
( n --- ASCII-char; n < 36 )                                   

CODE >DIGIT
			(SP)+ D0 MOVE,    
			30 # D0 ADDI,                    
           3A # D0 CMPI,     
			1$ BMI,    
			7 # D0 ADDQ,          
1$: 		D0 -(SP) MOVE,    
			NEXT,  
END-CODE                  

( toggle count /string                           01:30 04/21/92 )
                                                               
( addr b --- )												 

CODE TOGGLE 
			(SP)+ D0 MOVE,   
			(SP)+ A0 MOVE,
           D0 (A0) B. EOR,   
			NEXT, 
END-CODE
												               
( addr1 --- addr2 count )

CODE COUNT  
			D0 CLR,   
			(SP) A0 MOVE,   
			(A0) D0 B. MOVE,         
           1 # (SP) ADDQ,   
			D0 -(SP) MOVE,				    
           NEXT,  
END-CODE				                    
                                                               
( addr len n --- addr' len' )                                  

CODE /STRING  
			(SP)+ D0 MOVE,   
			(SP) D0 CMP,                    
           1$ BLE,          
			(SP) D0 MOVE,                     
1$: 		D0 (SP) SUB,     
			D0 4 d(SP) ADD,                   
           NEXT,  
END-CODE                                    

( skip                                           01:30 04/21/92 )
                                                               
( addr len char --- addr' len' )                               

EVEN
( addr len char --- addr' len' )                               
CODE SKIP   (SP)+ D0 MOVE,   (SP)+ D1 MOVE,   3$ BEQ,          
            NO-SKIP , TST,   3$ BNE,   
            (SP)+ A0 MOVE,   1 # D1 SUBQ,                      
       1$:  (A0)+ D0 B. CMP,   D1 1$ DBNE,   D1 EXT,           
            1 # D1 ADDQ,      2$ BEQ,    1 # A0 SUBQ,          
       2$:  A0 -(SP) MOVE,                                     
       3$:  D1 -(SP) MOVE,  NEXT,   END-CODE                   
                                                               
( scan                                           01:30 04/21/92 )
                                                               
( addr len char --- addr' len' )                               
EVEN

CODE SCAN   (SP)+ D0 MOVE,   (SP)+ D1 MOVE,   3$ BEQ,          
            (SP)+ A0 MOVE,   1 # D1 SUBQ,                      
       1$:  (A0)+ D0 B. CMP,   D1 1$ DBEQ,   D1 EXT,           
            1 # D1 ADDQ,      2$ BEQ,    1 # A0 SUBQ,          
       2$:  A0 -(SP) MOVE,                                     
       3$:  D1 -(SP) MOVE,   NEXT,  END-CODE                   

                                                               
( search dictionary thread                       01:30 04/21/92 )
COMPILER? .IF                                                  
( call   A0 = nfa dictionary            A1 = addr input         )
( return D0 = CFA or zero if no match   A1 = addr input         )
(        D1 = length byte               A2 is destroyed         )
EVEN
L: SCH-THREAD  ASSEMBLER                                       
            D0 CLR,   (A0)+ D0 B. MOVE,   D0 D1 MOVE,          
            03F # D0 ANDI,   A1 A2 MOVE,  ( save -> str)       
            (A1)+ D0 B. CMP, ( length?)  2$ BNE,  1 # D0 SUBQ, 
   1$:      (A0)+ (A1)+ B. CMPM,   D0 1$ DBNE,   2$ BNE,       
            A2 A1 MOVE,   A0 D0 MOVE,   4 # D0 ADDQ,   RTS,    
   2$:      A2 A1 MOVE,  01F # D0 ANDI,  D0 A0 ADD,            
            (A0) D0 MOVE,   D0 A0 MOVE,   SCH-THREAD BNE,      
            D0 CLR,  RTS,  FORTH                               
.THEN                                                          
                                                               
( dictionary search                              01:30 04/21/92 )
                                                               
( -1 ^thread1...^threadn ^str --- cfa len-byte | ^str FALSE )  
EVEN

CODE find   (SP)+ A1 MOVE,                           ( A1 -> st )
        1$: (SP)+ A0 MOVE,   -1 # A0 CMPA,   5$ BEQ,           
            (SP)  A0 CMPA,   1$ BEQ,           ( skip duplicate )
            (A0)  A0 MOVE,   1$ BEQ,         ( skip zero thread )
            SCH-THREAD BSR,                                    
            0 # A0 CMPA,     1$ BEQ,                           
        2$: -1 # (SP)+ CMPI,  2$ BNE,             ( drop thread )
            D0 -(SP) MOVE,   D1  -(SP) MOVE,   NEXT,           
        5$: A1 -(SP) MOVE,   0 # -(SP) MOVE,   NEXT,           
            END-CODE                                           
                                                               
( um*                                            01:30 04/21/92 )
68020? 68332? OR NOT .IF                                       
( D0 D1 * D2 D3 = D2 D1 )                                      
EVEN
PROC um*    D1 D4 W. MOVE, 	D3 D4 W. OR, 1$  BNE,               
            D2 D0 W. MULU,   	0 # D2 MOVEQ,      ( 16-bit ok     )
            D0 D1 MOVE, 		RTS,                                   
        1$: D0 D4 MOVE,                     ( 32-bit needed     )
            D2 D4 W. MULU,     D3 D0 W. MULU,                  
            D1 D2 W. MULU,     D3 D1 W. MULU,                  
            D4 D5 W. MOVE,  	D4 W. CLR,  D4 SWAP,  0 # D3 MOVE, 
            D2 D4 L. ADD,   	D3 D3 W. ADDX, D0 D4 L. ADD,       
            D4 D2 W. MOVE,  	D2 SWAP,       D5 D2 W. MOVE,      
            D4 W. CLR,      	D4 D3 W. ADDX,                     
            D3 SWAP,  			D4 SWAP,  
			 D3 D1 L. ADD,  	D4 D1 L. ADDX,  
            D2 D1 EXG,      	RTS, END-PROC                      
.THEN                                                          
( um*                                            01:30 04/21/92 )
                                                               
68020? 68332? OR NOT .IF                                       
                                                               
( u1 u2 --- ud )                                               

CODE UM*    (SP)+ D1 W. MOVE,      (SP)+ D0 W. MOVE,           
            (SP)+ D3 W. MOVE,      (SP)+ D2 W. MOVE,           
            um* W. BSR,                                        
            D1 -(SP) L. MOVE,      D2 -(SP) L. MOVE,           
            NEXT, END-CODE                                     
                                                               
.THEN                                                          

                                                               
                                                               
( m*                                             01:30 04/21/92 )
                                                               
68332? 68020? OR NOT .IF                                       
                                                               
PROC m*     D1 W. TST, D6 SMI, 2$ BPL,  ( DO SIGN EXTEND )
	 		 D0 W. NEG, D1 W. NEGX,  	 ( NEGATE D0 / D1 )
    2$:     D3 W. TST, 	 			 ( FIX - D5 CLOBBERED AT UM* )
	 		 D7 SMI, 3$ BPL, 
	 		 D2 W. NEG, D3 W. NEGX,  
    3$:     um* W. BSR, 
	 		 D6 D7 B. EOR, 4$ BEQ, 
			 D1 NEG, D2 NEGX, 
    4$:     RTS, END-PROC                                      
                                                               
.THEN                                                          

( m* *                                           01:30 04/21/92 )
                                                               
68332? 68020? OR NOT .IF                                       
                                                               
( n1 n2 --- d )                                                

CODE M*     (SP)+ D1 W. MOVE,  ( MSW )     (SP)+ D0 W. MOVE,  ( LSW )          
            (SP)+ D3 W. MOVE,  ( MSW )     (SP)+ D2 W. MOVE,  ( LSW )                   
            m* W. BSR,                                         
            D1 -(SP) L. MOVE,  ( LSW )     D2 -(SP) L. MOVE,  ( MSW )         
            NEXT,   END-CODE                                   
                                                               
( n1 n2 --- n3 )                                               
: *         M* DROP ;                                          
                                                               
.THEN                                                          
                                                               
( um* m* *                                       01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               

CODE UM*    (SP)+ D0 MOVE,  (SP)+ D1 MOVE,                     
            D0 { D2 D1 } L. MULU,                              
            D1 -(SP) MOVE,   D2 -(SP) MOVE,  NEXT, END-CODE    
                                                               

CODE M*     (SP)+ D0 MOVE,  (SP)+ D1 MOVE,                     
            D0 { D2 D1 } L. MULS,                              
            D1 -(SP) MOVE,   D2 -(SP) MOVE,  NEXT, END-CODE    
                                                               

CODE *      (SP)+ D0 MOVE,  (SP)+ D1 MOVE,                     
            D0 { D2 D1 } L. MULS,                              
            D1 -(SP) MOVE,   NEXT, END-CODE                    
                                                               
.THEN                                                          
( um/mod                                         01:30 04/21/92 )
68020? 68332? OR NOT .IF                                       
( ud1 u2 --- urem uquot )                                      

CODE UM/MOD    
		(SP)+ D2 MOVE,   1$ BEQ,                        
       (SP)+ D1 MOVE, 	
		(SP)+ D0 MOVE,                        
       D1 D2 CMP,   		
		2$ BLS,                                   
       01F # D3 W. MOVE,  
		0EF # CCR B. ANDI,  ( X bit = 0)
3$:  	D0 D0 L. ADDX,   	
		D1 D1 L. ADDX,   
		5$ BCC,                    
4$:  	D2 D1 SUB,         
		010 # CCR B. ORI,   ( X bit = 1)
     	3$ D3 DBF,   		
		6$ BRA,                                   
5$:  	D1 D2 CMP,   		
		4$ BLS,   
		0EF # CCR B. ANDI,  
		3$ D3 DBF,  
6$:  	D0 D0 L. ADDX,   	
		D1 -(SP) MOVE,   
		D0 -(SP) MOVE,   
		NEXT,  
2$:  	-8 # SP ADDA,                                          
1$:  	-1 # D0 MOVEQ,                                         
       D0 (SP) MOVE,   	
		D0 4 d(SP) MOVE,   
		NEXT,  END-CODE     
.THEN                                                          
( um/mod                                         01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               
( ud1 u2 --- urem uquot )                                      

CODE UM/MOD (SP)+ D0 MOVE,                      ( divisor       )
            (SP)+ D2 MOVE,  (SP)+ D1 MOVE,      ( dividend      )
            D0 { D2 D1 } L. DIVU,               ( 64/32         )
            D2 -(SP) MOVE,   D1 -(SP) MOVE,                    
            NEXT,  END-CODE                                    
.THEN                                                          
                                                               
( d n --- rem dquot ; used only by "#" )                       
: MU/MOD    >R 0 R@ UM/MOD  R> SWAP >R UM/MOD  R> ;            
                                                               
( m/mod                                          01:30 04/21/92 )
68020? 68332? OR NOT .IF                                       

( D0 divisor  D2:D1 H:L dividend --> D1: quotient D2: remainder )

PROC m/mod  D0 D4 L. MOVE,     1$ BPL,   D0 L. NEG,                    
        1$: D2 D5 L. MOVE,     2$ BPL,   D1 L. NEG,   D2 L. NEGX,         
        2$: 0EF # CCR B. ANDI, 20 # D3 MOVEQ,   4$ BRA,  
        3$: D2 D2 L. ADDX,     D0 D2 L. SUB,                           
            4$ BCC,            D0 D2 L. ADD,                           
        4$: D1 D1 L. ADDX,     D3 3$ DBF,   D1 L. NOT,                 
            D5 L. TST,         5$ BPL,      D2 L. NEG,                 
        5$: D4 D5 L. EOR,      6$ BPL,      D1 L. NEG,                 
            D2 L. TST,         6$ BEQ,                              
            D4 D2 L. ADD,      1 # D1 L. SUBQ,                         
        6$: RTS,  END-PROC                                     
.THEN                                                          
(  m/mod /mod /                                  01:30 04/21/92 )
68020? 68332? OR NOT .IF                                       
( d n --- rem quot )                                           

CODE M/MOD  (SP)+ D0 MOVE,                      ( divisor       )
            (SP)+ D2 MOVE,  (SP)+ D1 MOVE,      ( dividend      )
            m/mod BSR,   D2 -(SP) MOVE,   D1 -(SP) MOVE,       
            NEXT,   END-CODE                                   
                                                               
( n1 n2 --- remainder quotient )                               

CODE /MOD   (SP)+ D0 MOVE,   (SP)+ D1 MOVE,   
            D2 SMI,  D2 W. EXT,  D2 EXT,        
            m/mod W. BSR,   
            D2 -(SP) MOVE,   D1 -(SP) MOVE,   NEXT,  END-CODE  
                                                               
( n1 n2 --- quotient )                                         

CODE /      (SP)+ D0 MOVE,   (SP) D1 MOVE,   
            D2 SMI,  D2 W. EXT,  D2 EXT,        
            m/mod W. BSR,   
            D1 (SP)  MOVE,   NEXT,  END-CODE                   
.THEN                                                          
(  m/mod                                         01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               
( d n --- rem quot )                                           

CODE M/MOD  (SP)+ D0 MOVE,                             ( divisor )
            (SP)+ D2 MOVE,  (SP)+ D1 MOVE,            ( dividend )
            D0 { D2 D1 } L. DIVS,  ( D2:D1/D0 -> D2 rem, D1 quotent )
            D0 D4 MOVE,  D2 D4 EOR,  1$ BMI,                   
            D2 -(SP) MOVE,   D1 -(SP) MOVE,   NEXT,            
        1$: D2 TST,  2$ BEQ,                                   
            1 # D1 SUBQ,   D0 D2 ADD,   ( floor quot, adjust remainder )
        2$: D2 -(SP) MOVE,   D1 -(SP) MOVE,                    
            NEXT,   END-CODE                                   
                                                               
.THEN                                                          
                                                               
(  /mod                                          01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               
( n1 n2 --- rem quot )                                         

CODE /MOD   (SP)+ D0 MOVE,                             ( divisor )
            (SP)+ D1 MOVE,                   ( dividend low half )
            D2 SMI,  D2 EXTB,             ( sign extend dividend )
            D0 { D2 D1 } L. DIVS,  ( D2:D1/D0 -> D2 rem, D1 quotent )
            D0 D4 MOVE,  D2 D4 EOR,  1$ BMI,                   
            D2 -(SP) MOVE,   D1 -(SP) MOVE,   NEXT,            
        1$: D2 TST,  2$ BEQ,                                   
            1 # D1 SUBQ,   D0 D2 ADD,   ( floor quot, adjust remainder )
        2$: D2 -(SP) MOVE,   D1 -(SP) MOVE,                    
            NEXT,   END-CODE                                   
                                                               
.THEN                                                          
(  /                                             01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               
( n1 n2 --- rem quot )                                         

CODE /      (SP)+ D0 MOVE,                             ( divisor )
            (SP)+ D1 MOVE,                   ( dividend low half )
            D2 SMI,  D2 EXTB,             ( sign extend dividend )
            D0 { D2 D1 } L. DIVS,  ( D2:D1/D0 -> D2 rem, D1 quotent )
            D0 D4 MOVE,  D2 D4 EOR,  1$ BMI,                   
            D1 -(SP) MOVE,   NEXT,                             
        1$: D2 TST,  2$ BEQ,                                   
            1 # D1 SUBQ,                        ( floor quotient )
        2$: D1 -(SP) MOVE,  NEXT,   END-CODE                   
                                                               
.THEN                                                          
                                                               
( + - 1+ 2+ 1- 2- 4+ 4-                          01:30 04/21/92 )


CODE +      (SP)+ D0 MOVE,   D0 (SP) ADD,   NEXT,  END-CODE    

CODE -      (SP)+ D0 MOVE,   D0 (SP) SUB,   NEXT,  END-CODE    
                                                               

CODE 1+     1 # (SP) ADDQ,   NEXT,  END-CODE                   

CODE 1-     1 # (SP) SUBQ,   NEXT,  END-CODE                   
                                                               

CODE 2+     2 # (SP) ADDQ,   NEXT,  END-CODE                   

CODE 2-     2 # (SP) SUBQ,   NEXT,  END-CODE                   


CODE 4+     4 # (SP) ADDQ,   NEXT,  END-CODE                   

CODE 4-     4 # (SP) SUBQ,   NEXT,  END-CODE                   

-HEADERS

CODE 3+     3 # (SP) ADDQ,   NEXT,  END-CODE                   
CODE 5+     5 # (SP) ADDQ,  NEXT,   END-CODE                
CODE 6+     6 # (SP) ADDQ,  NEXT,   END-CODE                
CODE 8+     8 # (SP) ADDQ,  NEXT,   END-CODE
CODE 8-     8 # (SP) SUBQ,  NEXT,   END-CODE                
CODE 9+     9 # (SP) ADDI,  NEXT,   END-CODE
CODE 10+    0A # (SP) ADDI,  NEXT,   END-CODE
CODE 12+    0C # (SP) ADDI,  NEXT,   END-CODE

EXTENSIONS .IF

CODE 3-     3 # (SP) SUBQ,   NEXT,  END-CODE                   
CODE 5-     5 # (SP) SUBQ,  NEXT,   END-CODE                
CODE 6-     6 # (SP) SUBQ,  NEXT,   END-CODE                
CODE 7+     7 # (SP) ADDQ,  NEXT,   END-CODE                
CODE 7-     7 # (SP) SUBQ,  NEXT,   END-CODE                
CODE 9-     9 # (SP) SUBI,  NEXT,   END-CODE                
CODE 10-    0A # (SP) SUBI,  NEXT,   END-CODE                
CODE 11+    0B # (SP) ADDI,  NEXT,   END-CODE
CODE 11-    0B # (SP) SUBI,  NEXT,   END-CODE                
CODE 12-    0C # (SP) SUBI,  NEXT,   END-CODE                
CODE 13+    0D # (SP) ADDI,  NEXT,   END-CODE
CODE 13-    0D # (SP) SUBI,  NEXT,   END-CODE                
CODE 14+    0E # (SP) ADDI,  NEXT,   END-CODE
CODE 14-    0E # (SP) SUBI,  NEXT,   END-CODE                
CODE 15+    0F # (SP) ADDI,  NEXT,   END-CODE
CODE 15-    0F # (SP) SUBI,  NEXT,   END-CODE                
CODE 16+    10 # (SP) ADDI,  NEXT,   END-CODE
CODE 16-    10 # (SP) SUBI,  NEXT,   END-CODE                

CODE 3*        (SP) D0 MOVE,  
               1 # D0 ASL,		( * 2 )                     
               D0 (SP) ADD,   NEXT, END-CODE                  


CODE 6*        (SP) D0 MOVE,   1 # D0 ASL,		( * 2 )                     
				D0 D1 L. MOVE,  1 # D0 ASL,		( * 4 )
				D1 D0 L. ADD,					( D0 = D0 * 6 )
               D0 (SP) MOVE,   NEXT, END-CODE                  

CODE 11*       (SP) D0 MOVE,   1 # D0 ASL,		( * 2 )                     
				D0 D1 L. MOVE,  2 # D0 ASL,		( * 8 )
				D1 D0 L. ADD,	(SP) D0 L. ADD,	( D0 = D0 * 11 )
               D0 (SP) MOVE,   NEXT, END-CODE                  

CODE 128*       (SP) D0 MOVE,   7 # D0 ASL,                     
                D0 (SP) MOVE,   NEXT, END-CODE                  


CODE 256*       (SP) D0 MOVE,   8 # D0 ASL,                     
                D0 (SP) MOVE,   NEXT, END-CODE                  


CODE 256/         (SP) D0 L. MOVE, 8 # D0 L. ASR,                 
                D0 (SP) L. MOVE, NEXT,   END-CODE               

CODE 8/         (SP) D0 L. MOVE, 3 # D0 L. ASR,                 
                D0 (SP) L. MOVE, NEXT,   END-CODE               

.THEN

( 2* 4* 2/ 4/                                    01:30 04/21/92 )

HEADERS

CODE 2*     (SP) D0 MOVE,   D0 (SP) ADD,   NEXT,   END-CODE    
                                                               

CODE 4*     (SP) D0 MOVE,   2 # D0 ASL,                        
            D0 (SP) MOVE,   NEXT,   END-CODE                   
                                                               

CODE 2/     (SP) D0 MOVE,   1 # D0 ASR,                        
            D0 (SP) MOVE,   NEXT,   END-CODE                   
                                                               

CODE 4/     (SP) D0 MOVE,   2 # D0 ASR,                        
            D0 (SP) MOVE,   NEXT,   END-CODE                   

( 8* 16* 64* 80* 8/ 16/ 64/ 	)


CODE NIBBLE
				0F # (SP) AND,
				NEXT, END-CODE

CODE 8*         (SP) D0 MOVE,   3 # D0 ASL,                     
                D0 (SP) MOVE,   NEXT, END-CODE                  


CODE 10*       (SP) D0 MOVE,   1 # D0 ASL,		( * 2 )                     
				D0 D1 L. MOVE,  2 # D0 ASL,		( * 8 )
				D1 D0 L. ADD,					( D0 = D0 * 10 )
               D0 (SP) MOVE,   NEXT, END-CODE                  

CODE 0C*       (SP) D0 MOVE,   2 # D0 ASL,		( * 4 )                     
				D0 D1 L. MOVE,  1 # D0 ASL,		( * 8 )
				D1 D0 L. ADD,					( D0 = D0 * 12 )
               D0 (SP) MOVE,   NEXT, END-CODE                  

CODE 16*        (SP) D0 MOVE,   4 # D0 ASL,                     
                D0 (SP) MOVE,   NEXT, END-CODE                  


CODE 64*       (SP) D0 MOVE,   6 # D0 ASL,                     
                D0 (SP) MOVE,   NEXT, END-CODE                  


CODE 80*       (SP) D0 MOVE,   4 # D0 ASL,		( * 16 )                     
				D0 D1 L. MOVE,  2 # D0 ASL,		( * 64 )
				D1 D0 L. ADD,					( D0 = D0 * 80 )
               D0 (SP) MOVE,   NEXT, END-CODE                  



CODE 16/         (SP) D0 L. MOVE, 4 # D0 L. ASR,                 
                D0 (SP) L. MOVE, NEXT,   END-CODE               

( abs max min negate s>d                         01:30 04/21/92 )
                                                               

CODE NEGATE (SP) NEG,   NEXT,   END-CODE                       
                                                               

CODE S>D    D0 CLR,   (SP) TST,   1$ BPL,   1 # D0 SUBQ,       
        1$: D0 -(SP) MOVE,   NEXT,   END-CODE                  
                                                               

CODE ABS    (SP) TST,   1$ BPL,   (SP) NEG,                    
        1$: NEXT,  END-CODE                                    
                                                               

CODE MAX    (SP)+ D0 MOVE,   (SP) D0 CMP,   1$ BLT,            
            D0 (SP)  MOVE,                                     
        1$: NEXT,  END-CODE                                    

CODE MIN    (SP)+ D0 MOVE,   (SP) D0 CMP,   1$ BGT,            
            D0 (SP)  MOVE,                                     
        1$: NEXT,  END-CODE                                    


( dnegate dabs                                   01:30 04/21/92 )
                                                               

CODE DNEGATE  4 d(SP) NEG,   (SP) NEGX,   NEXT,  END-CODE      
                                                               
( DABS is needed by D.R                                         )

CODE DABS   (SP) TST,   1$ BPL,                                
            4 d(SP) NEG,   (SP) NEGX,                          
        1$: NEXT,  END-CODE                                    


( d+ d-                                          01:30 04/21/92 )
                                                               
DOUBLES? COMPILER? OR .IF                                      

CODE D+     (SP)+ D0 MOVE,    (SP)+ D1 MOVE,                   
            D1 4 d(SP) ADD,   (SP)  D1 MOVE,                   
            D1 D0 L. ADDX,   D0 (SP) MOVE,   NEXT,  END-CODE      
.THEN                                                          
                                                               
DOUBLES? .IF                                                   

CODE D-     (SP)+ D0 MOVE,    (SP)+ D1 MOVE,                   
            D1 4 d(SP) SUB,   (SP)  D1 MOVE,                   
            D1 D0 SUBX,   D0 (SP) MOVE,   NEXT,  END-CODE      
.THEN                                                          

                                                               
( d2* d2/                                        01:30 04/21/92 )
                                                               
DOUBLES? EXTENSIONS AND .IF                                                   

CODE D2*    (SP)+ D0 MOVE,   (SP)+ D1 MOVE,                    
            1 # D1 ASL,   1 # D0 ROXL,                         
            D1 -(SP) MOVE,   D0 -(SP) MOVE,                    
            NEXT,   END-CODE                                   
                                                               

CODE D2/    (SP)+ D0 MOVE,   (SP)+ D1 MOVE,                    
            1 # D0 ASR,   1 # D1 ROXR,                         
            D1 -(SP) MOVE,   D0 -(SP) MOVE,                    
            NEXT,   END-CODE                                   
( d4* d4/                                        01:30 04/21/92 )
                                                               

CODE D4*    (SP)+ D0 MOVE,   (SP)+ D1 MOVE,                    
            1 # D1 ASL,   1 # D0 ROXL,                         
            1 # D1 ASL,   1 # D0 ROXL,                         
            D1 -(SP) MOVE,   D0 -(SP) MOVE,                    
            NEXT,   END-CODE                                   
                                                               

CODE D4/    (SP)+ D0 MOVE,   (SP)+ D1 MOVE,                    
            1 # D2 ASR,   1 # D1 ROXR,                         
            1 # D2 ASR,   1 # D1 ROXR,                         
            D1 -(SP) MOVE,   D0 -(SP) MOVE,                    
            NEXT,   END-CODE                                   
.THEN                                                          

: CRESET  ( 8b addr --)  TUCK C@ SWAP NOT AND SWAP C! ;        
                                                               
( d u --- d )                                                  
: D/          SWAP OVER /MOD >R SWAP UM/MOD                    
              SWAP DROP R> ;                                   
                                                               
 
( u --- lo-byte hi-byte ; equiv to 100 /MOD )                   

CODE SPLIT      (SP)+ D0 MOVE,
                0 # D1 MOVEQ, D0 D1 B. MOVE,                    
                D1 -(SP) MOVE, 8 # D0 W. ASR,                   
                FF # D0 ANDI, D0 -(SP) MOVE, NEXT, END-CODE     

( lo-byte hi-byte --- u ; equiv to 8 SHIFT OR )                 

CODE COMBINE    (SP)+ D0 MOVE, 8 # D0 ASL,                      
                D0 (SP) OR, NEXT, END-CODE                      

( wsplit wcombine                            RTE 01:30 04/21/92)

( u --- lo-wd hi-wd )

CODE WSPLIT     0 # D0 MOVEQ,
                (SP) W. D0 MOVE, (SP) W. CLR,                   
                D0 -(SP) MOVE, NEXT, END-CODE                   

( lo-word hi-word --- u )

CODE WCOMBINE   (SP)+ D0 MOVE, D0 (SP) W. MOVE, NEXT, END-CODE  


( shl16 shr16                                RTE 01:30 04/21/92)
                                                                
CODE SHL16     ( n -- n * 2^16 )
               (SP) D0 MOVE,
               D0 SWAP, D0 W. CLR,                             
               D0 (SP) MOVE, NEXT, END-CODE                    

CODE SHR16     ( n -- n / 2^16 )
               (SP) D0 MOVE,
               D0 W. CLR, D0 SWAP,                             
               D0 (SP) MOVE, NEXT, END-CODE                    

: HTOB	
		30 -	( Convert to 0-9 # )
		DUP 9 > IF 7 - THEN
		DUP 0< OVER 0F > OR	( return valid flag )
;
       
                                                               
( and or xor not                                 01:30 04/21/92 )
                                                               

CODE AND    (SP)+ D0 MOVE,   D0 (SP) AND,  NEXT,  END-CODE     
                                                               

CODE OR     (SP)+ D0 MOVE,   D0 (SP) OR,   NEXT,  END-CODE     
                                                               

CODE XOR    (SP)+ D0 MOVE,   D0 (SP) EOR,  NEXT,  END-CODE     
                                                               

CODE NOT    (SP) NOT,   NEXT, END-CODE                         
                                                               
                                                               
( = < >                                          01:30 04/21/92 )
68020? 68332? OR NOT .IF                                       
                                                               

CODE =      (SP)+ (SP)+ CMPM,   D0 SEQ,   D0 W. EXT,           
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        

CODE <      (SP)+ (SP)+ CMPM,   D0 SLT,   D0 W. EXT,           
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        

CODE >      (SP)+ (SP)+ CMPM,   D0 SGT,   D0 W. EXT,           
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
                                                               

CODE U<     (SP)+ (SP)+ CMPM,   D0 SCS,   D0 W. EXT,           
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        

CODE U>     (SP)+ (SP)+ CMPM,   D0 SCC,   D0 W. EXT,           
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
.THEN                                                          
                                                               
( = < >                                          01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               

CODE =      (SP)+ (SP)+ CMPM,   D0 SEQ,   D0 EXTB,             
            D0 -(SP) MOVE,   NEXT,   END-CODE                  

CODE <      (SP)+ (SP)+ CMPM,   D0 SLT,   D0 EXTB,             
            D0 -(SP) MOVE,   NEXT,   END-CODE                  

CODE >      (SP)+ (SP)+ CMPM,   D0 SGT,   D0 EXTB,             
            D0 -(SP) MOVE,   NEXT,   END-CODE                  
                                                               

CODE U<     (SP)+ (SP)+ CMPM,   D0 SCS,   D0 EXTB,             
            D0 -(SP) MOVE,   NEXT,   END-CODE                  

CODE U>     (SP)+ (SP)+ CMPM,   D0 SCC,   D0 EXTB,             
            D0 -(SP) MOVE,   NEXT,   END-CODE                  
.THEN                                                          
                                                               
( 0< 0= 0> 0<>                                   01:30 04/21/92 )
68020? 68332? OR NOT .IF                                       
                                                               

CODE 0<     (SP)+ TST,   D0 SMI,   D0 W. EXT,                  
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
                                                               

CODE 0=     (SP)+ TST,   D0 SEQ,   D0 W. EXT,                  
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
                                                               

CODE 0>     (SP)+ TST,   D0 SGT,   D0 W. EXT,                  
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
                                                               

CODE 0>=    (SP)+ TST,   D0 SGE,   D0 W. EXT,                  
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
                                                               
CODE 0<=    (SP)+ TST,   D0 SLE,   D0 W. EXT,                  
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        

CODE 0<>    (SP)+ TST,   D0 SNE,   D0 W. EXT,                  
            D0 EXT,   D0 -(SP) MOVE,   NEXT,   END-CODE        
                                                               
.THEN                                                          
( 0< 0= 0> 0<>                                   01:30 04/21/92 )
68020? 68332? OR .IF                                           
                                                               

CODE 0<     (SP)+ TST,   D0 SMI,   D0 EXTB,                    
            D0 -(SP) MOVE,   NEXT,   END-CODE                  
                                                               

CODE 0=     (SP)+ TST,   D0 SEQ,   D0 EXTB,                    
            D0 -(SP) MOVE,   NEXT,   END-CODE                  
                                                               

CODE 0>     (SP)+ TST,   D0 SGT,   D0 EXTB,                    
            D0 -(SP) MOVE,   NEXT,   END-CODE                  
                                                               

CODE 0<>    (SP)+ TST,   D0 SNE,   D0 EXTB,                    
            D0 -(SP) MOVE,   NEXT,   END-CODE                  
                                                               
.THEN  

-HEADERS
( d< d>                                          01:30 04/21/92 )
DOUBLES? EXTENSIONS AND .IF                                                   
                                                               

CODE D<     0 # D0 MOVEQ,                                      
            8  d(SP) D1 MOVE,    (SP) D1 CMP, 1$ BGT,          
            0C d(SP) D1 MOVE, 4 d(SP) D1 CMP, 1$ BGE,          
            -1 # D0 MOVEQ,                                     
    1$:     10 # SP ADDA, D0 -(SP) MOVE, NEXT, END-CODE        
                                                               

CODE D>     0 # D0 MOVEQ,                                      
            8  d(SP) D1 MOVE,    (SP) D1 CMP, 1$ BLT,          
            0C d(SP) D1 MOVE, 4 d(SP) D1 CMP, 1$ BLE,          
            -1 # D0 MOVEQ,                                     
    1$:     10 # SP ADDA, D0 -(SP) MOVE, NEXT, END-CODE        

CODE D=     0 # D0 MOVEQ,                                      
            8  d(SP) D1 MOVE,    (SP) D1 CMP, 1$ BNE,          
            0C d(SP) D1 MOVE, 4 d(SP) D1 CMP, 1$ BNE,          
            -1 # D0 MOVEQ,                                     
      1$:   10 # SP ADDA, D0 -(SP) MOVE, NEXT, END-CODE        
                                                               
: D0=       OR 0= ;                                            
                                                               
.THEN                                                          
                                                               
( d=                                             01:30 04/21/92 )
                                                               
DOUBLES? .IF                                                   

: D0<       NIP 0< ;                                           
                                                               
: DU<       2 PICK OVER XOR 0<                                 
            IF    2DROP D0< 0=  ELSE D- D0<  THEN ;            
.THEN   
HEADERS

( sp@ rp@ sp! rp!                                01:30 04/21/92 )
                                                               
(  --- addr )                                                  

CODE SP@    SP -(SP) MOVE,   NEXT,  END-CODE                   

CODE RP@    RP -(SP) MOVE,   NEXT,  END-CODE                   
                                                               
( addr --- )                                                   

CODE SP!    (SP)+ SP MOVE,   NEXT,  END-CODE                   

CODE RP!    (SP)+ RP MOVE,   NEXT,  END-CODE                   

                                                               
( >r r> r@  i j                                  01:30 04/21/92 )
                                                               
CODE N>R     	(SP)+ D0 MOVE, 1 # D0 SUBQ,
1$: 			(SP)+ -(RP) MOVE, D0 1$ DBRA,
NEXT,  END-CODE            

CODE R>N   	(SP)+ D0 MOVE, 1 # D0 SUBQ,
1$:  			(RP)+ -(SP) MOVE,  D0 1$ DBRA,
NEXT,  END-CODE            

CODE >R     (SP)+ -(RP) MOVE,       NEXT,  END-CODE            

CODE 4>R   (SP)+ -(RP) MOVE,      
			(SP)+ -(RP) MOVE, (SP)+ -(RP) MOVE, (SP)+ -(RP) MOVE,
NEXT,  END-CODE            
                                                               
CODE R>4   (RP)+ -(SP) MOVE,     
			(RP)+ -(SP) MOVE, (RP)+ -(SP) MOVE, (RP)+ -(SP) MOVE,
NEXT,  END-CODE            

CODE R>     (RP)+ -(SP) MOVE,       NEXT,  END-CODE            
                                                               

CODE R@     (RP)  -(SP) MOVE,       NEXT,  END-CODE            


EXTENSIONS .IF
CODE OVERR@     WSIZE d(RP) -(SP) MOVE, NEXT,  END-CODE
.THEN


CODE 2DUPR@     WSIZE d(RP) -(SP) MOVE,          
				 (RP) -(SP) MOVE, NEXT,  END-CODE         

CODE 4DUP   0C d(SP) -(SP) MOVE,  0C d(SP) -(SP) MOVE, 
		   	 0C d(SP) -(SP) MOVE,  0C d(SP) -(SP) MOVE,          
            NEXT,  END-CODE                                    

CODE I      (RP) D0 MOVE,    4 d(RP) D0 SUB,                   
            D0 -(SP) MOVE,          NEXT,  END-CODE            
                                                               

CODE J      0C d(RP) D0 MOVE,   10 d(RP) D0 SUB,               
            D0 -(SP) MOVE,          NEXT,  END-CODE            
                  
( hi-Byte/lo-byte  --- lo/high BIG TO LITTLE ENDIAN SWAP )

EXTENSIONS .IF

CODE SWAB
				(SP) D0 MOVE,
				8 # D0 W. ROL,
				D0 (SP) MOVE,
NEXT, END-CODE

( hi-Byte/lo-byte  --- lo/high BIG TO LITTLE ENDIAN SWAP )

CODE SWAD
				(SP) D0 L. MOVE,
				8 # D0 W. ROL,
				D0 SWAP,
				8 # D0 W. ROL,
				D0 (SP) L. MOVE,
NEXT, END-CODE

CODE SWAPW
				(SP) D0 L. MOVE,
				D0 SWAP,
				D0 (SP) L. MOVE,
NEXT, END-CODE

.THEN

( dup drop swap over rot ?dup                    01:30 04/21/92 )
                                                               

CODE DUP    (SP) -(SP) MOVE,        NEXT,  END-CODE            

CODE NDROP  
           (SP)+ D7 L. MOVE, 2 # D7 L. ASL, D7 SP L. ADDA,	( Fix the stack )
           NEXT,  END-CODE

EXTENSIONS .IF

CODE PSWAP     (SP)+ D7 L. MOVE,          2 # D7 L. ASL,             
				(SP)+ D1 L. MOVE,          2 # D1 L. ASL,             
               0 d(SP, D7) L. D0 MOVE,                         
				0 d(SP, D1) L. D2 MOVE,
               D2 0 d(SP, D7) L. MOVE,                         
				D0 0 d(SP, D1) L. MOVE,
               NEXT,  END-CODE
.THEN


CODE DROP   4 # SP ADDQ,            NEXT,  END-CODE            
                                                               

CODE SWAP   (SP)+ D0 MOVE,   (SP) D1  MOVE,                    
            D0 (SP)  MOVE,   D1 -(SP) MOVE,   NEXT,  END-CODE  
                                                               

CODE OVER   4 d(SP) -(SP) MOVE,     NEXT,  END-CODE            
                                                               
CODE 2PICK  8 d(SP) -(SP) MOVE,     NEXT,  END-CODE            

-HEADERS
CODE 3PICK  0C d(SP) -(SP) MOVE,     NEXT,  END-CODE            
                                                               
EXTENSIONS .IF
CODE 4PICK  10 d(SP) -(SP) MOVE,     NEXT,  END-CODE            
.THEN
HEADERS

CODE ROT    (SP)+ M< D0-D2>M MOVEM,  D1 -(SP) MOVE,            
            D0 -(SP) MOVE,   D2 -(SP) MOVE,  NEXT,  END-CODE   

: -ROT      ROT ROT ;
                                                               

CODE ?DUP   (SP) TST,   1$ BEQ,   (SP) -(SP) MOVE,             
       1$:  NEXT,  END-CODE                                    
( pick nip tuck depth                            01:30 04/21/92 )
                                                               

CODE PICK   (SP)+ D0 MOVE,   2 # D0 ASL,                       
            0 d(SP, D0) -(SP) MOVE,   NEXT,   END-CODE         
                                                               

CODE NIP    (SP)+ (SP) MOVE,          NEXT, END-CODE           
                                                               

CODE TUCK   (SP)+ D0 MOVE,   (SP) D1  MOVE,                    
            D0 (SP)  MOVE,   D1 -(SP) MOVE,   D0 -(SP) MOVE,   
            NEXT,   END-CODE                                   
                                                               

CODE DEPTH  
	ACTIVETASK , A0 L. MOVEA,	( GET ACTIVETASK ADDRESS TO GET LOCALS )
	s0 d(A0) D0 L. MOVE,	   	( GET STACK POSITION )
   SP D0 L. SUB,				( SP - BASE = SIZE )
	2 # D0 ASR,                 ( SIZE / 4 = # ITEMS ON STACK )     
	D0 -(SP) L. MOVE,			( TO STACK )
	NEXT,
END-CODE
                                                               
( roll                                           01:30 04/21/92 )
                                                               

CODE ROLL   (SP)+ D0 MOVE,    2 # D0 ASL,                      
            0 d(SP, D0) A0 LEA,   (A0) D1 MOVE,                
            A0 A1 L. MOVEA,   4 # A0 ADDQ,                     
       1$:  -(A1) -(A0) MOVE,  4 # D0 SUBQ,   1$ BGT,          
            D1 (SP) MOVE,   NEXT,  END-CODE                    

CODE MEMSWAP
		(SP)+ A0 L. MOVEA,
		(SP)+ A1 L. MOVEA,
		(A0) D0 L. MOVE,
		(A1) (A0) L. MOVE,
		D0 (A1) L. MOVE,
		NEXT,
END-CODE
                                                               

                                                               
( 2dup 2drop                                     01:30 04/21/92 )
                                                               
( 2DUP is needed by #S                                          )

CODE 2DUP   4 d(SP) -(SP) MOVE,  4 d(SP) -(SP) MOVE,           
            NEXT,  END-CODE                                    
                                                               
CODE 3DUP   8 d(SP) -(SP) MOVE,  8 d(SP) -(SP) MOVE, 8 d(SP) -(SP) MOVE,          
            NEXT,  END-CODE                                    

CODE 2DROP  8 # SP ADDQ,   NEXT,  END-CODE                     
                                                               
CODE 4DROP  10 # SP ADDA,   NEXT,  END-CODE                     

                                                               
( 2swap 2over 2rot                               01:30 04/21/92 )
DOUBLES? .IF                                                   
                                                               

CODE 2SWAP  (SP)+ M< D0-D3>M MOVEM,                            
            D1 -(SP) MOVE, D0 -(SP) MOVE,                      
            D3 -(SP) MOVE, D2 -(SP) MOVE,   NEXT,  END-CODE    
                                                               

CODE 2OVER  0C d(SP) -(SP) MOVE,   0C d(SP) -(SP) MOVE,        
            NEXT,  END-CODE                                    
                                                               

CODE 2ROT   (SP)+ M< D0-D3>M MOVEM,                            
            (SP)+ M< A0-A1>M MOVEM,                            
            M< D0-D3>M -(SP) MOVEM,                            
            M< A0-A1>M -(SP) MOVEM,   NEXT,  END-CODE          
                                                               
.THEN                                                          
( c@ @                                           01:30 04/21/92 )
                                                               

CODE C@     D0 CLR,   (SP) A0 MOVE,   (A0) D0 B. MOVE,         
            D0 (SP) MOVE,   NEXT,   END-CODE                   
                                                               
68020? .IF                                                     

CODE @      (SP)+ A0 MOVE,  (A0) -(SP) MOVE,   NEXT,  END-CODE 
.ELSE                                                          


CODE @      (SP)+ D0 L. MOVE,   D0 A0 L. MOVEA,   0 # D0 BTST,        
            1$ BNE,   (A0) -(SP) L. MOVE,   NEXT,                 
     1$:    4 # A0 L. ADDQ,        -(A0) -(SP) B. MOVE,        
            -(A0) -(SP) B. MOVE,   -(A0) -(SP) B. MOVE,        
            -(A0) -(SP) B. MOVE,        
            NEXT,  END-CODE                                    
.THEN                                                          

EXTENSIONS .IF

( INDEX OPERATORS [C] [W] [L] , CALLED WITH ELEMENT INDEX AND BASE ADDR )
( RETURNS ADDRESS )

CODE [C]
		(SP)+ A0 L. MOVE,	( GET BASE ADDRESS )
		(SP) D0 L. MOVE,	( GET INDEX )
		0 d(A0, D0) A0 LEA,
		A0 (SP) L. MOVE,	( SAVE INDEX ON STACK )
		NEXT,
END-CODE

CODE [W]
		(SP)+ A0 L. MOVE,	( GET BASE ADDRESS )
		(SP) D0 L. MOVE,	( GET INDEX )
		1 # D0 L. ASL,		( INDEX * 2 )
		0 d(A0, D0) A0 LEA,
		A0 (SP) L. MOVE,	( SAVE CHARACTER ON STACK )
		NEXT,
END-CODE

CODE [L]
		(SP)+ A0 L. MOVE,	( GET BASE ADDRESS )
		(SP) D0 L. MOVE,	( GET INDEX )
		2 # D0 L. ASL,		( INDEX * 4 )
		0 d(A0, D0) A0 LEA,
		D1 (SP) L. MOVE,	( SAVE CHARACTER ON STACK )
		NEXT,
END-CODE
.THEN

( !L @L - locking fetch, word boundry.                     01:30 04/21/92 )

CODE @L      (SP)+ A0 MOVE,  (A0) -(SP) MOVE,   NEXT,  END-CODE 

CODE !L      (SP)+ A0 MOVE,  (SP)+ (A0) MOVE,  NEXT, END-CODE   

( INDIRECTION OPERATORS )

( c! !                                           01:30 04/21/92 )
                                                               

CODE C!     (SP)+ A0 MOVE,   (SP)+ D0 MOVE,   D0 (A0) B. MOVE, 
            NEXT,  END-CODE                                    
                                                               
68020? .IF                                                     

CODE !      (SP)+ A0 MOVE,  (SP)+ (A0) MOVE,  NEXT, END-CODE   
.ELSE                                                          

( ! and @ modified to allow locked, concurrent update of pointers )

CODE !      (SP)+ D0 L. MOVE,   D0 A0 L. MOVEA,   0 # D0 BTST,        
            1$ BNE,   (SP)+ (A0) L. MOVE,   NEXT,                 
     1$:    (SP)+ (A0)+ B. MOVE,   (SP)+ (A0)+ B. MOVE,                                    
            (SP)+ (A0)+ B. MOVE,   (SP)+ (A0)+ B. MOVE,        
            NEXT,  END-CODE                                    
.THEN                                                          

( +!  ><                                         01:30 04/21/92 )

CODE +!     (SP)+ A0 MOVE,  (SP)+ D0 MOVE,  D0 (A0) ADD,       
            NEXT,  END-CODE                                    
	  
EXTENSIONS .IF

CODE -!     (SP)+ A0 MOVE,  (SP)+ D0 MOVE,  D0 (A0) SUB,       
            NEXT,  END-CODE                                    


CODE @!	( MOVE WORD TOS <- TO NOS<- FROM )
			(SP)+ A0 MOVEA, (SP)+ A1 MOVEA,
			(A1) (A0) MOVE,
			NEXT, END-CODE
.THEN

CODE EXCHANGE
			(SP)+ A0 MOVEA, (SP)+ A1 MOVEA,
			(A1) D0 MOVE, (A0) (A1) MOVE,  D0 (A0) MOVE,
			NEXT, END-CODE
                                                               

CODE ><     (SP) D0 MOVE,   8 # D0 W. ROL,                     
            D0 (SP) MOVE,   NEXT,  END-CODE                    
( w@ w! uw@ w><                                  01:30 04/21/92 )
68020? .IF                                                     

CODE W@     (SP) A0 MOVE,   (A0) D0 W. MOVE,    D0 EXT,        
            D0 (SP) MOVE,   NEXT,     END-CODE                 
                                                               

CODE UW@    D0 CLR,   (SP) A0 MOVE,   (A0) D0 W. MOVE,         
            D0 (SP) MOVE,   NEXT,   END-CODE                   
                                                               

CODE W!     (SP)+ A0 MOVE,   (SP)+ D0 MOVE,   D0 (A0) W. MOVE, 
            NEXT,  END-CODE                                    
                                                               
.THEN                                                          
     
EXTENSIONS .IF

CODE W><    (SP) D0 MOVE,   D0 SWAP,                           
            D0 (SP) MOVE,   NEXT,  END-CODE                    
.THEN
                                                               
( w@ uw@                                         01:30 04/21/92 )
68020? NOT .IF                                                 
                                                               

CODE W@     (SP) D0 MOVE,   D0 A0 MOVE,   0 # D0 BTST,  1$ BNE,
            (A0) D0 W. MOVE,    2$ BRA,                        
     1$:    (A0)+ D0 B. MOVE,   8 # D0 ROL,  (A0) D0 B. MOVE,  
     2$:    D0 EXT,  D0 (SP) MOVE,   NEXT,  END-CODE           
                                                               

CODE UW@    (SP) D0 MOVE,   D0 A0 MOVE,   0 # D0 BTST,  1$ BNE,
            D0 CLR,  (A0) D0 W. MOVE,    2$ BRA,               
     1$:    D0 CLR,  (A0)+ D0 B. MOVE,                         
            8 # D0 ROL,  (A0) D0 B. MOVE,                      
     2$:    D0 (SP) MOVE,   NEXT,  END-CODE                    
                                                               
.THEN                                                          
                                                               
( w!                                             01:30 04/21/92 )
                                                               
68020? NOT .IF                                                 
                                                               

CODE W!     (SP)+ D0 MOVE,   D0 A0 MOVE,   0 # D0 BTST,  1$ BNE,
            (SP)+ D0 MOVE,   D0 (A0) W. MOVE,  NEXT,           
     1$:    (SP)+ D0 MOVE,   8 # D0 ROR,  D0 (A0)+ B. MOVE,    
            8 # D0 ROL,      D0 (A0) B. MOVE,                  
            NEXT,  END-CODE                                    
                                                               
.THEN                                                          


( 2@ 2!                                          01:30 04/21/92 )
                                                               
DOUBLES? .IF                                                   
                                                               

CODE 2@     (SP)+ A0 MOVE,   4 d(A0) -(SP) MOVE,               
            (A0) -(SP) MOVE,   NEXT,  END-CODE                 
                                                               

CODE 2!     (SP)+ A0 MOVE,   (SP)+ (A0) MOVE,                  
            (SP)+ 4 d(A0) MOVE,   NEXT,  END-CODE              
                                                               
.THEN                                                          


( on off                                         01:30 04/21/92 )

CODE ON     (SP)+ A0 MOVE,   -1 # (A0) MOVE,   NEXT, END-CODE  
                                                               

CODE OFF    (SP)+ A0 MOVE,   (A0) CLR,   NEXT, END-CODE  

( fill erase blank  -trailing                    01:30 04/21/92 )
                                                               
( ADDRESS, COUNT, CHAR <- TOS - FILL ADDRESS TO COUNT WITH CHAR )

CODE FILL   (SP)+ D0 MOVE,
  L: FILL1  (SP)+ D1 MOVE,   (SP)+ A0 MOVE,   2$ BRA,          
        1$: D0 (A0)+ B. MOVE,                                  
        2$: D1 1$ DBF,  NEXT,  END-CODE                        
                                                               
CODE ERASE  D0 B. CLR,         FILL1 BRA,   END-CODE           

CODE BLANK  20 # B. D0 MOVE,   FILL1 BRA,   END-CODE           
                                                               

CODE -TRAILING  (SP) D0 MOVE,        2$ BEQ,                   
            4 d(SP) A0 MOVE,        D0 A0 ADD,                 
    1$:     20 # -(A0) B. CMPI,     D0 1$ DBNE,                
            D0 (SP) MOVE,   (SP) TST,   2$ BPL,   (SP) CLR,    
    2$:     NEXT,  END-CODE                                    
                                                               
( cmove cmove>                                   01:30 04/21/92 )
( source-addr dest-addr #bytes -- )                             
                                                               

CODE CMOVE  (SP)+ D0 MOVE,   2$ BEQ,   1 # D0 SUBQ,            
            (SP)  A0 MOVE,   4 d(SP) A1 MOVE,                  
        1$: (A1)+ (A0)+ B. MOVE,    D0 1$ DBF,                 
        2$: 8 # SP ADDQ,            NEXT,  END-CODE            
                                                               

CODE CMOVE> (SP)+ D0 MOVE,   2$ BEQ,                           
            (SP)  A0 MOVE,   4 d(SP) A1 MOVE,                  
            D0 A0 ADDA,   D0 A1 ADDA,  1 # D0 SUBQ,            
        1$: -(A1) -(A0) B. MOVE,    D0 1$ DBF,                 
        2$: 8 # SP ADDQ,            NEXT,  END-CODE            
                                                               
( shift                                          01:30 04/21/92 )
                                                               
( in 83-Std uncontrolled word set )                            
( 32b n --- 32b   n>0 left logical shift, n<0 right logical )  

CODE SHIFT  (SP)+ D0 MOVE,   1$ BLT,                           
            (SP)+ D1 MOVE,   D0 D1 LSL,   2$ BRA,              
        1$: D0 NEG,   (SP)+ D1 MOVE,   D0 D1 LSR,              
        2$: D1 -(SP) MOVE,       NEXT,  END-CODE               

                                                               

CODE NOT!      (SP)+ A0 MOVEA,     
               (A0) NOT,   NEXT,  END-CODE         

EXTENSIONS .IF
CODE OR!       (SP)+ A0 MOVE,  (SP)+ D0 MOVE,  
               D0 (A0) OR,     NEXT, END-CODE   

CODE AND!      (SP)+ A0 MOVE,  (SP)+ D0 MOVE,  
               D0 (A0) AND,     NEXT, END-CODE   

CODE XOR!      (SP)+ A0 MOVE,  (SP)+ D0 MOVE,  
               D0 (A0) EOR,     NEXT, END-CODE   
.THEN

( VARIABLE LENGTH BIT FIELD OPERATORS, Use on word byte boundry )

( n, ADDRESS --- FLAG  )

CODE BITTEST		( Test bit n at address, return t/f )
	(SP)+ A0 MOVEA,
	(SP) D0 MOVE, 
	D0 D1 L. MOVE, 
	3 # D0 L. ASR,
	D1 NOT,
	7 # D1 L. ANDI, 
	(SP) L. CLR,  
	D1 0 d(A0, D0) BTST,	
	1$ BEQ, 
	-1 # (SP) L. MOVE,		
	1$:	     NEXT, 
END-CODE                  


CODE BITSET	 	( Set bit n at address )
   (SP)+ A0 L. MOVEA,		
   (SP)+ D0 L. MOVE,  
   D0 D1 L. MOVE,			
   3 # D0 L. LSR,			
	D1 NOT,
   7 # D1 L. ANDI,		
   D1 0 d(A0, D0) BSET,	
   NEXT, 
END-CODE 

( n, ADDRESS ---   )

CODE BITCLR			( clear bit n at address )
   (SP)+ A0 L. MOVEA,		
   (SP)+ D0 L. MOVE,   
   D0 D1 L. MOVE,			
   3 # D0 L. LSR,			
	D1 NOT,
   7 # D1 L. ANDI,		
   D1 0 d(A0, D0) BCLR,	
   NEXT, 
END-CODE 

CODE BITCHANGE		( toggle bit n at address )
   (SP)+ A0 L. MOVEA,		
   (SP)+ D0 L. MOVE,   
   D0 D1 L. MOVE,			
   3 # D0 L. LSR,			
	D1 NOT,
   7 # D1 L. ANDI,		
   D1 0 d(A0, D0) BCHG,	
   NEXT, 
END-CODE 


( execute perform exit                           01:30 04/21/92 )
                                                               
CODE EXIT       (RP)+ IP MOVE,   NEXT,  END-CODE               
                                                               

CODE EXECUTE    (SP)+ W MOVE,                                  
                (W)  A0 MOVE,   (A0) JMP,   END-CODE           
                                                               

CODE PERFORM    (SP)+ W MOVE,   (W) W MOVE,                    
                (W)  A0 MOVE,   (A0) JMP,   END-CODE           


( device output                                  01:30 04/21/92 )

-HEADERS
                                                               
( init-sio                                   RTE 01:30 04/21/92 )

( CODE for  Emerald display, 68681 )

BINARY	HERE EQU BAUDRATETBL	( BAUD RATE TABLE )

( ACR BIT 7      CSRA 	    SWITCH   3   2   1   				)		  
01110000 C,	11001100 C, ( 0     XXX OFF OFF  = 38.4K BAUD 	)
11110000 C,	11001100 C,	( 1     XXX ON  OFF  = 19.2K BAUD 	)
01110000 C,	10111011 C,	( 2     XXX OFF ON  =  9600 BAUD 	)
01110000 C,	10011001 C,	( 3     XXX ON  ON  =  4800 BAUD 	)
EAFB NOT .IF
( ACR BIT 7      CSRA 	    SWITCH   3   2   1   			 	)		  
01110000 C,	10001000 C,	( 4     OFF OFF ON  =  2400 BAUD	)
01110000 C,	01100110 C,	( 5     ON  OFF ON  =  1200 BAUD 	)
01110000 C,	01000100 C, ( 6     OFF ON  ON  =   300 BAUD 	)
01110000 C,	10111011 C,	( 7     ON  ON  ON  =  9600 BAUD DIAGNOSTIC MODE )
.THEN
HEX						  
EVEN


( SWITCH SETUP CODE, SETS BAUD RATE BITS/CHAR OTHER STUFF )

EAFB .IF
: SETBAUD ( BAUD PORT <- tos )
	>R 3 AND ( MASK )  
  	2* BAUDRATETBL + DUP 
  	C@ R@ 4+ C!
  	1+ C@ R> 1+ C!
;
.ELSE
: SETBAUD ( BAUD <- tos )
	>R 7 AND ( MASK )  
  	2* BAUDRATETBL + DUP 
  	C@ R@ 4+ C!
  	1+ C@ R> 1+ C!
;
.THEN


: SETDSW	( SET MODES FROM DIP SWITCH )
  	DIPSWITCH C@   	( READ THE DIP SWITCH )
	NOT DUP			( INVERT THE SUCKER, ON IS NOW TRUE )
  	SWITCH !		( SAVE THE DIP SWITCH )
	0D0 50002 C!   	( TURN ON SIO )
	010 50002 C!   	( reset mr1 pointer )
	013 50000 C!   	( mode 1, no rst, irqrx, char, No Par, 8 bits  )
   007 50000 C!   	( no rts / cts, 1.5 stop bits ) 
	50000 SETBAUD	( Set the baud rate )
	HEAD OFF TAIL OFF	( Flush input buffer )
;

HERE EQU SIOINITTBL
	02A C, 2  C,    ( reset receiver )
	03A C, 2  C,    ( reset transmitter )
	004 C, D  C,    ( all outputs, timer output on 3 )
	015 C, 2  C,    ( tx / rx enabled ) 
	02A C, A  C,    ( reset receiver )
	03A C, A  C,    ( reset transmitter )
	010 C, A  C,    ( reset mr1 pointer )
	013 C, 8  C,    ( mode 1, no rst, irqrx, n, 8 , 1 )
	007 C, 8  C,    ( no rts / cts, 1 stop bit, auto echo test ) 
	0BB C, 9  C,    ( switch select tx / rx speed ) 
	015 C, A  C,    ( tx / rx enabled ) 
	0FF C, F  C,    ( set all outputs for off )
	01D C, C  C,    ( setup the interrupt vector for timer )
	040 C, 2  C, 	( reset port 1 error status )
	040 C, A  C, 	( reset port 2 error status )
	0 C,

			( Port 1 and timer initialization )
: INIT-SIO
   SIOINITTBL
	BEGIN
		DUP C@ 0>
	WHILE
		DUP C@ OVER 1+ C@ 50000 + C!
		2+
	REPEAT DROP
;

( ALLOCATE MEMORY FROM THE DP AND SAVE ADDRESS TO POINTER )
( SIZE[BYTES],POINTER <- TOS )
: MALLOC HERE SWAP ! ALLOT ;


: INIT-QUEUE	( init fifos for serial input stream )
			1 INSTOPPED !	( setup the I/O buffer )
			1 OUTSTOPPED !
			1 AUXINSTOPPED !	( setup the I/O buffer, auxilary )
			1 AUXOUTSTOPPED !
			BREAKFLAG OFF
			AUXBREAKFLAG OFF
			0 HEAD !
			0 TAIL !
			0 AUXHEAD !
			0 AUXTAIL !
;

: INIT-INPUT-BUFFS	( ALLOCATE SPACE TO INPUT BUFFERS )
  		800 QUEBUF MALLOC	( 2048 chars for que buffer serial in )
  		800 QUEBUFSIZE !	( Default size of quebuf )
  		40 AUXBUF MALLOC	( 64 chars for que buffer serial in )
  		40 AUXBUFSIZE !	    ( Default size of quebuf )
;

HEADERS
( EMIT TYPE CR                               RTE 01:30 04/21/92)

( standard FORTH output primitives )                            

: EMIT  UEMIT PERFORM 1 OUT +! ;


( addr len --- )                                               
: TYPE     0 ?DO  COUNT EMIT LOOP DROP ;                   
                                                               
( --- )                                                        
: CR        CRET EMIT LF EMIT  OUT OFF ;                        
                                                               
CODE PUTCOM  	
L: comlock		COMLOCK , B. TAS,	 		( test and set the lock )
				comnolock BEQ,				( lock wasn't set, CONTINUE )
				0 # TRAP,					( swap out )
				comlock BRA,				( SPIN )
L: comnolock 	50000 # A0 L. MOVEA, 		( get address of port)  
				OUTSTOPPED # A1 L. MOVEA,	( Get output stopped signal )
				INSTOPPED # A3 L. MOVEA,	( Signal, waiting to send ^S )
L: putcretry  	-1 # (A1) L. CMP,			( Check if output stopped ) 
				outwait BEQ,				( Input stopped, no output )
				-2 # (A3) L. CMP,			( Idle waiting to send ^S ??? )
				outwait BEQ,				( Yes, swap out and try later )
				3 # 01 d(A0) BTST,			( Check current sio status )
	  			putcnow BNE,				( Sio not busy, do it )
L: outwait		COMLOCK , L. CLR,	 		( Clear the lock, allow others )
               0 # TRAP,					( Swap out )
				comlock BRA,				( Try again )
L: putcnow									( No ints here )
               (SP)+ D0 MOVE, 				( send character )
				D0 3 d(A0) B. MOVE,         ( OUT THE PORT )     
				COMLOCK , L. CLR,	 		( Clear the lock )
               NEXT, 
END-CODE


CODE PUTAUX    50008 # A0 L. MOVEA, ( get address of port)  
				AUXOUTSTOPPED # A1 L. MOVEA,	( get output stopped signal )
				AUXINSTOPPED # A3 L. MOVEA,		( SIGNAL, WAITING TO SEND ^S )
L: putaretry  	-1 # (A1) L. CMP,			( Check if output stopped ) 
				outawait BEQ,				( Input stopped, no output )
				-2 # (A3) L. CMP,			( Idle waiting to send ^S ??? )
				outawait BEQ,				( Yes, swap out and try later )
				3 # 01 d(A0) BTST,			( Check current sio status )
	  			putanow BNE,				( Sio not busy, do it )
L: outawait 	0 # TRAP,					( Swap out )
				putaretry BRA,				( Try again )
L: putanow		(SP)+ D0 MOVE, 				( send character )
				D0 3 d(A0) B. MOVE,         ( OUT THE PORT )     
               NEXT, 
END-CODE

( KEY ?TERMINAL BYE                          RTE 01:30 04/21/92)

: ?terminal  
              BREAKFLAG @ ( check break status )
			   BREAKFLAG OFF ( turn off the break flag )
			   HEAD OFF TAIL OFF ( RESET THE FIFOS )
;

: ?TERMINAL U?TERMINAL PERFORM ;

( putcom ?KEY ?terminal bye )

CODE ?KEY
		-(SP) CLR,
		HEAD , D0 L. MOVE,
		TAIL , D0 L. CMP,
L: auxent 
		1$ BEQ,
		(SP) NOT,
1$:	NEXT,
END-CODE

CODE ?AUX	( RETURNS # OF EVENTS IN BUFFER, IF NO OVERFLOW )
		-(SP) CLR,
		AUXHEAD , D0 L. MOVE,
		AUXTAIL , D0 L. CMP,
		auxent BRA,
END-CODE

CODE READMACRO
	ACTIVETASK , A0 L. MOVEA,	( GET ACTIVETASK ADDRESS TO GET LOCALS )
	macroptr d(A0) A1 L. MOVE,	( GET MACRO POINTER )
	D1 L. CLR,					( CLEAR OUT UPPER BITS )
	(A1) D1 B. MOVE,			( GET BYTE )
	1 # A1 L. ADDA,				( INCR MACROPOINTER )
	A1 macroptr d(A0) L. MOVE,	( SAVE MACRO POINTER )
	eotchar d(A0) D1 CMP, 		( CHECK IF DLE CHAR,  or EOT )
	notdlechar BNE,				( NOT EOM )
	-1 # D1 L. MOVE,			( RETURN POP FLAG )
	1 # priority d(A0) L. MOVE,	( SET PRIORITY TO NORMAL )
L:	notdlechar
	redirchar d(A0) D1 L. CMP,	( check if redirection )
	getcom-entry  BEQ,			( redirect input, get from comm port )
	D1 -(SP) L. MOVE,			( PUT CHARCTER, OR FLAG ON STACK )
	NEXT,
END-CODE


CODE GETCOM					( Get a character from the serial fifo )
L: getcom-entry
		HEAD # A1 L. MOVEA,		( get pointer to the fifo )		
		TAIL # A0 L. MOVEA,		( get pointer to the fifo )		
       COMINSIG # A3 L. MOVEA, ( tell interrupt handler to activate on int )
		keyretry B. BSR,		( try to get a character )
		timer-count d(A2) L. TST, ( CHECK FOR TIMEOUT )
		getkch BNE,				( NOT TIMED OUT, COUNT DOWN TIMER = 0 )
		-1 # D2 L. MOVE,		( TIMEOUT )
		D2 timer-count d(A2) L. MOVE, ( CLEAR TIMEOUT )
		D2 -(SP) L. MOVE,		( push FLAG to stack )
		RTS,
L: getkch						( get the character )
		QUEBUF , A1 L. MOVEA,	( get pointer to the fifo )		
		D2 L. CLR,				( clear high bits )
		0 d(A1, D0) D2 B. MOVE,	( get the character from the buffer )
		D2 -(SP) L. MOVE,		( push character to stack )
		1 # D0 L. ADDQ,			( increment )
		QUEBUFSIZE , D0 L. CMP, ( check for wrap )
		nowrapque BNE,			( wrap queue if at end )
		D0 L. CLR,				( reset pointer )
L: nowrapque
		D0 (A0) L. MOVE,		( save count )
		INSTOPPED #	A0 L. MOVEA, ( get instopped flag )
		(A0) L. TST,			( check if stopped )
		nostopped BGE,			( not stopped OR raw mode, continue )
		D0 D1 L. SUB,			( difference ? )
		nokeycor BGE,			( have used space )
	    QUEBUFSIZE , L. D1 ADD,	( fix size )
L: nokeycor
		QUEBUFSIZE , D3 L. MOVE,   	( # chars 1/8 bufr, restart )
		3 # D3 L. ASR,			( / 8 )
		D3 D1 L. CMP,   		( # chars 1/8 bufr, restart )
		nostopped BGT,			( no, don't restart yet )
		2700 # SR MOVE,			( TURN OFF THE INTS, CRITICAL )
		(A0) L. CLR,			( reset instopped flag )
		2000 # SR MOVE,			( TURN BACK ON INTS, Not CRITICAL )
       50000 # A0 L. MOVEA, 	( get address of port)
       ENASEROUT W. BRA,       ( re-enable serial port )
L: nostopped NEXT,
END-CODE

( Check the queue for a character, swap out and try later if none, else )
( return to calling routine )

PROC keyretry	                ( retry point for swapout )
       ACTIVETASK , A2 L. MOVEA, ( get activetask pointer )
		(A0) D0 L. MOVE,		( get the tail )
1$:	2700 # SR MOVE,			( TURN OFF THE INTS, CRITICAL )
		(A1) D0 L. CMP,			( HEAD = TAIL ? )
		3$ BNE,	 				( get the character )
       A2 (A3) L. MOVE,        ( set signal for int handler )
       blocked-input # taskstate d(A2) L. MOVE, ( sleep, wait for input )
2$:	2000 # SR MOVE,			( TURN ON THE INTS, CRITICAL )
       0 # TRAP,				( swap out )
		timer-count d(A2) L. TST,	( CHECK FOR TIMEOUT )
		1$	BGT,				( WAITING FOR TIMEOUT, DON'T SWAP OUT )
3$:	2000 # SR MOVE,			( TURN ON THE INTS, CRITICAL )
		RTS,					( DONE )
END-PROC

CODE GETAUX	( Get a character from the serial fifo )
	getaux BSR,
NEXT,
END-CODE

PROC getaux
		AUXTAIL # A0 L. MOVEA,	( get pointer to the fifo )		
		AUXHEAD # A1 L. MOVEA,	( get pointer to the fifo )		
       AUXINSIG # A3 L. MOVEA, ( tell interrupt handler to active on int )
		keyretry B. BSR,			( try to get a character )
		timer-count d(A2) L. TST, ( CHECK FOR TIMEOUT )
		getach BNE,				( NOT TIMED OUT, COUNT DOWN TIMER = 0 )
		-1 # D2 L. MOVE,		( TIMEOUT )
		D2 timer-count d(A2) L. MOVE, ( CLEAR TIMEOUT )
		D2 -(SP) L. MOVE,		( push FLAG to stack )
		RTS,
L: getach						( get the character )
		AUXBUF , A1 L. MOVEA,	( get pointer to the fifo )		
		D2 L. CLR,				( clear high bits )
		0 d(A1, D0) D2 B. MOVE,	( get the character from the buffer )
		D2 -(SP) L. MOVE,		( push character to stack )
		1 # D0 L. ADDQ,			( increment )
		AUXBUFSIZE , D0 L. CMP, ( check for wrap )
		nowrapaux BNE,			( wrap queue if at end )
		D0 L. CLR,				( reset pointer )
L: nowrapaux
		D0 (A0) L. MOVE,		( save count )
		AUXINSTOPPED #	A0 L. MOVEA, ( get instopped flag )
		(A0) L. TST,			( check if stopped )
		noastopped BGE,			( not stopped, continue )
		D0 D1 L. SUB,			( difference ? )
		noacor BGE,				( have used space )
		AUXBUFSIZE , L. D1 ADD,		( fix size )
L: noacor
		AUXBUFSIZE , D3 L. MOVE,   	( # chars 1/8 bufr, restart )
		3 # D3 L. ASR,			( / 8 )
		D3 D1 L. CMP,   		( # chars 1/8 bufr, restart )
		noastopped BGT,			( no, don't restart yet )
		2700 # SR MOVE,			( TURN OFF THE INTS, CRITICAL )
		(A0) L. CLR,			( reset instopped flag )
		2000 # SR MOVE,			 
		50008 # A0 L. MOVEA, 	( get address of port)  
       ENASEROUT BRA,
L: noastopped 
		RTS,
END-PROC

PROC ENASEROUT
1$:	2 # 01 d(A0) BTST,			( check current sio status )
	 	1$ BEQ, 					( send a xon if tx not busy )
       CTRL-Q # D0 B. MOVE, 		( send a ctrl Q )
       D0 3 d(A0) B. MOVE,              
       NEXT,
END-PROC


( diagnostic key routine, echos back all characters )

( KEY UEMIT @ UKEY PERFORM DUP >COM . DUP SPACE EMIT SPACE SWAP UEMIT ! ; )

CODE KEY   
 		ACTIVETASK L. , A0 MOVEA,	( get tcb address )
		ukey d(A0) W MOVE,                       
       (W)  A0 MOVE,   (A0) JMP,   
END-CODE           

( create                                         01:30 04/21/92 )
COMPILER? .IF                                                  
: CREATE    BL WORD FIND SWAP DROP                             
            IF   CR HERE COUNT TYPE  ."  is redefined "        
            THEN HERE DUP C@ 01F MIN   ( limit to 31 characters )
            2DUP SWAP C!                 ( store clamped length )
            1+ GAP                                    ( move DP )
            HERE 3 AND  ?DUP                ( alignment needed? )
            IF   4 SWAP - >R             ( calculate adjustment )
                 DUP DUP R@ + OVER C@ 1+ CMOVE>                
                 R@ +  R> ALLOT                                
            THEN DUP 080 TOGGLE                  ( set high bit )
            LATEST ,                  ( link to prev definition )
            DUP LAST ! CURRENT @ !       ( update LATEST & LAST )
            create , ;                 ( ROM runtime for CREATE )
.THEN                                                          
( structure of ROMable vocabulary entry          01:30 04/21/92 )
(                                                               )
(    CFA offset   length    contents                            )
(                                                               )
(     -[4+n+1]      1       count & flags byte  [NFA]           )
(     -[4+n]        n       ASCII name string                   )
(       -4          4       link field          [LFA]           )
(       0           4       code field address  [CFA]           )
(       4           2       dummy name field [81H 20H]          )
(       6           4       initial thread value                )
(       10          4       vocabulary chain [VOCLINK]          )
(       14          4       vocabulary number [1-based]         )
(       18          4       pointer to RAM storage for thread   )
(                                                               )
( The thread is the NFA of the highest def in this vocabulary.  )
( Initial thread values moved to RAM during COLD by SET-VOCS.   )

( vocabulary                                     01:30 04/21/92 )
COMPILER? .IF                                                  
       
: VOCABULARY    CREATE                  ( header )             
            81 C, 20 C,                 ( phony name field )   
            0 ,                         ( seal this new voc )  
            HERE VOC-LINK @ DUP ,       ( chain to prev voc )  
            4+ @ 1+ ,                   ( vocabulary # )       
            VOC-LINK !                  ( pointer latest voc)  
            HERE 4+ ,  0 ,              ( RAM field for thread )
            vocab runtime ;                                    
        
.THEN                                                          
                                                               
VOCABULARY FORTH IMMEDIATE                                     
                                                               
( : ;                                            01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
: :         ?EXEC !CSP                                         
            CURRENT @ CONTEXT !                                
            CREATE SMUDGE                                      
            nest runtime                                       
            ] ;                                                
                                                               
: ;         ?COMP ?CSP                                         
            COMPILE unnest                                     
            UNSMUDGE                                           
            [COMPILE] [  ;  IMMEDIATE                          
                                                               
.THEN                                                          
                                                               
( constant 2constant does> variable 2var         01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
: CONSTANT  CREATE  ,   const runtime ;                        
: VARIABLE  CREATE HERE 4+ , 0 ,  var runtime ;                
: DOES>     COMPILE ;code  ( 0E8 C, HERE 4 + does> - , )
            4EB9 W, does> ,          
            EVEN ; IMMEDIATE                                   
.THEN                                                          
                                                               
DOUBLES? COMPILER? AND .IF                                     
                                                               
: 2CONSTANT CREATE  , ,  2const runtime ;                      
: 2VARIABLE CREATE HERE 4+ , 0 , 0 ,   var runtime ;           
                                                               
.THEN                                                          

( +origin , c, even align decimal hex            01:30 04/21/92 )
: ORIGIN+   WSIZE * ORIGIN + ;                                 
: ,         4 ALLOT HERE 4- ! ;                                
: W,        2 ALLOT HERE 2- W! ;                               
: C,        1 ALLOT HERE 1- C! ;                               
: HERE      DP @ ;                                             
: THERE     HERE ;                                             
: ALLOT     DP +! ;                                            
: GAP       ALLOT ;                                            
: EVEN      HERE 3 AND ?DUP                                    
            IF 4 SWAP - 0 DO 0 C, LOOP THEN ;                  
: ALIGN     DUP 3 AND ?DUP IF 4 SWAP - + THEN ;                
                                                               
: DECIMAL   0A BASE ! ;                                        
: HEX       10 BASE ! ;                                        
: BINARY    2 BASE ! ;                                        
                                                               
( n>link l>name                                  01:30 04/21/92 )
                                                               
COMPILER? .IF                                                  
       
( nfa --- lfa )                                                
: N>LINK    COUNT 01F AND + ALIGN ;                            
                                                               
( lfa --- nfa )                                                
: L>NAME    1-                                                 
            BEGIN  DUP C@ 80 AND 0=   ( link-1 ->nfa )         
            WHILE  1-                                          
            REPEAT  ;                                          
                                                               
.THEN                                                          

( dictionary fields                              01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
( nfa --- cfa )                                                
: NAME>     N>LINK LINK> ;                                     
                                                               
( cfa --- nfa )                                                
: >NAME     >LINK  L>NAME ;                                    
                                                               
: >BODY     4+ ;                    ( cfa --- pfa )            
: >DATA     4+ @ ;                  ( cfa --- body of var )    
: BODY>     4- ;                    ( pfa --- cfa )            
: >LINK     4- ;                    ( cfa --- lfa )            
: LINK>     4+ ;                    ( lfa --- cfa )            

.THEN                                                          
( .name .version  		                          01:30 04/21/92 )

L: VERSION$ 04 C,  RTE-REL ASCII 0 + C,   ASCII . C,           
            RTE-VER ASCII 0 + C,   RTE-REV ASCII 0 + C,        
                                                               
: .NAME     DUP 1+ SWAP C@ 01F AND TYPE SPACE ;                
                                                               
: .VERSION  VERSION$ COUNT TYPE ;                              
                                                               
( #> <# hold sign # #s space spaces      01:30 04/21/92 )
                                                               
: #>        DROP DROP HLD @ PAD OVER - ;                       
: <#        PAD HLD ! ;                                        
: HOLD      -1 HLD +! HLD @ C! ;                               
: SIGN      0< IF ASCII - HOLD THEN ;                          
: #         BASE @ MU/MOD ROT >DIGIT HOLD ;                    
: #S        BEGIN # 2DUP OR 0= UNTIL ;                         
: SPACE     BL EMIT ;                                          
: SPACES    0 MAX 0 ?DO SPACE LOOP ;                           

                                                               
                                                               
( d.r d. . u. u.r                                01:30 04/21/92 )
                                                               
: D.R       >R DUP >R DABS <# #S R> SIGN #> R>                 
            OVER - SPACES TYPE ;                               
: D.        0 D.R SPACE ;                                      
: .         S>D D. ;                                           
: U.        0 D. ;                                             
: U.R       0 SWAP D.R ;                                       
: .R        >R S>D R> D.R ;                                    
: DB.	0 <# # # #> TYPE ;
: DF.	0 <# # # # # # # # # #> TYPE ;
: BWF.  BASE @ >R BINARY
		0 <# # # # # # # # # # # # # # # # # #> TYPE 
		R> BASE !
;

( misc logic and math                            01:30 04/21/92 )
                                                               
: <>        = NOT ;                                            
: <=        > NOT ;                                            
: >=        < NOT ;                                            
                                                               
( n1 n2 --- rem )                                              
: MOD       /MOD DROP ;                                        
                                                               
( n1 n2 n3 --- rem quot )                                      
: */MOD     >R M* R> M/MOD ;                                   
                                                               
( n1 n2 n3 --- n1*n2/n3 )                                      
: */        */MOD SWAP DROP ;                                  

EAFB .IF
( expect                                         01:30 04/21/92 )
: EXPECT  SPAN OFF  0                                          
          ?DO  KEY DUP ESC =               ( if escape cancel line )
               IF   DROP SPAN OFF ASCII \ EMIT CRET KEY 
               THEN DUP BSP =  OVER DLE = OR   ( backspace OR delete ? )
               IF   DROP SPAN @            ( yes,start of line? )
                    IF   -1 SPAN +! 08 EMIT BL EMIT BSP EMIT    
                    ELSE 7 EMIT THEN R> 2- >R    ( decr count )
               ELSE DUP CRET =                      ( Car Ret? )
                    IF   DROP BL EMIT LEAVE       ( xmit blank )
                    ELSE 
					 	DUP VTAB = IF DROP BL THEN	( fix for tab )
						DUP LF = IF DROP BL THEN	( AND FOR LINEFEED )
						DUP EMIT                 ( echo char  )
                         OVER SPAN @ + C!         ( store char )
                         1 SPAN +!                ( bump count )
                    THEN                                       
               THEN                                            
          LOOP 0 SWAP SPAN @ + C! ;              ( store null )

.ELSE
: EXPECT  SPAN OFF  0                                          
          ?DO  KEY DUP 01B =               ( if escape cancel line )
               IF   DROP SPAN OFF ASCII \ EMIT CR KEY 
               THEN DUP 08 =               ( backspace? )
               IF   DROP SPAN @            ( yes,start of line? )
                    IF   -1 SPAN +! 08 EMIT 20 EMIT 08 EMIT    
                    ELSE 7 EMIT THEN R> 2- >R    ( decr count )
               ELSE DUP 0D =                      ( Car Ret? )
                    IF   DROP 20 EMIT LEAVE       ( xmit blank )
                    ELSE DUP EMIT                 ( echo char  )
                         OVER SPAN @ + C!         ( store char )
                         1 SPAN +!                ( bump count )
                    THEN                                       
               THEN                                            
          LOOP 0 SWAP SPAN @ + C! ;              ( store null )
.THEN

( query find                                     01:30 04/21/92 )

COMPILER? .IF                                                  
                                                               
( --- )                                                        
: QUERY     TIB TIB-LEN  EXPECT  >IN OFF SPAN @ #TIB ! ;       
                                                               
( addr1 --- addr1 0 | cfa 1 | cfa -1 )                         
: FIND      >R -1                     ( push end of list flag )
            [ ' FORTH 12 + ] LITERAL @     ( search Forth 3rd )
            CURRENT @                   ( compilation voc 2nd )
            CONTEXT @                    ( search Context 1st )
            R> find DUP          ( cfa len-byte | addr1 false )
            IF    40 AND   IF  1  ELSE -1  THEN                
            THEN ;                                             
                                                               
.THEN                                                          

( word                                           01:30 04/21/92 )
( delimiter --- addr )                                         
: word     >R  #TIB @ TIB                       ( length addr )
           OVER >IN @ /STRING              ( max addr str-len )
           OVER SWAP R@ SKIP          ( max addr addr' str-len)
           OVER SWAP R> SCAN   ( max addr addr' addr'' str-len)
           DROP 2DUP SWAP -    ( max addr addr' addr'' tok-len)
           >R ROT - 1+                       ( max addr' incr )
           >IN @ + ROT MIN >IN !   ( clamp >IN if stream empty)
           R> HERE 2DUP C! 1+ SWAP CMOVE                       
           HERE DUP COUNT + BL SWAP C! ;       ( blank at end )
: ~WORD    NO-SKIP ON  word  NO-SKIP OFF ;                     

: WORD     word  ;                                             

( compile or interpret one token                 01:30 04/21/92 )
                                                               
( ^str --- ;  process one token, compilation state )           
: COMPILER      FIND ?DUP                                      
                IF   0<  IF  ,  ELSE EXECUTE  THEN             
                ELSE NUMBER? NUMBER,                           
                THEN ?LIMIT ;                                  
                                                               
( ^str --- ;  process one token, interpreting state )          
: INTERPRETER   FIND                                           
                IF   EXECUTE                                   
                ELSE NUMBER? /NUMBER                           
                THEN ?STACK ;                                  
                                                               
( interpret [ ]                                  01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
THERE LABEL 'INT   4 ALLOT                                     
                                                               
: INTERPRET BEGIN   BL WORD  DUP C@ 0=                         
                    IF   DROP EXIT                             
                    THEN 'INT PERFORM                          
            AGAIN ;                                            
                                                               
: [         STATE OFF  ['] INTERPRETER  'INT ! ; IMMEDIATE     
                                                               
: ]         STATE ON   ['] COMPILER     'INT ! ;               
                                                               
.THEN                                                          
                                                               
( latest smudge unsmudge immediate               01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
: LATEST    CURRENT @ @ ;                                      
                                                               
: SMUDGE    LAST @  DUP  C@  020 OR   SWAP C! ;                
: UNSMUDGE  LAST @  DUP  C@  0DF AND  SWAP C! ;                
: IMMEDIATE LAST @  DUP  C@  040 OR   SWAP C! ;                
                                                               
: DEFINITIONS CONTEXT @ CURRENT ! ;                            
                                                               
: COMPILE   R> DUP 4+ >R @ ,  ;                                
                                                               
: [COMPILE] ?COMP BL WORD FIND 0= ?UNDEF , ; IMMEDIATE         
                                                               
.THEN

( abort" ."                                 01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
: (         29 ~WORD DROP ; IMMEDIATE  
                                                               
: ABORT"    ?COMP  [COMPILE] " COMPILE abortq ; IMMEDIATE      
                                                               
: ."        ?COMP  [COMPILE] "  COMPILE dotq ;   IMMEDIATE     
                                                               
: '         BL WORD FIND 0= ?UNDEF ;                           
                                                               
: [']       ?COMP  '  [COMPILE] LITERAL ; IMMEDIATE            
                                                               
.THEN                                                          
( ASCII "                                        01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
: ASCII     BL WORD 1+ C@   STATE @                            
            IF   [COMPILE] LITERAL   THEN ; IMMEDIATE          
                                                               
: "         STATE @                                            
            IF      COMPILE litq                               
                    ASCII " ~WORD C@ 1+ ALLOT EVEN             
            ELSE    ASCII " ~WORD                              
                    DUP C@ 1+ ^STR SWAP CMOVE  ^STR            
            THEN ;  IMMEDIATE                                  
                                                               
.THEN                                                          

( do ?do loop +loop                              01:30 04/21/92 )
COMPILER? .IF                                                  
: DO        ?COMP COMPILE do  HERE                             
            0 ,  ( for exit addr )   3 ; IMMEDIATE             
                                                               
: ?DO       ?COMP COMPILE ?do  HERE                            
            0 ,  ( for exit addr )   3 ; IMMEDIATE             
                                                               
: LOOP      ?COMP 3 ?PAIRS  COMPILE loop                       
            DUP 4+ HERE - ,               ( compile loop target )
            HERE SWAP ! ; IMMEDIATE        ( compile exit addr  )
                                                               
: +LOOP     ?COMP 3 ?PAIRS  COMPILE +loop                      
            DUP 4+ HERE - ,               ( compile loop target )
            HERE SWAP ! ; IMMEDIATE        ( compile exit addr )
 .THEN                                                         
( leave if else then                             01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
: LEAVE     ?COMP COMPILE leave ; IMMEDIATE                    
                                                               
: IF        ?COMP COMPILE 0branch HERE 0 , 2 ; IMMEDIATE       

: IF+       ?COMP COMPILE +branch HERE 0 , 2 ; IMMEDIATE       
                                                               
: THEN      ?COMP 2 ?PAIRS HERE OVER - SWAP ! ; IMMEDIATE      
                                                               
: ELSE      ?COMP 2 ?PAIRS COMPILE branch HERE 0 ,             
            SWAP 2 [COMPILE] THEN 2 ; IMMEDIATE                
                                                               
.THEN                                                          

                                                               
( begin until while again repeat                 01:30 04/21/92 )
COMPILER? .IF                                                  
: BEGIN     ?COMP HERE 1 ; IMMEDIATE                           
                                                               
: UNTIL     ?COMP 1 ?PAIRS COMPILE 0branch                     
            HERE - , ;  IMMEDIATE                              
                                                               
: WHILE     ?COMP [COMPILE] IF 4+ ; IMMEDIATE                  

: AGAIN     ?COMP 1 ?PAIRS COMPILE branch                      
            HERE - , ; IMMEDIATE                               
                                                               
: REPEAT    ?COMP >R >R [COMPILE] AGAIN R> R> 4-               
            [COMPILE] THEN  ; IMMEDIATE                        
.THEN                                                          
                                                               
( convert literal dliteral                       01:30 04/21/92 )
COMPILER? .IF                                                  
                                                               
( n --- )                                                      
: LITERAL   ?COMP COMPILE lit , ; IMMEDIATE                    
                                                               
( d --- )                                                      
: DLITERAL  ?COMP COMPILE dlit SWAP , , ; IMMEDIATE            
                                                               
( d1 ^string1 --- d2 ^string2 )                                
: CONVERT   BEGIN   1+ DUP >R C@ BASE @ DIGIT>                 
            WHILE   SWAP BASE @ UM*                            
                    DROP ROT BASE @ UM* D+ R>                  
            REPEAT  R> ;                                       
.THEN                                                          
( number?                                        01:30 04/21/92 )
          
-HEADERS
( ^str --- d flag )                                            
: inumber?  DPL ON                           ( default to single )
            0 0 ROT DUP 1+ C@                  ( --- d addr char )
            ASCII -  =                           ( sign present )
            ABS  DUP >R  +                ( if sign skip over it )
            CONVERT                           ( convert 1st part )
            DUP C@  ASCII .  =                ( decimal present )
            IF    DUP >R CONVERT              ( convert 2nd part )
                  DUP  R> - 1-  DPL !         ( store dec place )
            THEN  R>                                  ( get sign )
            IF    >R DNEGATE R>                   ( and apply it )
            THEN  C@ DUP BL = SWAP 0= OR ;            ( ret flag )

( number, /number                                01:30 04/21/92 )
                                                               
: inumber,  0= ?UNDEF DPL @ 1+                                 
            IF        [COMPILE] DLITERAL                       
            ELSE DROP [COMPILE] LITERAL                        
            THEN  ;                                            
                                                               
: i/number  0= ?UNDEF DPL @ 1+ 0=                              
            IF   DROP                                          
            THEN ;                                             
                                                               

( NUMBER? NUMBER, /NUMBER                        01:30 04/21/92 )

VARIABLE vNUMBER?  VARIABLE vNUMBER,  VARIABLE v/NUMBER        

                                                               
: /NUMBER   v/NUMBER PERFORM ;                                 
: NUMBER,   vNUMBER, PERFORM ;                                 
: NUMBER?   vNUMBER? PERFORM ;                                 
                                                               
: INTEGER   ['] inumber? vNUMBER? !                            
            ['] i/number v/NUMBER !                            
            ['] inumber, vNUMBER, ! ;                          
        
HEADERS
( init-vocs                                      01:30 04/21/92 )
                                                               
( --- ; initialize vocab pointers in RAM                        )
: SET-VOCS  VOC-LINK                                           
            BEGIN   @ DUP                                      
            WHILE   DUP  4 - @                                 
                    OVER 8 + @ !                               
            REPEAT  DROP ;                                     
                                                               
: SET-ENVIRO	( RPSIZE, SPSIZE, LOCALSIZE <- TOS )
		LOCALSIZE !
		SPSIZE !
		RPSIZE !
;

( cold, 											RTE 01:30 04/21/92)

: COLD     
		{{	           ( disable interrupts on this level )    
		INITIALIZED 4+ 7FFF OVER FFFF AND - ERASE	( CLOBBER RAM )
		INIT-DP @ DP !                 
		SETDSW
		INIT-SIO	( init the serial I/O hardware ) 
		INIT-INPUT-BUFFS	( Allocate space for serial input buffers )
		INIT-QUEUE	( initialize serial input queues and flow control )
		COMINSIG  OFF    	( PID for wait SERIAL IN, NO WAITING ) 
		AUXINSIG  OFF     	( PID for wait AUX SERIAL IN ) 
		ROOT		 		( create root task )
		INIT-FORTH @  ['] FORTH 12 + @  !                  
		INIT-VOC-LINK @ VOC-LINK !                       
		SET-VOCS  
		INTEGER	
   	10000 RAMBASE !         ( SET RAM BASE )
		INIT-LAST @ LAST ! 
		>IN OFF  SPAN OFF  DPL OFF  NO-SKIP OFF 
  		RTSIZE 2/ DUP out 		( setup stacks and local storage scope )
		SET-ENVIRO
		['] IDLE BUILD-TCB SPAWN 
  	    SWITCH @ 80 AND 0= IF 
	  		['] KBDAEMON BUILD-TCB SPAWN 
		THEN 
		RTSIZE DSSIZE tcb-end  	( setup stacks and local storage scope )
		SET-ENVIRO
		[COMPILE] [  [COMPILE] FORTH DEFINITIONS 
		MULTITASK 	 					( launch ! )
		INITFLAG INITIALIZED !			( SYSTEM INITIALIZED )
	    2000 MACROSIZE !				( SETUP MACRO AREA SIZE )
		EMINIT 		                    ( init the emerald local vars )
		['] PADINIT PADINITVECT !    	( setup the tablet restart init )
		BTNMAN-BUSY LOCK				( BUTTON MAN BUSY )
		40 INIT-DELAY !					( CARROLL INITIALIZATION DELAY )
		['] KB-TERM	BUILD-TCB SPAWN		( spawn kb term window handler )
  		['] BTNMAN BUILD-TCB SPAWN   	( spawn button manager task )
		SWITCH @ 80 AND IF
			['] GETKB UKEY !  
			['] PUTBUF UEMIT !  
			['] PUTKB KBOUTVECT ! 		( USE STANDARD OUTPUT FOR KB OUT )
			START-KB 
			SWITCH @ 4 AND IF CONFIGURATION THEN 
			INTERP
		ELSE
				SWITCH @ 4 AND IF DIAGNOSTICS THEN
		THEN
		EMERALD  
;

HEX 

EXTENSIONS .IF
( ident                   RTE 01:30 04/21/92)
: IDENT 
		  CR CR ." ANSI-86 FORTH Emerald Display "  .VERSION ." (ROM)"    
         CR ." Copyright 1992 RealTime Engineering "
         CR ." Ready!" CR
		  CR ABORT ; 

.THEN

( Output control for forth programmers )

: >ERR  ( To the error reporting window manager )
	['] PUTC UEMIT !
;

: >SCR   ( To the display character driver )
	['] PUTCH UEMIT !
;

: >WDO  ( To the ansi window manager )
	['] PUTC UEMIT !
;

DECIMAL
: PUTBUF
	DUP	EXITCHAR @ = IF 
		DROP >WDO   
	ELSE
		DUP LF = IF
			DROP
		ELSE
		DUP CRET = IF 
				TEXTBUF >QUE LF TEXTBUF >QUE 
			ELSE 
				TEXTBUF >QUE 
			THEN
		THEN
	THEN 
;
HEX

: >BUF
	['] PUTBUF UEMIT !
;

: CURSKB<  ( GET CHARACTER STREAM FROM CHARACTER QUEUE HANDLER )
	['] CURSKB UKEY !
;

: >COM
	['] PUTCOM UEMIT !
;

: COM<
	['] GETCOM UKEY !
;

: >AUX
	['] PUTAUX UEMIT !
;

: AUX<
	['] GETAUX UKEY !
;

: GETKB
	KBBUF QUE>  
;

: PUTKB
	KBBUF >QUE	( SAVE CHARACTER )
;

: >NULL
	['] DROP UEMIT !
;
                                                               
( abort                                          01:30 04/21/92 )
                                                               
: ABORT     S0 @ SP!     
            [ COMPILER? .IF ]                                  
            [COMPILE] [  [COMPILE] FORTH DEFINITIONS           
            [ .THEN ]  QUIT ;                                  

( quit                                           01:30 04/21/92 )
COMPILER? .IF          

: INTERP
	>IN OFF   [COMPILE] [ 
   BEGIN   
		R0 @ RP! 
   	CR QUERY  
		BREAKFLAG OFF
   	INTERPRET  ?STACK                 
   	STATE @ 0=                                  
   	IF   ." ok"  THEN                           
   AGAIN 
;
                                                               
: QUIT      
	OUTSTOPPED OFF		( TURN ON FLOW CONTROL )
  	S0 @ SP!
  	INTERP
;                                            
.ELSE                                                          
                                                               
: QUIT      BEGIN  R0 @ RP!  ( MAIN )                          
            AGAIN ;                                            
                                                               
.THEN                                                          
                                                               
( memory dump for debugging, 32-bit addresses    01:30 04/21/92 )
COMPILER? .IF  DECIMAL                                         
                                                               
( addr length --- )                                            
: DUMP      BASE @ >R HEX CR CR 9 SPACES  16 0                 
            DO   I 3 .R LOOP 2 SPACES ." 0123456789ABCDEF"     
            OVER + SWAP DUP 15 AND XOR                         
            DO   CR I 0 8 D.R SPACE  I 16 + I 2DUP             
                 DO    I C@ SPACE 0 <# # # #> TYPE             
                 LOOP  2 SPACES                                
                 DO    I C@ DUP 32 < OVER 126 > OR             
                       IF  DROP ASCII .  THEN  EMIT            
                 LOOP                                          
            16 +LOOP CR R> BASE ! ;                            
                                                               
HEX .THEN                                                      
( stack dump for debugging                       01:30 04/21/92 )
COMPILER? .IF  DECIMAL                                         
                                                               
( --- )                                                        
: .S        BASE @ >R DEPTH ?DUP                               
            IF    DUP 0> IF
			 	   		0 SWAP 1-                                    
                  		DO   DEPTH I - 1- PICK                       
                       		DUP CR DECIMAL 11 .R                    
                       		HEX ."  (" 0 8 D.R ."  h)"              
                  		-1 +LOOP                                     
				   ELSE
				   	HEX ." <STACK ERROR> SP = " SP@ . ." S0 = " S0 @ . CR
					THEN
            ELSE  CR ." <empty>"                               
            THEN  CR  
 	   	HEX ." SP = " SP@ . ." S0 = " S0 @ . CR
		R> BASE !                               
;
                                                               
HEX .THEN                                                      

( forget for debugging                           01:30 04/21/92 )
COMPILER? .IF                                                  
: FORGET    ' >NAME CURRENT @ CONTEXT @ <>                     
            ABORT" declare vocabulary"                         
            >R VOC-LINK @                                      
            BEGIN R@ OVER U<               ( trim vocab chain )
            WHILE [COMPILE] FORTH DEFINITIONS                  
                  @ DUP VOC-LINK !                             
            REPEAT                                             
            BEGIN DUP 8 + @ @                                  
                  BEGIN  N>LINK @ DUP R@ U<                    
                  UNTIL  OVER 8 + @ !         ( update thread )
                  @ ?DUP 0=                                    
            UNTIL R> DP ! EVEN ;                               
.THEN                                                          
  
( list dictionary words for debugging            01:30 04/21/92 )
: WORDS     BASE @ >R HEX CR CR CONTEXT @ @ ?DUP               
            IF   BEGIN DUP DUP                                 
                       0 <# # # # # # #> TYPE SPACE .NAME      
                       OUT @ 3C >                              
                       IF   CR                                 
                       ELSE OUT @ 14 MOD ?DUP                  
                            IF  14 SWAP - SPACES               
                            THEN                               
                       THEN N>LINK @ DUP 0= ?TERMINAL DUP      
                            IF  KEY DROP  THEN OR              
                 UNTIL DROP                                    
            ELSE ." Empty vocabulary"                          
            THEN CR CR R> BASE ! ;                             

: H. 0 <# # # # # # # # # #> TYPE ;

( DUMP VARIABLES )

: VARS     BASE @ >R HEX CR CR CONTEXT @ @ ?DUP               
            IF   BEGIN                                 
			 			DUP NAME> @ var = IF
						DUP
                       2DUP 0 <# # # # # # #> TYPE SPACE .NAME 
						18 OUT @ - SPACES
						NAME> >DATA DUP H.
						20 OUT @ - SPACES
						." - " 
						@ DUP H. ." /" DECIMAL .  CR HEX
                       THEN N>LINK @ DUP 0= ?TERMINAL DUP      
                            IF  KEY DROP  THEN OR              
                 UNTIL DROP                                    
            ELSE ." Empty vocabulary"                          
            THEN CR CR R> BASE ! ;                             

( DUMP LOCAL VARIABLES )
: DO-LVARS
	['] PAD	( PCB, ' PAD <- TOS )
	BEGIN
		DUP >NAME .NAME 
		18 OUT @ - SPACES
		2DUP >BODY W@ + DUP . @ H. CR 
		DUP [']	LINK <>     
		?TERMINAL NOT AND
	WHILE
		>LINK @ NAME>
	REPEAT
   DROP  
;

: LVARS    
   BL WORD FIND 0= IF
		DROP ACTIVETASK @		( DISPLAY CURRENT TASK IF NO PID )
	ELSE
		FINDTCBLINK	( SEARCH FOR TASK )
	DUP 0< IF
			DROP NOTFOUND
		THEN
	THEN                              
	DO-LVARS
;

( set bootup literals                            01:30 04/21/92 )
: NOOP ;                                                       

INCLUDE TASKER.FTH     ( include the multitasking )
INCLUDE CHARSET.FTH		( character set for bitmapped display )
INCLUDE PATTERNS.FTH	( Line and area fill patterns )

PANEL=640X400 .IF 
	INCLUDE GRAF640.FTH	( graphics utilities, drawing, scrolling, 640 )
.ELSE
	INCLUDE GRAF512.FTH	( graphics utilities, drawing, scrolling, 512 )
.THEN

EMERALD? .IF
	INCLUDE SINCOS.FTH		( SIN / COS Table, 16 Bit int * 0-359 )
.THEN
EAFB NOT .IF
	INCLUDE POLYGONS.FTH	( polygon drawing routines )
.THEN
EMERALD? .IF
	INCLUDE TOUCHPAD.FTH	( touchpad handler )
	INCLUDE EMERALD.FTH		( Emerald decoder ) 
.THEN

EVEN 

FORTH DEFINITIONS HEX                                          
LATEST INIT-FORTH !    ( top word in dictionary )
LATEST INIT-LAST !     ( nfa highest word )
THERE  INIT-DP !       ( first available addr in RAM )

' FORTH 0A + INIT-VOC-LINK !                                   

