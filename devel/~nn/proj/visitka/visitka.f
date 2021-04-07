\ $Id$
\ Author: Nicholas Nemtsev
\ Creation time: 2020-11-15 21:33

\ размер визитки
\ на входе размер картинки в пиксел€х (Ўх¬) и размер высоты в мм
\ на выходе размер холста в пиксел€х, чтобы визитка была 9x5
90 CONSTANT V_WIDTH
50 CONSTANT V_HEIGHT

: vs { wp hp hm \ wm wp1 hp1 -- wp1 hp1 }
    wp hm * hp / TO wm
    hp V_HEIGHT * hm / TO hp1
    wp V_WIDTH * wm / TO wp1
    wp1 hp1
;

3970 4102 45 vs SWAP . . CR
