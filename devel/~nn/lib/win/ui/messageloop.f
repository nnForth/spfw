28 CONSTANT /MSG

: MessageLoop ( -- )
  /MSG ALLOCATE THROW >R
  BEGIN
       0 0 0 R@ GetMessageA 0 >
       R@ CELL+ @ WM_CLOSE <> AND
  WHILE
    R@ TranslateMessage DROP
    R@ DispatchMessageA DROP
  REPEAT
  R> FREE THROW
;
