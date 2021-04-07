(  Working with forth modules
   Copyright [C] 2000 D.Yakimov day@forth.org.ru
)

: MODULE: ( "name" -- old-current tag )
\ start a forth module
\ Если такой модуль уже существует, продолжить компиляцию в него
  >IN @ ['] ' CATCH
  IF >IN ! VOCABULARY GET-CURRENT
     ALSO LATEST NAME> EXECUTE DEFINITIONS
  ELSE 
     NIP GET-CURRENT SWAP ALSO EXECUTE DEFINITIONS
  THEN
  1297040469 ( 'MODU' tag )
;

: EXPORT ( old-current -- old-current )
\ export some module definitions
    1297040469 <> IF -2011 THROW THEN
    DUP SET-CURRENT
    1297040469
;

: PRIVATE DEFINITIONS ;

: ;MODULE ( old-current -- )
\ finish the module
   1297040469 <> IF -2011 THROW THEN
   SET-CURRENT PREVIOUS
;

: {{ ( "name" -- )
\ Кладет в ORDER wordlist, к-ый даст "name"
\ или vocabulary если "name" - vocabulary
        DEPTH >R
        ALSO ' EXECUTE
        DEPTH R> <>             IF      \ wid on the stack?
             CONTEXT !          THEN
; IMMEDIATE

: }}
   PREVIOUS
; IMMEDIATE
