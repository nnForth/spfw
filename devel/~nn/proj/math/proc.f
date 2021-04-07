\ $Id: proc.f,v 1.1 2008/07/30 14:54:37 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2008-07-30 09:09

: .perc? ( целое часть - проценты)
   10000 ROT */ S>D <# # # [CHAR] . HOLD #S #> TYPE SPACE
;
