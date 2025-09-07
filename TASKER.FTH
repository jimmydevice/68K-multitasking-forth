( TASKER.FTH                                 RTE 19:32 09/10/92)
( Preemptive multitasker for FORTH+ )
( Written by J.D. Industrial Control Resources, 1992 )
( This tasker supports multiple concurrent tasks in a preemptive )
( priority scheduling scheme that uses bids for process resources. )
( This method was described in a paper from SUN on a multiprocessing )
( resource manager for multiple machines on a network, this method was )
( used instead of a priority queue because the sustem has to examine every )
( process control block for timer control information for the realtime )
( portion of the code. )
( Priorities are based on a bidding scheme, Each process has a priority )
( example: if task1 = priority 1 and task2 = priority 2 then task1 will )
( run twice as often as task2, for a two task system. )
( The bidding process takes place every clock cycle, processes that win )
( the bid - whoever has the biggest pot, gets a quanta [1 clock cycle ] )
( of time, the accumulated bid for that task is then zeroed for fairness )
( Clock cycles are based on a 5 Ms. timer interrupt. The timer address )
( is at 50006 and is a word [ 16 bits ]. The timer is initialized with )
( the value 240H = 576D is a 5 Ms. interval, Therefore the system swap )
( timer is = 5 Ms. / quanta. )

( The system saves and restores the context of the task by manipulating )
( the return address and status register on the system stack and by )
( saving and restoring the registers on the system stack )

( PAUSE is implemented by calling the context switch thru a TRAP vector )
( and swaps out the current task, a blocked I/O process is handled this way )

( This System supports I/O streams with the vectors UKEY / UEMIT and UABORT )

( Timer based tasks are given a initial count and a restore count )
( the tasker will restart a timer task when the wait period has expired )

( The system consumes a small percentage of processor time )
( running the IDLE process, IDLE handles flow control for serial )
( I/O ports, this prevents the interrupts from being shut down for a )
( long period, ~ 20 MS max waiting for the uart output buffer to clear )

( Processes that don't use their full quanta may relinquish time by )
( performing a PAUSE instruction. The pause instruction calls the )
( tasker via a trap 0 instruction. The instruction path for a trap 0 )
( bi-passes the timer handler routines, Leaving the timer registers )
( as they were. )

EVEN

HEX                                                             

( the registers are pushed on to the stack, stack pointer saved )
( on swap, the registers are mapped out thus )

( [A0-A7 / D0-D7] --> -[SP], This allows re-entrant code for assembly proc )

( this is the local variable table for each process. The system creates )
( a TCB - "task control block" when a task is spawned by & NAME )
( or when build-tcb is executed. )

( this set used for task swapping, contains I/O, Status and links )

(  0: A0: Task-link, a circular queue pointer, links to next task in queue )
(  4: A1: State    0< = sleeping, 0= = active, 0> = waiting n ticks,-- )
(  8: RP: Return stack pointer after swap out, regs are pushed here. )
( 0C: Base task, points to CFA of task in process )
( 10: UEMIT, output or pipe vector for this task ) 
( 14: UKEY, input or pipe input vector for this process )
( 18: U?TERMINAL, SIGNAL for this process, can be used as a semaphore )
( 1C: UABORT, ABORT vector for this process )

( points to TCB of current process )
VARIABLE ACTIVETASK 

( points to TCB of root process )
VARIABLE ROOTTASK 

( link to previous task, Used to de-allocate task )
VARIABLE LASTTASK 

( link to last  spawned task, Used for I/O re-direction )
( Current process re-entry thread )
VARIABLE PROCESS-NAME 

( Time in ticks from startup, 10 Ms resloution )
VARIABLE TICKS 4 ALLOT

( Pointer to stack area for tasks )
VARIABLE HEAP 

FFFF EQU LOCK-PROCESS

( returns address of local variable for this task )
( runtime for local variables )
FORTH

: TCB>LOCAL	( ACCESS SYMBOLIC LOCAL VARIABLES )
	ACTIVETASK @ - 
;

: LASTTASK>LOCAL	( GET LASTTASK SPAWNED LOCAL VARIABLE AREA )
	LASTTASK @ TCB>LOCAL
;
	

( general register set, Stack frame at swapout )

(  0: D0: General register <-- Top of stack )
(  4: D1: General register )
(  8: D2: General register )
(  C: D3: General register )
( 10: D4: General register )
( 14: D5: General register )
( 18: D6: Word pointer )
( 1C: D7: Offset register )
( 20: A0: General address register )
( 24: A1: General address register )
( 28: A2: General address register )
( 2C: A3: General address register )
( 30: A4: IP Current instruction pointer )
( 34: A5: BP Current base page pointer )
( 38: A6: SP Current stack pointer )
( 3C: CCR: Condition code register, for state restore <-- TOS at RTE, )
( 3E: PC: Current return address on stack at interrupt time <-- BOS )

VARIABLE LOCALSIZE 		( SIZE OF THIS PROCESSES LOCAL SPACE )
VARIABLE SPSIZE
VARIABLE RPSIZE


EVEN
CODE PAUSE       
	0 # TRAP,    ( generate a trap to the IRQ routine i.e. Swap )
NEXT, END-CODE ( we get to try it again later )


VARIABLE IDLE-TCB		( SAVES IDLE'S TCB ADDRESS FOR CONTROL )

EAFB .IF				( STRIPPED DOWN FLOW CONTROL HANDLER )

CODE IDLE         ( IDLE - idle task )
 		ACTIVETASK L. , A0 MOVEA,	( get active task address )
		A0 IDLE-TCB , L. MOVE,		( Set idle-task )
       50000 # A1 L. MOVEA, 		( get address of port A )
	  	INSTOPPED # A3 L. MOVEA, 	( Get input stopped flag addr )
1$:  	0 # TRAP, 					( Swap out )
		7 # priority 3 + d(A0) B. BTST, ( Check if flow control requested ? )
		1$ BEQ,						( If == 0, just swap out )
		(A3) D0 L. MOVE,			( Get instopped flag )
		3$ BGT,						( if No input flow control, skip )
		-2 # D0 L. CMPI, 			( check the flag )
		3$ BNE,					  	( Allready sent, ELSE send ctrl-S )
2$:  	2 # 01 d(A1) BTST,			( check current sio status )
	  	2$ BEQ, 					( send a xoff if tx not busy )
		CTRL-S # 3 d(A1) B. MOVE,	( send a ctrl S )
		-1 # (A3) L. MOVE,			( Set flag to indicate ctrl s sent )
3$:	1 # priority d(A0) L. MOVE, ( Reset priority to low = 1 )
		1$ W. BRA,	 			( swap out, Wait for nothing )
END-CODE 

.ELSE

CODE IDLE         ( IDLE - idle task )
 		ACTIVETASK L. , A0 MOVEA,	( get ACTIVE TASK ADDRESS )
		A0 IDLE-TCB , L. MOVE,		( SET IDLE-TASK )
       50000 # A1 L. MOVEA, 		( get address of port A )
       50008 # A2 L. MOVEA, 		( get address of port B )
	  	INSTOPPED # A3 L. MOVEA, 	( Get input stopped flag addr )
	  	AUXINSTOPPED # A4 L. MOVEA, ( Get aux input stopped flag addr )
1$:  	0 # TRAP, 					( SWAP OUT )
		7 # priority 3 + d(A0) B. BTST, ( CHECK IF FLOW CONTROL REQUESTED ? )
		1$ BEQ,						( IF == 0, JUST SWAP OUT )
		(A3) D0 L. MOVE,			( Get instopped flag )
		4$ BGT,						( if No input flow control, skip )
		-2 # D0 L. CMPI, 			( check the flag )
		4$ BNE,					  	( Allready sent, ELSE send ctrl-S )
2$:  	2 # 01 d(A1) BTST,			( check current sio status )
	  	2$ BEQ, 					( send a xoff if tx not busy )
		CTRL-S # 3 d(A1) B. MOVE,	( send a ctrl S )
		-1 # (A3) L. MOVE,			( Set flag to indicate ctrl s sent )
( AUX PORT ------------ )
4$:	(A4) D0 L. MOVE,			( get auxinstopped flag )
		6$ BGT,						( if No input flow control, skip )
		-2 # D0 L. CMPI, 			( check the flag )
		6$ BNE,					  	( Allready sent, ELSE send ctrl-S )
5$:  	2 # 01 d(A2) BTST,			( check current sio status )
	  	5$ BEQ, 					( send a xoff if tx not busy )
		CTRL-S # 3 d(A2) B. MOVE,	( send a ctrl S )
		-1 # (A4) L. MOVE, 			( Set flag to indicate ctrl s sent )
6$:	1 # priority d(A0) L. MOVE, ( RESET PRIORITY TO LOW = 1 )
		1$ W. BRA,	 			( swap out, WAIT FOR NOTHING )
END-CODE 
.THEN

( utilities                                  RTE 16:07 03/22/89 )

: ^NEXTTASK  @ ;          ( task -- gets current tasklink TCB )

: FINDTCBLINK     ( Nfa ->LAST, TBC-ADDR, OR -1, Returns TCB Address for named task )
	ACTIVETASK @ DUP @		( GET HEAD +1 OF PROCESS TABLE )
	BEGIN 
		DUP basetask + @  3 PICK <> 	( IF NAME <> NAME WERE LOOKING FOR )
		OVER ACTIVETASK @ <> 	( AND NOT END OF TASK LIST )
		AND
	WHILE
		SWAP DROP DUP @	 	  			( NEXT ADDRESS )
	REPEAT
	DUP basetask + @  3 PICK <> 	( IF NAME <> NAME WERE LOOKING FOR )
	IF 
       -1 
	THEN
;

: TASKNAME
	ACTIVETASK @ basetask + @ >NAME .NAME 
;

: FINDTCB  ( NfA ->LAST, TBC-ADDR, OR -1, Returns TCB Address for named task )
		FINDTCBLINK
		-ROT 2DROP ( FIX THE STACK )
;

EXTENSIONS .IF

: WAIT-FOR-READY       ( WAIT FOR TASK TO ENTER NON-EXEC STATE )
   FINDTCB DUP 0< IF DROP EXIT THEN
       4+ BEGIN DUP @ 0> WHILE PAUSE REPEAT DROP
;
.THEN


ASSEMBLER

( ERROR TRAPPING -------------------------------------------------------- )

( TRAPS                                      RTE 12:00 06/30/89 )
L: BUSTRAP   M< A0-A7/D0-D7 >M -(SP) MOVEM,  ( push context on stack )
	(RP)+ -(SP) W. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
   ' BUSERR # W MOVE, NEXT2 W. BRA,        

L: ADRTRAP   M< A0-A7/D0-D7 >M -(SP) MOVEM,  
	(RP)+ -(SP) W. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
   ' ADRERR # W MOVE, NEXT2 W. BRA,

L: ILLTRAP   M< A0-A7/D0-D7 >M -(SP) MOVEM,  
	(RP)+ -(SP) W. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
   ' ILLERR # W MOVE, NEXT2 W. BRA,

L: CHKTRAP   M< A0-A7/D0-D7 >M -(SP) MOVEM,  
   ' CHKERR # W MOVE, NEXT2 W. BRA,

L: OVTRAP    M< A0-A7/D0-D7 >M -(SP) MOVEM,  
 ' TRAPVERR # W MOVE, NEXT2 W. BRA,

L: PRIVTRAP  M< A0-A7/D0-D7 >M -(SP) MOVEM,  
	(RP)+ -(SP) W. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
   ' ?EXCPT # W MOVE, NEXT2 W. BRA,

L: TRACETRAP M< A0-A7/D0-D7 >M -(SP) MOVEM,  ( save for restart )
	M< A0-A7/D0-D7 >M -(SP) MOVEM, 			( save for display )  
	0 d(RP) -(SP) W. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	2 d(RP) -(SP) L. MOVE,	( and PC )
   ' TRACE # W MOVE, NEXT2 W. BRA,

L: DIV00  	  M< A0-A7/D0-D7 >M -(SP) MOVEM,  
	(RP)+ -(SP) W. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
	' 0DIVIDE # W MOVE, NEXT2 W. BRA,

L: SPURIOUSTRAP  M< A0-A7/D0-D7 >M -(SP) MOVEM,
	(RP)+ -(SP) L. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
   ' SPURERR # W MOVE, NEXT2 W. BRA,

L: UNINITTRAP          
L: BUGTRAP3      
L: BUGTRAP4      
L: BUGTRAP6       
L: BUGTRAP7    
   M< A0-A7/D0-D7 >M -(SP) MOVEM,  ( push context on stack )
	(RP)+ -(SP) L. MOVE,	( status )
	0 # -(SP) W. MOVE,		( Push 0 )
	(RP)+ -(SP) L. MOVE,	( and PC )
   ' UNINIT # W MOVE, NEXT2 BRA,

PROC NEXT2     ( BRANCH FOR SWAPPING TASK )
   (W) A0 MOVE,   (A0) JMP,           
END-PROC

MACRO TRACE-ON
	A700 # SR MOVE,	  	( Trace on )
END-MACRO

MACRO TRACE-OFF
	2700 # SR MOVE,	  	( Trace off )
END-MACRO
                                                               
( error handling                             RTE 12:00 06/30/89)
: !CSP         SP@ CSP ! ;                                        
: ?COMP        STATE @ 0= ABORT" Comp only" ;              
: ?STACK       SP@ S0 @ SWAP U< ABORT" Stack Uv" ;         
: ?EXEC        STATE @ ABORT" Exec only" ;                   
: ?PAIRS       <> ABORT" Struc?" ;                  
: ?DECIMAL     BASE @ 0A <> ABORT" Not Base 10" ;        
: ?CSP         SP@ CSP @ <> ABORT" Def incomp" ;     
: ?LIMIT       HERE LIMIT @ 200 - U> ABORT" Dict Ov" ;      
: ?UNDEF       ABORT" is undefined" ;                             
: ?DEPTH       DEPTH 1- SWAP < ABORT" stack" ;              
: ?UNDEFINED   ABORT" undef" ;                          

CODE EXITTRAP	( return from exception )
				(SP)+ M< A0-A7/D0-D7 >M L. MOVEM,                  
                RTE, 
END-CODE

: TRACE   ( trace a machine instruction, show pc and status )
		." PC = " DF. ."   STATUS = " BWF. CR
		SHOWREGS
	EXITTRAP
;

: SHOWREGS ( Display registers after a trap instruction, simple diagnostics )
   HEX
   0 SETATTR ( SETUP FOR STANDARD CHARACTER SET )
   0 SETDISP 0 SETDRAW ( MAKE SURE WE CAN SEE IT )
   ." D0=" DF.           (  0: D0: General register <-- Top of stack )
   ."  D1=" DF.      (  4: D1: General register )
   ."  D2=" DF.      (  8: D2: General register )
   ."  D3=" DF. CR   (  C: D3: General register )
   ." D4=" DF.           ( 10: D4: General register )
   ."  D5=" DF.      ( 14: D5: General register )
   ."  D6=" DF.      ( 18: D6: Word pointer )
   ."  D7=" DF. CR   ( 1C: D7: Offset register )
   ." A0=" DF.           ( 20: A0: General address register )
   ."  A1=" DF.      ( 24: A1: General address register )
   ."  A2=" DF.      ( 28: A2: General address register )
   ."  A3=" DF. CR   ( 2C: A3: General address register )
   ." IP/A4=" DF.           ( 30: A4: IP )
   ."  W/A5=" DF.      ( 34: A5: BP Current base page pointer )
   ."  SP/A6=" 8- DF.   ( 34: A6: SP Current stack pointer )
   ."  RP/A7=" DF. CR   ( RETURN POINTER )
	( ACTIVETASK @ RESTART PAUSE )	( START UP CONSOLE TASK )
;


EXTENSIONS .IF

: SYSTAT
	>WDO BEGIN HOME PS AGAIN 
;

: STACK-PROBE  ( CHECK IF STACK PROBLEMS )
   RP@ SP@ 4- 
;


: CHECK-STACK-PROBE ( REPORT STACK PROBLEMS IN TASKS )
   	SP@ <> IF
       	>COM
       	." SP STACK ERR, TASK " TASKNAME CR 
       	SHOWREGS
			S0 @ SP@ < IF			( SET TYPE OF CRASH )
				proc-crashed-spuv	( SP UNDERFLOW )
			ELSE
				proc-crashed-spov	
			THEN
			TASKSTATE !	( SEND IT BYE BYE )
   	THEN
   	RP@ <> IF 
       	>COM
       	." RET STACK ERR, TASK " TASKNAME CR 
       	SHOWREGS
			R0 @ RP@ < IF
				proc-crashed-rpuv ( RP UNDERFLOW )
			ELSE
				proc-crashed-rpov	
			THEN
			TASKSTATE !	( SEND IT BYE BYE )
   	THEN
;
.THEN
   
: ?EXCPT        CRASH-ANALYSIS -1 ABORT" 68k Excep" ;                   
: ADRERR        CRASH-ANALYSIS -1 ABORT" Addr Err" ;                      
: BUSERR        CRASH-ANALYSIS -1 ABORT" Bus Err" ;                         
: ILLERR        CRASH-ANALYSIS -1 ABORT" Ill ins" ;               
: SPURERR       CRASH-ANALYSIS -1 ABORT" Spurs int" ;                         
: UNINIT        CRASH-ANALYSIS -1 ABORT" Unin int" ;                         
: 0DIVIDE   	 CRASH-ANALYSIS -1 ABORT" /0" ;          
: CHKERR    	 -1 ABORT" Chk Fault" ;          
: TRAPVERR 	 -1 ABORT" OV Trap" ;          

: PS-HEAD
." PROCESS   PROCESS-ID   (RP)     STDIN     STDOUT    SIGNAL    STATE  " CR
;
HEADERS

: TIME 
	TICKS @ >R ' EXECUTE TICKS @ R> - 5 * . ." Ms." CR
; 


: PS			( display process status )
	CR 
   PS-HEAD
	ACTIVETASK @ DUP 
	BEGIN
   SHOWTASK
( 0C: Base process, points to process running, for restart, enquiry )
   @ DUP ACTIVETASK @ =
	UNTIL
	2DROP 
;

: CRASH-ANALYSIS
	>COM 	( REDIRECT OUTPUT FOR THIS TASK TO THE SCREEN AND AUX )
	CLS 0 SETDISP 0 SETDRAW
	PS
	CR
   ACTIVETASK @ SHOWTASK DROP  CR
	." PC = " DF. ."   STATUS = " BWF. CR
	SHOWREGS
	." LAST ERROR = " LASTERROR @ . 
	." LAST COMMAND = " LASTCMD @ >NAME .NAME CR ( DISPLAY ERROR, LAST CALLED )
   ." SP = " SP@ . ." RP = " RP@ . CR
   ." STACK = " .S CR ." RETURN STACK = " .RP
   ACTIVETASK @ DO-LVARS CR VARS
;
: .RP
   RP@ BEGIN DUP @ . 4+ DUP R0 @ = ?TERMINAL OR UNTIL DROP CR
;


: SHOWTASK ( ACTIVETASK <- TOS, ACTIVETASK-> TOS )
	>R R@ basetask + @ >NAME .NAME 0A OUT @ - SPACES
(  0: A0: Task-link, links to next task in queue )
	R@ DF. 3 SPACES
	R@ rpswap + @ DF. 
(  4: A1: State    0< = sleeping, 0= = active, 0> = waiting n ticks)
	3 SPACES
(  8: RP: Stack pointer after swap out )
	( Show I/O )
	R@ ukey + @ >NAME .NAME 2A OUT @ - SPACES
	R@ uemit + @ >NAME .NAME 33 OUT @ - SPACES
	R@ u?terminal + @ >NAME .NAME 3C OUT @ - SPACES
	R@ taskstate + @ 
   DUP sleeping = 			IF ." SLEEPING       " DROP	ELSE 
   DUP blocked-input = 	IF ." WAIT FOR INPUT " DROP	ELSE 
   DUP signal = 			IF ." WAIT FOR SIGNAL" DROP	ELSE 
   DUP quesig = 			IF ." WAIT FOR QUEUE " DROP	ELSE 
   DUP timer-sleep = 		IF ." TIMER          " DROP	ELSE 
   DUP proc-crashed = 		IF ." ***CRASHED***  " DROP ELSE 
   DUP proc-crashed-spuv = IF ." SP Underflow   " DROP ELSE 
   DUP proc-crashed-spov = IF ." SP Overflow    " DROP ELSE 
   DUP proc-crashed-rpuv = IF ." RP Underflow   " DROP ELSE 
   DUP proc-crashed-rpov = IF ." RP Overflow    " DROP ELSE 
   DUP proc-crashed-ill = 	IF ." Illegal Ins    " DROP ELSE 
   0= IF 				       ." RUNNING        " ELSE
	     TIMER-COUNT @ 0<= IF  ." ACTIVE         " ELSE
		      TIMER-COUNT @ U. ." TIMING         "
   THEN THEN THEN THEN THEN THEN THEN THEN THEN THEN THEN THEN THEN
	CR
	R>
;

( spawn the task --------------------------------------------------------- )
: & ' BUILD-TCB SPAWN ;		

( NAME ->LAST, TBC-ADDR, OR -1, Returns TCB Address for named task )
: TCB?     
   ' 		( get the process name )
	FINDTCB	( SEARCH FOR TASK )
	DUP 0< IF
		 DROP NOTFOUND
  	THEN
;

: NOTFOUND
		>NAME .NAME  ." Not found" CR
;

: KILL	( NAME - kills first process with NAME )
   ' 		( get the process name )
	FINDTCBLINK	( SEARCH FOR TASK )
	DUP 0< IF
			3 NDROP NOTFOUND
		ELSE
			{{ @L SWAP !L }} 
			CR >NAME .NAME  ." killed " CR
		THEN
; 

: RESTART	( TCB <- TOS, RESTART A PROCESS )
   DUP SLEEP-TASK		( SHUT IT UP, DON'T CONTINUE )
	DUP SETPROCSTACK  	( RESTORE PROCESS STACK FOR RESTART )
   WAKE    ( RESTART )
;

: SLEEP-TIMER
	  timer-sleep TASKSTATE ! PAUSE
;

( multitasker                                RTE 12:25 04/13/89 )

: SLEEP-TASK   ( PID --- Suspend task, swap out immediately )    
		taskstate + ON 
; 

: SLEEP
	ACTIVETASK @ SLEEP-TASK PAUSE
;
: TIMER-SLEEP         ( PID --- Suspend task, swap out immediately )    
		taskstate + timer-sleep SWAP !L 
; 

: WAIT         ( TICKS PID --- defer PID task for TICKS, swap out )
		SWAP OVER timer-count + !L
	   timer-sleep SWAP taskstate + !L 	( tell were sleeping )
;               

: WAKE        ( PID ---, Wake up a task, swap current out immediately )
		 taskstate + OFF 
;              

: TIMER	  	( WAITS FOR N CLOCK TICKS, USES SWAPPING )
		ACTIVETASK @ WAIT PAUSE TIMER-COUNT ON	( RESET TIMER - OFF )
;

( multitask, single, process-shell                 RTE 13:25 05/02/89 )

: MULTITASK    
	{{      ( INTERRUPTS OFF )
   TICKS OFF TICKS 4+ OFF 	( RESET CLOCK )
   240 50006 W!       		( 200 Hz timer, 5 Ms. )
   6E 50005 C!        		( enable breaks, RxRDY, timer ints )
   5000E C@ DROP      		( start timer ) 
   }}		           		( enable interrupts on this level )    
;

( the process shell is not needed if the task is immortal or not restart. )

: PROCESS-SHELL	( encloses task, allows graceful exit on completion )
	1 PRIORITY !
	ACTIVETASK @ basetask + 	( get this tasks base word address pointer ) 
	PERFORM						( run the task in background ) 
	proc-crashed TASKSTATE !	( OOPS, UNNORMAL EXIT )
	PAUSE
;


: ROOT		( build the root task. )
   EVEN THERE DUP ,  					( task link )
	DUP LASTTASK !L 					( Last task spawned )
	DUP ACTIVETASK !L					( set up the initial task links )
   ROOTTASK !L 						( save root task for fatal abort )
	root-tcb-block DP @ 				( Setup local variables )
	size-of-root-tcb-block
	CMOVE								( copy root's tcb to ram )
	tcb-end ALLOT						( allocate system local variables )
	^LIMIT DUP HEAP !	   				( initialize the heap pointer )
	LIMIT !								( SET LIMIT )                                       
;

CODE NULL NEXT, END-CODE 

( build a TCB, SP and RP are sizes for the stacks, PROC is process CFA )
( BASE-ADDRESS is location of TCB, LOW address, allows for user memory mgmt )

( allocate and copy local variables from root to process )
: ALLOCLOCAL ( allocate local variables )
	ACTIVETASK @ uemit + DP @  	( FROM / TO )
	LOCALSIZE @ uemit -	4+		( SIZE )
	DUP ALLOT					( FIX DP )
	CMOVE						( COPY PARENT'S LOCAL TO CHILD )
;

: BUILD-TCB ( CFA <-- TOS build a task control block )
	EVEN 					( Get even address context area ) 
   HERE DUP >R ,  			( link address, TCB ON STACK )
	running ,    			( task status - RUNNING ) 
   ,	           			( save processes name )
	HEAP @ DUP , DUP ,		( SETUP RETURN STACK BASE AND DUMMY SWAP STACK )
	RPSIZE @ - ,			( SETUP DATA STACK BASE ADDRESS )
   ALLOCLOCAL				( allocate local space )
   R@ SETPROCSTACK  		( Get tcb AND SETUP PROCESS STACK )
	RPSIZE @ SPSIZE @ +		( CALCULATE TOTAL PROCESS CONTEXT SIZE )
	NEGATE DUP HEAP +!		( FIX THE HEAP )
	LIMIT +!				( AND THE DP LIMIT )
   R>		    	   		( exit with TCB address )
;


( CALLED WITH TCB <- TOS )
( FIXES RPSWAP TO POINT TO CORRECT ADDRESS FOR SWAP )
( SETS UP R0 AND S0 FOR STACK BASES FOR RESET )

CODE SETPROCSTACK     			( SETUP PROC STACK, COPY PARENT TO CHILD  )
		(SP)+ A1 L. MOVEA,		( GET TCB ADDRESS )
		r0 d(A1) A0 L. MOVEA,	( GET RETURN STACK BASE ADDRESS )
		NEXT2 #	-(A0) L. MOVE,	( link to next )
		2000 # -(A0) W. MOVE,	( Status register )
		s0 d(A1) A2 L. MOVE, 	( SET RETURN POINTER )
		A2 -(A0) L. MOVE,		( Set proc's SP 38: A6: SP )
		' PROCESS-SHELL # -(A0) L. MOVE,		( 34: A5: W )
		' PROCESS-SHELL >BODY # -(A0) L. MOVE,	( 30: A4: IP )
		0B # D0 L. MOVE,		( GET NULL COUNT )
1$:	-(A0) CLR,	 			( A0 AT END, CLEAR OUT REGS FOR START )
		1$ D0 DBRA,
		A0 rpswap d(A1) L. MOVE, ( FIX THE RETURN STACK SWAP ADDRESS )
		NEXT,
END-CODE

( LINK TASKS TCB INTO THE CIRCULAR TASK QUEUE )
: SPAWN ( TCB <- spawn the task in background )
	{{ LASTTASK @ @ OVER ! LASTTASK @ !  ( setup links to task )  }}
;

( multitasker:  interrupt routine            RTE 12:08 09/22/87)

ASSEMBLER                                                       

EVEN

( Tasker-I/O ver 2.0 - By JD, Realtime engineering )
PROC SIOIRQ
   M< A0-A6/D0-D7 >M -(RP) L. MOVEM,  	( push context on stack )
   050000 # A0 L. MOVEA,   			( get base address of SIO )
   05 d(A0) D7 B. MOVE, 				( get the interrupt status register )
	D7 D6 B. MOVE,						( save status )
   066 # D6 B. ANDI,    				( check for serial I/O )
   swapper W. BEQ,         			( No characters, a swap signal )

( serial I/O handler code, sets status bits, buffers character )

L: sioirq      ( A0 contains the base address for the SIO ) 

	02 # D7  BTST, 						( check break bit int status )
	nobreak BEQ,
	5 # SWITCH 3 + , B. BTST,  			( check if break should reset sys )
	ECLD W. BNE,						( RESET SYSTEM ON BREAK )
	BREAKFLAG # A1 L. MOVEA, 			( save break status )
	-1 # (A1) L. MOVE,
	50 # 02 d(A0) B. MOVE,				( clear out the break )
L: nobreak		
	01 # D7  BTST,						( Check serial input port #1 )
	sio2 W. BEQ,						( Go check serial port 2 )
	QUEBUF , A1 L. MOVEA, 				( queue base )
	HEAD # A2 L. MOVEA,
	TAIL # A3 L. MOVEA, 
   COMINSIG # A4 L. MOVEA,    			( activate TASK )
	INSTOPPED # A5 L. MOVEA, 			( input stopped )
	OUTSTOPPED # A6 L. MOVEA,
	QUEBUFSIZE , D4 L. MOVE,			( get queue buffer size )
L: sio2ent		
	(A2) D2 L. MOVE, 					( get head pointer )
	(A3) D3 L. MOVE,					( get tail pointer )
	01 d(A0) D0 B. MOVE, 				( get status )
	03 d(A0) D1 B. MOVE, 				( get char from the sio input port )
   (A6) L. TST,
	noxon BGT, 							( if outstopped flag > 0 raw mode )
	CTRL-S # D1 B. CMPI, 				( check for X off )
	noxoff BNE,         				( Not xoff )
	-1 # (A6) L. MOVE,					( set the stopped flag )
	sio2 BRA,
L: noxoff
	CTRL-Q # D1 B. CMPI, 				( check for X ON )
	noxon BNE,	        				( Not XON )
	(A6) L. CLR,						( reset the stopped flag )
   sio2 BRA,
L: noxon	
	D1 0 d(A1, D2) B. MOVE, 			( save the character in the buffer )
   (A4) L. TST,            			( check if process pending input )
   intmrmode BEQ,          			( == 0 , no pend input from any task )
	A4 D5 L. MOVE,						( Save address )
   (A4) A4 L. MOVEA,       			( get pointer to process block )
   taskstate d(A4) L. CLR, 			( set state for active )
	D5 A4 L. MOVEA,						( Get old address )
   (A4) L. CLR, 						( Clobber i/o hold flag )
L: intmrmode
	01 # D2 L. ADDQ,					( increment and wrap at byte boundry )
	D4 D2 L. CMP,						( check for wrap )
	nowrap BNE,							( No wrap )
	D2 L. CLR,							( wrap the pointer )
L: nowrap
	D2 (A2) L. MOVE,					( save the sio head pointer offset )
	(A5) L. TST,
	sio2 BNE,							( raw input or stopped )
	D3 D2 L. SUB,						( check head - tail )
	quesize BGE,						( HEAD > TAIL ??? )
	D4 D2 L. ADD,						( D2 = size + FREE = USED )
L: quesize
	D4 D5 L. MOVE,						( compute size )
	2 # D5 L. ASR,						( /4 )
	D5 D4 L. SUB,						( = 3/4 of total size )
	D4 D2 L. CMP,						( Is buffer 3/4 full ?? )
	sio2 BLT,							( Buffer isn't full yet )
L: sendxoff
	-2 # (A5) L. MOVE,					( set stopped flag, stopped, req ^s )
	IDLE-TCB , A5 L. MOVEA,				( GET IDLE-TASK TCB ADDRESS )
	80 # priority d(A5) L. MOVE,    	( SET PRIORITY HIGH, MAKE RUNNABLE )
L: sio2			

	( serial input port #2, setup the pointers )
		
   050008 # A0 L. MOVEA,   			( get base address of SIO )
	06 # D7  BTST, 						( check break bit int status )
	auxnobreak  BEQ,
	AUXBREAKFLAG # A1 L. MOVEA,			( save break status )
	-1 # (A1) L. MOVE,
	50 # 02 d(A0) B. MOVE,				( clear out the break )
L: auxnobreak	
   0 # 1 d(A0) BTST,	    			( check if character in buffer ? )
	sioexit BEQ,						( No character ?, exit )
	AUXBUF , A1 L. MOVEA, 				( queue base )
	AUXHEAD # A2 L. MOVEA,
	AUXTAIL # A3 L. MOVEA, 
   AUXINSIG # A4 L. MOVEA,    			( activate TASK )
	AUXINSTOPPED # A5 L. MOVEA, 		( input stopped )
	AUXOUTSTOPPED # A6 L. MOVEA,
	AUXBUFSIZE , D4 L. MOVE,			( get aux queue buffer size )
	sio2ent W. BRA,						( Go check serial port 2 )
            
L: sioexit 		
	08 # D7 B. ANDI,    				( check for swap pending )     
	swapdone W. BEQ, 					( serial all done, no swap, exit )

( we have a TIMER swap signal, lets swap out the current task )

L: swapper
	TICKS # A5 L. MOVEA, 	
	1 # (A5) L. ADDQ, 		    		( increment the HIGH tick counter )
   notickovflow BNE,           		( No wrap to 0 )
   1 # 4 d(A5) L. ADDQ,  	    		( increment the tick counter )
L: notickovflow

   05000F # A5 L. MOVEA, 				( reset the timer int )
   (A5) B. TST,		   				( reset the timer int )

( for all tasks - do : ?timer: if timer , sum proirity : find max )
(  d1 is clock increment to handle non-timer generated swap signal )

( REGISTER USAGE - )
( D0 = MAX PRIORITY, A1 = HIGHEST PRIORITY TASK  )

	1 # D1 L. MOVE,						( SET CLOCK DECREMENT )

L: noticks	   							( entry for PAUSE )
   ACTIVETASK # A6 L. MOVEA,   		( get pointer to current task )
   (A6) A4 L. MOVEA,    				( get TCB address of current task )
	LASTTASK , A2 L. MOVEA,				( Save last task address )
	A4 A1 L. MOVEA,						( Save task pcb for priority check )
	A4 A3 L. MOVEA,						( Save last task address )
   A4 A5 L. MOVEA,             		( Save old address )
	D0 L. CLR,							( Set starting priority to 0 )

L: weightloop							( Weight tasks, figure who runs )
	taskstate d(A4) D3 L. MOVE,			( Get status / priority )
	timer-sleep # D3 L. CMP,			( Check if timer task sleeping? )
	dosleeptimer BEQ,					( a sleeping timer task, do the clock )
	timer-count d(A4) L. TST,			( Get timer count, if =0 not ttask )
   notimer BLE,                		( <=0, task not a timer job )
L: dosleeptimer
   D1 timer-count d(A4) L. SUB, 		( decr wait timer count IF TIMER ) 
	notimer BGT,						( IF > 0, Don't bump priority )
	priority d(A4) D3 L. MOVE,			( Get and set priority )
	timer-init d(A4) D2 L. MOVE, 		( Get timer init )
   D2 timer-count d(A4) L. MOVE, 		( reset the timer count for this task )

L: notimer 
	cdtimer d(A4) L. TST,	  			( CHECK IF TIMER = 0 )
	nocdtimer BLE,						( YES, DON'T DECREMENT )
	D1 cdtimer d(A4) L. SUB,  			( TIMER = TIMER-1 )
L:	nocdtimer 
	D3 L. TST,							( check status )
	notaskswap BLT,						( if < 0, task not running )
	priority d(A4) D3 L. ADD,			( Add weight to priority )
	D3 taskstate d(A4) L. MOVE,			( Save new task weight )
	D0 D3 L. CMP,						( Check weight )
	notaskswap BLT,						( Weight > previous task )
	D3 D0 L. MOVE,						( Save new weight )
	A4 A1 L. MOVEA,						( Save task tcb address )
	A3 A2 L. MOVEA,						( Save last task address )

L: notaskswap							( entry for task not swapping )
	A4 A3 L. MOVEA,						( Save last task address )
   (A4) A4 L. MOVEA,   	    		( get next link address )
   A4 A5 L. CMPA,              		( Done ? )
   weightloop BNE,						( Nope, loop until end of task struc )

	taskstate d(A1) L. CLR,				( Reset priority to bottom, do task )
                         
( at this point the system stack contains all registers and CCR / PC )

   RP rpswap d(A5) L. MOVE,    ( save return stack address, A5 - LAST TASK )

( context for current process all swapped out )
( A1 contains pointer for task to swap in )

L: swapproc    ( swap the process pointed at by RP into system )

   A1 (A6) L. MOVE,    				( Save Tcb of current task )
   A2 LASTTASK , L. MOVE,				( SAVE Last task address )
   rpswap d(A1) RP L. MOVEA, 			( get new context stack address )

L: swapdone	
	(RP)+ M< A0-A6/D0-D7 >M L. MOVEM, 	( swap new one in )
   RTE,                				( Powie, start next task )

L: pause	( This is the entry for the suspend task routine )
	2700 # SR MOVE,			  	 		( Don't let timer swap clobber )
   M< A0-A6/D0-D7 >M -(RP) L. MOVEM,  	( push context on stack )
	D1 L. CLR,					 		( SET CLOCK DECREMENT )
	noticks W. BRA,
END-PROC

( ENABLE IRQ                                 RTE 12:24 09/22/87)
                                                                
EVEN

CODE >SR ( sr mask --- )                                        
        (SP)+ D0 MOVE,                                          
        D0 SR MOVE,                                                 
        NEXT, END-CODE                                          

( DANGER! DANGER! WILL ROBINSON, THIS IS HAZARDOUS TO THE HEALTH OF THE )
( INTERRUPT SYSTEM, USE WITH EXTREME CAUTION )

: {{    ( disable interrupts for all words inside the brackets )
    2700 >SR    ( set the status register I level 7 )
;

: }}    ( re-enable the interrupts )
    2000 >SR    ( set the status register to level 0 )
;
EVEN

( MAILBOX AND FIFO ROUTINES FOR INTERPROCESS COMMUNICATIONS ----------- )

( QUEUE ROM POINTERS AND CONSTANTS )
0 	EQU qdata   ( POINTER TO QUEUE RAM POINTERS )
4 	EQU qsize   ( PHYSICAL SIZE OF QUEUE )
08 EQU qbase   ( BASE ADDRESS OF QUEUE )
0C EQU qesize  ( ELEMENT SIZE 1 / 4 BYTES )

( QUEUE RAM POINTERS AND PROCESS POINTER )
0 EQU qhead    ( HEAD POINTER )
4 EQU qtail    ( TAIL POINTER )
8 EQU process  ( PROCESS TO ACTIVATE )

( ROM CONSTANTS FOR Queue Element size )
1 EQU byte
4 EQU double


CODE ?QUE 	( QUEUE <- TOS  CHECK IF SOMTHING IS IN FIFO )
		(SP) A0 L. MOVEA, 			( get pointer to the fifo structure )		
		(A0) A1 L. MOVE,			( Get QUE STRUCTURE VARIABLE address )
		qtail d(A1) D0 L. MOVE,  	( get the tail POINTER )
		(A1) D0 L. CMP, 			( Head == tail ??? )
		D0 SNE,   D0 W. EXT,        ( Expand bits )          
		D0 EXT,   D0 (SP) MOVE,   	( Save status )
NEXT,   END-CODE        

CODE QUE>	( FIFO, RETURNS CHARACTER )
		(SP) A0 L. MOVEA, 			( get pointer to the fifo )		
		(A0) A1 L. MOVEA,  			( get QUE STRUCTURE VARIABLE address )
		qtail d(A1) D0 L. MOVE,  	( get the tail POINTER )
		qesize d(A0) D3 L. MOVE,  	( get element size )
L: fiforetry						( retry point for swapout )
	    (A1) D0 L. CMP,				( if equal, nothing )
		getfifo BNE,				( fifo empty )
		ACTIVETASK , A3 L. MOVEA,	( GET ACTIVE TASK ADDRESS )
		A3 process d(A1) L. MOVE,	( MARK PROCESS )
		quesig # taskstate d(A3) L. MOVE,		( SET SIGNAL )
		0 # TRAP,					( swap out )
		fiforetry BRA,				( try to get a word again )
L: getfifo							( get the character / word )
		qbase d(A0) A2 L. MOVEA, 	( Get BASE ADDRESS )
		1 # D3 L. CMPI,				( CHECK IF SIZE IS BYTE ? )
		getqword BNE,
		D2 L. CLR,					( CLEAR D2 CHARACTER DATA )
		0 d(A2, D0) D2 B. MOVE,		( get the character from the buffer )
		gotqdata BRA,				( HAVE QUE DATA )
L: getqword
		0 d(A2, D0) D2 L. MOVE,		( get the character from the buffer )
L: gotqdata
		D2 (SP) L. MOVE,			( push character / word to stack )
		D3 D0 L. ADD,				( increment BY SIZE )
		qsize d(A0) D0 L. CMP,  	( ADDRESS == TO LIMIT ? )
		noqwrap BNE,				( NO, CONTINUE )
		D0 L. CLR,					( RESET QUE )
L: noqwrap
		D0 qtail d(A1) L. MOVE,  	( SAVE the tail POINTER )
		NEXT,						( end )
END-CODE

CODE ?QUE>	( FIFO, RETURNS CHARACTER, OR -1 IF EMPTY )
		(SP) A0 L. MOVEA, 			( get pointer to the fifo )		
		(A0) A1 L. MOVEA,  			( get the DATA address )
		qtail d(A1) D0 L. MOVE,  	( get the tail POINTER )
	    (A1) D0 L. CMP,				( if equal HEAD = TAIL , nothing )
		chkfifo BNE,				( fifo empty )
		-1 # (SP) MOVE,				( RETURN EMPTY FLAG )
		NEXT,
L: chkfifo							( get the character / word )
		qbase d(A0) A2 L. MOVEA, 	( Get BASE ADDRESS )
		D2 L. CLR,					( CLEAR D2 CHARACTER DATA )
		0 d(A2, D0) D2 B. MOVE,		( get the character from the buffer )
		D2 (SP) L. MOVE,			( push character / word to stack )
		NEXT,						( end )
END-CODE

 CODE >QUE	( CHAR, FIFO, PUTS CHARACTER ON FIFO )
		(SP)+ A0 L. MOVEA, 			( get pointer to the fifo )		
		(A0) A1 L. MOVEA,			( get DATA address )
		qesize d(A0) D3 L. MOVE,  	( get element size )
		(A1) D0 L. MOVE,			( get the head pointer )
		D3 D0 L. ADD,				( increment )
		qsize d(A0) D0 L. CMP,  	( ADDRESS == TO LIMIT ? )
		fifoiretry BNE,				( NO, CONTINUE )
		D0 L. CLR,					( ELSE WRAP POINTER )
L: fifoiretry						( retry point for swapout )
		qtail d(A1) D0 L. CMP,  	( tail == head +1 w/wrap ? )
		putfifo BNE,				( fifo full )
		0 # TRAP,					( swap out )
		fifoiretry BRA,				( try to get a word again )
L: putfifo							( get the character / word )
		(A1) D1 L. MOVE,			( get the head )
		qbase d(A0) A2 L. MOVEA, 	( Get BASE ADDRESS )
		(SP)+ D2 L. MOVE,			( get character from stack )
		1 # D3 L. CMPI,				( CHECK IF SIZE IS BYTE ? )
		putqword BNE,
		D2 0 d(A2, D1) B. MOVE,		( save character to buffer )
		putqdata BRA,				( HAVE QUE DATA )
L: putqword
		D2 0 d(A2, D1) L. MOVE,		( save character to buffer )
L: putqdata
		D0 (A1) L. MOVE,			( save head pointer )
		process d(A1) A3 L. MOVEA,  ( GET PROCESS TO WAKE )
		quesig # taskstate d(A3) L. CMP,	( CHECK IF REALLY WAITING? )
       noqproc BNE,                ( NOT A QUEUE WAIT, DON'T WAKE )
		process d(A1) L. CLR, 		( CLEAR PROCESS FLAG )
		taskstate d(A3) L. CLR,	  	( CLEAR SIGNAL )
L: noqproc                          
		NEXT,
END-CODE

: QUE		( BUILD A FIFO STRUCTURE, ADDRESS,SIZE <- TOS )
  CREATE 
  THERE , WSIZE 4 * ALLOT 		( RAM FOR HEAD / TAIL / PROCESS ID )
  , , ,	( SIZE, ADDRESS, size of datum 1 / 2 - with mask / 4 )
;

( could have used a quan for these buggers )

EXTENSIONS .IF
: NAME>QUE	( fifo, setup input side of queue handler, named )
	CREATE  , ( save fifo structure pointer )
	DOES>  >QUE ( save to fifo )
;

: QUE>NAME ( fifo, setup output side of queue handler )
	CREATE , ( save fifo struct )
	DOES> QUE> ( Get character )
;
.THEN

( QUEUE DECLARATIONS ------------------------------------------------  )

byte 6C000 3FFF QUE TEXTBUF	    	( text buffer for keyboard text )
byte THERE 20 ALLOT 20 QUE KBBUF		( output buffer for keyboard    )
double THERE 40 ALLOT 40 QUE CMDBUF 	( command buffer for keyboard   )

( SPINLOCK TOOLS, USE NORMAL VARIABLE TO LOCK PROCESS ---------------- )

CODE LOCK			( LOCKS VARIABLE, IF ALREADY LOCKED, SPIN )
	(SP)+ A0 L. MOVEA,
L: lock
	(A0) B. TAS,				( test and set the lock )
	nolock BEQ,					( lock wasn't set, CONTINUE )
	0 # TRAP,					( swap out )
	lock BRA,					( SPIN )
L: nolock					
	NEXT,						( all done )
END-CODE

CODE SPIN		( SPINS, WAITS FOR LOCK TO CLEAR )					
	(SP)+ A0 L. MOVEA,
L: spin
	(A0) B. TST,				( test the lock )
	nospin BEQ,					( not set )
	0 # TRAP,					( ELSE swap out )
	spin BRA,					( then spin )
L: nospin						( bail out, lock free )
	NEXT,
END-CODE


HEX

