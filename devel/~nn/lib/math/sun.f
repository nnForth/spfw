\ $Id: sun.f,v 1.4 2005/06/02 18:57:11 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-05-31 12:25

MODULE: SUNRISE-MODULE

: N/N>F ( n1 n2 -- )  SWAP S>D D>F S>D D>F F/ ;

EXPORT
\ 1. first calculate the day of the year
: DAY-OF-YEAR { y m d \ N1 N2 N3 -- n }
\	N1 = floor(275 * month / 9)
    275 m  9 */ TO N1
\	N2 = floor((month + 9) / 12)
    m 9 + 12 / TO N2
\	N3 = (1 + floor((year - 4 * floor(year / 4) + 2) / 3))
    y y 4 / 4 * - 2 + 3 / 1+ TO N3
\	N = N1 - (N2 * N3) + day - 30
    N1 N2 N3 * - d + 30 -
;

PRIVATE
\ 2. convert the longitude to hour value and calculate an approximate time
: APPROXIMATE-RISE-TIME ( N flongitude -- f )
\    lngHour = longitude / 15
    DATA>FLOAT 15. D>F F/  \ FDUP F>D D. CR
\    if rising time is desired:
\      t = N + ((6 - lngHour) / 24)
    6. D>F FSWAP F- 24. D>F F/ S>D D>F F+
    FLOAT>DATA
;

: APPROXIMATE-SET-TIME ( N flongitude -- f )
\    lngHour = longitude / 15
    DATA>FLOAT 15. D>F F/
\    if setting time is desired:
\      t = N + ((18 - lngHour) / 24)
    18. D>F FSWAP F- 24. D>F F/ S>D D>F F+
    FLOAT>DATA
;

\ 3. calculate the Sun's mean anomaly
\    M = (0.9856 * t) - 3.289
: M ( f1 -- f2)
   DATA>FLOAT
   9856 10000 N/N>F F* 
   3289 1000 N/N>F F-

\ 4. calculate the Sun's true longitude
: L
    L = M + (1.916 * sin(M)) + (0.020 * sin(2 * M)) + 282.634
    NOTE: L potentially needs to be adjusted into the range [0,360) by adding/subtracting 360

5a. calculate the Sun's right ascension
    
    RA = atan(0.91764 * tan(L))
    NOTE: RA potentially needs to be adjusted into the range [0,360) by adding/subtracting 360

;MODULE
\ EOF
: doy 2005 6 2 DAY-OF-YEAR ;
{{ SUNRISE-MODULE
doy . CR
doy 28. D>F FLOAT>DATA APPROXIMATE-RISE-TIME DATA>FLOAT F>D D. CR
doy 28. D>F FLOAT>DATA APPROXIMATE-SET-TIME DATA>FLOAT F>D D. CR

doy 28. D>F FLOAT>DATA APPROXIMATE-RISE-TIME M DATA>FLOAT F>D D. CR
}}
