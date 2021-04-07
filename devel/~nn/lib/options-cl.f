\ $Id: options-cl.f,v 1.5 2013/02/21 11:11:20 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-07 15:40

REQUIRE OPTIONS-MODULE ~nn/lib/options.f
REQUIRE NumNodes ~nn/lib/list.f

MODULE: OPTIONS-MODULE

VARIABLE NPARG-LIST     \ list of not recognazed command line parameters

EXPORT

: NPARGC ( -- c ) \ number of not recognized c.l. parameters
    NPARG-LIST NumNodes ;
: NPARG ( n - a u)
    NPARG-LIST NNode NodeValue ASCIIZ> ;

: NPARG-EXEC 
    [NONAME NodeValue ASCIIZ> ['] EVALUATE CATCH IF 2DROP THEN NONAME] 
    NPARG-LIST DoList ;

: SCL-PARSE ( a u -- )
    2>R 
    GET-ORDER SP@
    ONLY CL-OPTIONS
    NPARG-LIST 0!
    2R> ROT >R ( указатель стека)
    <TIB
        get-string 2DROP \ skip executable
        BEGIN EndOfChunk 0= WHILE
            get-string SFIND 
            IF  EXECUTE
            ELSE
                S>ZALLOC NPARG-LIST AppendNode
            THEN
        REPEAT
    TIB>
    SP@ R> = 
    IF SET-ORDER 
    ELSE 
        ." STACK ERROR IN SCL-PARSE " DEPTH . CR
        ONLY FORTH 
    THEN
;
: GET-CL GetCommandLineW ASCIIZ> S>TEMP ;
: CL-PARSE  GET-CL SCL-PARSE ; 

;MODULE
