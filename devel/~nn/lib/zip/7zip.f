\ $Id: 7zip.f,v 1.5 2013/02/26 19:06:40 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2006-11-10 15:07

REQUIRE [[ ~yz/lib/automate.f   \ ]
REQUIRE WIN-ERROR ~nn/lib/message.f

MODULE: 7ZIP-MODULE

WINAPI: CreateObject 7za.dll

\ STDAPI CreateObject(
\    const GUID *classID, 
\    const GUID *interfaceID, 
\    void **outObject)

CREATE CLSID_CFormat7z  Z" {23170F69-40C1-278A-1000-000110070000}" clsid, 
CREATE CLSID_CFormatZIP Z" {23170F69-40C1-278A-1000-000110010000}" clsid, 
CREATE IID_IInArchive   Z" {23170F69-40C1-278A-0000-000600600000}" clsid, 
CREATE IID_IOutArchive  Z" {23170F69-40C1-278A-0000-000600A00000}" clsid, 
CREATE IID_IOutStream   Z" {23170F69-40C1-278A-0000-000300040000}" clsid,
CREATE IID_IInStream    Z" {23170F69-40C1-278A-0000-000300030000}" clsid,

\ CLSID_CFormat7z clsid-len DUMP CR
\ IID_IInArchive  clsid-len DUMP CR

EXPORT 
:  test { \ oArchive oOutStream x1 x2 outObject -- }
    ComInit
    AT outObject
    IID_IInArchive
    CLSID_CFormat7z
    CreateObject .WIN-ERROR outObject . CR
\    COutFileStream *outFileStreamSpec = new COutFileStream;
\    CMyComPtr<IOutStream> outFileStream = outFileStreamSpec;
\    if (!outFileStreamSpec->Create(archiveName, false))
\    {
\      PrintError("can't create archive file");
\      return 1;
\    }
  
  
  
  ComDestroy
    BYE
;

;MODULE


test
