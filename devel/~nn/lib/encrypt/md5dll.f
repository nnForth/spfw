REQUIRE ?FREE ~nn/lib/tools.f

MODULE: MD5-MODULE

WINAPI: MD5Init md5.dll
\ void MD5Init(struct MD5Context *ctx)
WINAPI: MD5Update md5.dll
\ void MD5Update(struct MD5Context *ctx, unsigned char const *buf, unsigned len);
WINAPI: MD5Final md5.dll
\ void MD5Final(struct MD5Context *ctx, unsigned char digest[16]);
WINAPI: MD5Full md5.dll
\ void MD5Full(unsigned char const * inBuffer, int length, unsigned char *outBuffer);
WINAPI: MD5ContextSize md5.dll

\ USER-VALUE fh
\ USER-VALUE buf
\ USER-VALUE info
1024 VALUE MD5bufsize

: md5file { digest a u \ fh buf info -- }
    [NONAME
    a u R/O OPEN-FILE-SHARED THROW TO fh
    MD5ContextSize ALLOCATE THROW TO info
    info MD5Init DROP
    MD5bufsize ALLOCATE ?DUP 
    IF info FREE DROP
       fh CLOSE-FILE DROP
        THROW THEN TO buf
    BEGIN buf MD5bufsize fh READ-FILE THROW ?DUP WHILE
      buf info MD5Update DROP
    REPEAT
    digest info MD5Final DROP
    NONAME] CATCH DUP IF >R 2DROP DROP R> THEN
    info ?FREE
    buf ?FREE
    fh ?DUP IF CLOSE-FILE DROP THEN
;

CREATE DIGIT$
  48 B, 49 B, 50 B, 51 B, 52 B, 53 B, 54 B, 55 B, 56 B, 57 B,
  97 B, 98 B, 99 B, 100 B, 101 B, 102 B,

MACRO digest-alloc " 16 TEMP-ALLOC DUP TO digest "
EXPORT
WARNING @ WARNING 0!

: MD5File ( digest a u -- ior ) md5file ;
: MD5Init ( -- MD5context) MD5ContextSize ALLOCATE DUP THROW MD5Init DROP ;
: MD5Update ( a u MD5Context --) >R SWAP R> MD5Update DROP ;
: MD5Final ( digest MD5context --) >R R@ MD5Final DROP R> FREE THROW ;


WARNING !

: MD5SUM { a u \ digest -- digest }       digest-alloc  u a MD5Full DROP digest ;
: MD5FILE { a u \ digest -- digest ior }  digest-alloc  a u md5file digest SWAP ;

: MD5>S ( digest -- a u) 
    <#
        DUP 15 + 
        DO 
            I B@ DUP 15 AND DIGIT$ + B@ HOLD
            4 RSHIFT DIGIT$ + B@ HOLD
        -1 
        +LOOP
        0 0 #>
;

: S>MD5 { a u \ digest -- digest }
    digest-alloc
    BASE @ >R HEX
    a 16 u 2/ MIN 0
    DO
        DUP I 2* CHARS + 2 S>NUM
        digest I + B!
    LOOP
    R> BASE !
    digest
;

: MD5-ALLOC ( digest -- digest1 ) 16 DUP ALLOCATE THROW DUP >R SWAP MOVE R> ;

;MODULE

REQUIRE \EOF ~nn/lib/tools.f
\EOF

\ test
REQUIRE TIMER-RESET ~nn/lib/timer.f

10000 VALUE N#
: [TEST]  PAD S" ABCDEFGHIJKLMNOPQRSTUVWXYZ" MD5Full ;
: SPEED-TEST2 [ DECIMAL ]
  CR ." md5 test for " N# . ." loops in milliseconds is "
    TIMER-RESET  N# 0 DO [TEST] LOOP  .ELAPSED
;

10000 CONSTANT #TESTSPACE

CREATE TESTSPACE #TESTSPACE ALLOT  TESTSPACE #TESTSPACE BL FILL

: SPEED-TEST
   CR ." MD5 TEST: BUFFER OF " #TESTSPACE . ." SPACES DONE " N# . ." TIMES IS "
   TIMER-RESET N# 0 DO  PAD TESTSPACE #TESTSPACE MD5Full  LOOP  .ELAPSED
   CR ." HASH IS: " PAD MD5String TYPE  CR
;

: .MD5 ( a u -- ) 2DUP PAD ROT ROT CHARS MD5Full PAD MD5String TYPE SPACE  ." '" TYPE ." ' " CR ;

: MD5Test ( -- ) \ complete test with correct results and founded ones !
  ." MD5 test suite results:"
  CR ." The correct results are: (Fred Warren's message dated 8Nov00 18:37)"

  CR ." d41d8cd98f00b204e9800998ecf8427e ''"
  CR ." 4144e195f46de78a3623da7364d04f11 'a'"
  CR ." ce1473cf80c6b3fda8e3dfc006adc315 'abc'"
  CR ." 6f9ab83227f65f9b86c380e2c9c33031 'message digest'"
  CR ." 35020d67a52d8e915330f0a77f676bbf 'abcdefghijklmnopqrstuvwxyz'"
  CR ." 86056d805455c8448f6c09404c3db624 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'"
  CR ." 903f43f5c1f384fc267110bf07caec04 '12345678901234567890123456789012345678901234567890123456789012345678901234567890'"
\  CR ." f38898bb69bb02bccb9594dfe471c5c0 '10,000 spaces'"
  CR ." The MD5test Results are:" CR
  S" " .MD5
  S" a"  .MD5
  S" abc"  .MD5
  S" message digest" .MD5
  S" abcdefghijklmnopqrstuvwxyz" .MD5
  S" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" .MD5
  S" 12345678901234567890123456789012345678901234567890123456789012345678901234567890" .MD5 
  ( RFC1939 POP3 :)
\  S" <1896.697170952@dbc.mtview.ca.us>tanstaaf" .MD5
\  TESTSPACE #TESTSPACE .MD5
  SPEED-TEST CR
  [TEST] PAD MD5String TYPE CR
;

REQUIRE ENV ~nn/lib/win/env.f
: filename
    S" COMPUTERNAME" ENV S" NNN" COMPARE 0=
    IF
         S" e:\home\distr\xp\xpsp1_en_x86.exe" 
    ELSE S" E:\var\cdr\citrix\fr3cd_mfxp10_ws2k3.exe" THEN
;
: MD5FileTest
    TIMER-RESET
    PAD filename MD5File THROW
    PAD MD5String TYPE CR
    .ELAPSED CR
;

MD5Test
MD5FileTest
