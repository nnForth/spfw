REQUIRE TabControl ~nn/lib/win/ui/controls/tab.f


CLASS: Win1 <SUPER FrameWindow

    TabControl OBJ tab1
        :init auto visible  10 10 pos  300 100 size S" xx" text ;

    Static OBJ st1
        :init auto  20 30 pos  20 10 size  S" text1" text ;
    Edit OBJ e1
        :init auto  40 30 pos  100 10 size ;

    Static OBJ st2
        :init auto  20 40 pos  20 10 size  S" Текст" text ;

    Edit OBJ e2
        :init auto  40 40 pos  100 10 size ;

: TabSelect
    tab1 Current 0=
    IF
        st2 Hide e2 Hide
        st1 Show e1 Show
    THEN    
    tab1 Current 1 =
    IF 
        st1 Hide e1 Hide
        st2 Show e2 Show
    THEN
;
N: TCN_SELCHANGE
    TabSelect
    0
;

M: Create
    Create
    AutoCreate
\    S" dddd" 10 10 100 100  this tab1 Install
    S" tab1 " 0 tab1 Insert
    S" tab2 " 1 tab1 Insert
    TabSelect
;
;CLASS
Win1 POINTER w
: TEST
   Win1 NEW TO w
   0 w Create
   S" Nicholas Nemtsev's Classes" w SetText
\   w GetText ShowMessage
   50 50 300 200 w Move
   w Show
\   w Update
   w Run
   w SELF DELETE
   BYE
    
;

TEST