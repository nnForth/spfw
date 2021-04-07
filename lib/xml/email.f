\ email.f Leo Wong  18 May 2001 +
\ Display e-mail addresses of prominent Forth XML experts

S" JENX.F" INCLUDED

: first  -cBuff ;
: /first  cBuff @+ CR TYPE SPACE  -cBuff ;
: /last   cBuff @+ TYPE SPACE  -cBuff ;
: email   tBuff @+ S" addr" AttValue TYPE ;

S" les1.xml" INCLUDED
