REQUIRE TIMER-RESET ~nn/lib/timer.f

1000000 VALUE times

: (test) { xt -- }
    TIMER-RESET
    TIME@ 100 PAUSE TIME@
    times 0 DO 2OVER 2OVER xt EXECUTE DROP LOOP
    .ELAPSED CR
;

: test
    ." TIME-COMPARE-S=" ['] TIME-COMPARE-S (test)
    ." TIME-COMPARE  =" ['] TIME-COMPARE (test)
;
test
