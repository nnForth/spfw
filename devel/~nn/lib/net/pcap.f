\ $Id: pcap.f,v 1.1 2005/04/13 12:31:15 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2005-04-13 11:37

\ WinPCap library
\ packet.dll, wpcap.dll

REQUIRE SA" ~nn/lib/string.f
REQUIRE AppendNode ~nn/lib/list.f

WINAPI: pcap_findalldevs_ex wpcap.dll
\  int pcap_findalldevs_ex(char *source, struct pcap_rmtauth *auth,	pcap_if_t **alldevs, char *errbuf)  

WINAPI: PacketGetAdapterNames packet.dll
\ ULONG PacketGetAdapterNames (PTSTR pStr, PULONG BufferSize)

: LIST-OF-ALL-ADAPTERS { \ buf len list -- list }
    512 TO len
    len TEMP-ALLOC TO buf
    0 TO list
    AT len buf PacketGetAdapterNames 
    IF
        buf
        BEGIN BASCIIZ> ?DUP WHILE
            2DUP 0 >UNICODETEMP S>ZALLOC AT list AppendNode
            + 1+
        REPEAT
        DROP
    THEN
    list
;

\EOF
VARIABLE adapt-list
: test
    LIST-OF-ALL-ADAPTERS adapt-list !
    [NONAME 
        NodeValue ASCIIZ> TYPE CR
    NONAME] adapt-list DoList
;
test

