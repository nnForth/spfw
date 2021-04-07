REQUIRE DEBUG? ~nn/lib/qdebug.f
REQUIRE <EOF> ~nn/lib/eof.f
REQUIRE StartAppAsUserWait ~nn/lib/win/process.f
REQUIRE WIN-VER ~nn/lib/sys/winver.f
REQUIRE ENV ~nn/lib/win/env.f
\ REQUIRE GLOBAL ~nn/lib/globalloc.f
REQUIRE ?ERR" ~nn/lib/error.f

\ UseDLL advapi32.dll

WINAPI: SetSecurityInfo advapi32.dll
WINAPI: GetUserObjectSecurity user32.dll
WINAPI: GetSecurityDescriptorDacl advapi32.dll
WINAPI: GetAclInformation advapi32.dll
WINAPI: InitializeAcl advapi32.dll
WINAPI: GetAce advapi32.dll

0x37F CONSTANT WINSTA_ALL_ACCESS  
0x1FF CONSTANT DESKTOP_ALL_ACCESS 

0x8 CONSTANT INHERIT_ONLY
0x2 CONSTANT AclSizeInformation

1 CONSTANT TokenUser
2 CONSTANT TokenGroups

0 \ typedef struct _ACL_SIZE_INFORMATION { 
1 CELLS -- .AceCount \  DWORD   AceCount; 
1 CELLS -- .AclBytesInUse \  DWORD   AclBytesInUse; 
1 CELLS -- .AclBytesFree  \  DWORD   AclBytesFree; 
CONSTANT /ACL_SIZE_INFORMATION \ } ACL_SIZE_INFORMATION; 

0 \ typedef struct _ACE_HEADER { 
1 -- .AceType \   BYTE AceType; 
1 -- .AceFlags \   BYTE AceFlags; 
2 -- .AceSize \   WORD AceSize; 
DROP
0 \ typedef struct _SID_AND_ATTRIBUTES { 
1 CELLS -- .Sid        \  PSID  Sid; 
1 CELLS -- .Attributes \  DWORD Attributes; 
CONSTANT /SID_AND_ATTRIBUTES




: GetUserObjectDacl { h cbExtra \ cb si psd bPresent bDefaulted pdaclOld pdaclNew info pace -- *ACL }
    0 TO cb
    DACL_SECURITY_INFORMATION TO si
    AT cb cb 0 AT si h GetUserObjectSecurity DROP
    GetLastError ERROR_INSUFFICIENT_BUFFER <> 
        IF 
            0 ?ERR" GetUserObjectSecurity"
        THEN
    cb ALLOCATE THROW TO psd
    DACL_SECURITY_INFORMATION TO si
    AT cb cb psd AT si h GetUserObjectSecurity ?ERR" GetUserObjectSecurity" 
    AT bDefaulted AT pdaclOld AT bPresent psd GetSecurityDescriptorDacl
        ?ERR" GetSecurityDescriptorDac"
    /ACL_SIZE_INFORMATION ALLOCATE THROW TO info
    AclSizeInformation /ACL_SIZE_INFORMATION info pdaclOld GetAclInformation ?ERR" GetAclInformation1"
    info .AclBytesInUse @ cbExtra + TO cb
    cb ALLOCATE THROW TO pdaclNew
    ACL_REVISION cb pdaclNew InitializeAcl ?ERR" InitializeAc"
    info .AceCount @ 0 
    ?DO
        0 TO pace
        AT pace I pdaclOld GetAce ?ERR" GetAce"
        pace .AceSize W@ pace MAXDWORD ACL_REVISION pdaclNew AddAce ?ERR" AddAce"
    LOOP
    psd FREE THROW
    info FREE THROW
    pdaclNew
;


: CalcAceSizeFromSid ( psid -- size )
    8 SWAP GetLengthSid +
;
: AddAccessAllowedAceEx4 {  pSid AccessMask AceFlags dwAceRevision pAcl \ info pace -- ? }
    pSid AccessMask dwAceRevision pAcl AddAccessAllowedAce
    0= IF FALSE EXIT THEN
    /ACL_SIZE_INFORMATION ALLOCATE THROW TO info
    AclSizeInformation /ACL_SIZE_INFORMATION info pAcl GetAclInformation 0= IF FALSE EXIT THEN
    0 TO pace
    AT pace info .AceCount @ 1- pAcl GetAce 0= IF FALSE EXIT THEN
    AceFlags pace .AceFlags C!
    info FREE THROW
    TRUE
;
    
: DeleteMatchingAces { psid pdacl \ pAce info -- }
    /ACL_SIZE_INFORMATION ALLOCATE THROW TO info
    AclSizeInformation /ACL_SIZE_INFORMATION info pdacl GetAclInformation ?ERR" GetAclInformation2"
    DBG( ." AceCount=" info .AceCount @ . CR )
    0 info .AceCount @ 1-
    ?DO \ I . CR KEY 27 = IF BYE THEN
        0 TO pAce
        AT pAce I pdacl GetAce ?ERR" GetAce"
        pAce 2 CELLS + ( .SidStart) psid EqualSid 
            IF I pdacl DeleteAce 
\               DBG( DUP ERR ?DUP IF ." DeleteAce=" . CR ELSE ." DeleteAce Ok" CR THEN )
               DROP THEN
    -1 +LOOP
    info FREE THROW
;

: ADD-ACCESS-ALLOWED-ACE
\  HEX .S
\  WIN-VER 4 = IF 
  AddAccessAllowedAceEx4 
\  ELSE AddAccessAllowedAceEx THEN
  ?ERR" AddAccessAllowedAceEx4"
;

: GrantSessionSIDAccessToWinstationAndDesktop { htok bGrant \ tgs cbtgs psidLogonSession hws pdacl hd -- }
    4096 TO cbtgs
    cbtgs ALLOCATE THROW TO tgs
    AT cbtgs cbtgs tgs TokenGroups htok GetTokenInformation ?ERR" GetTokenInformation"
    FALSE    
    tgs CELL+ tgs @ /SID_AND_ATTRIBUTES * OVER + SWAP
    ?DO
        I .Attributes @ SE_GROUP_LOGON_ID AND
        IF DROP TRUE I .Sid @ ( DUP H. CR) TO psidLogonSession LEAVE THEN
    /SID_AND_ATTRIBUTES +LOOP
    0= ABORT" UNEXPECTED: No Logon SID in TokenGroups"
    GetProcessWindowStation TO hws
    hws ?ERR" GetProcessWindowStation"
        0 TO pdacl
        bGrant
        IF
            psidLogonSession CalcAceSizeFromSid 2*
            hws SWAP GetUserObjectDacl TO pdacl
            psidLogonSession 
            WINSTA_ALL_ACCESS STANDARD_RIGHTS_REQUIRED OR
            ACL_REVISION pdacl 
            AddAccessAllowedAce
\       DBG( DUP ERR ?DUP IF ." AddAccessAllowedAce=" . CR ELSE ." AddAccessAllowedAce ok" . CR THEN )
            ?ERR" AddAccessAllowedAce"
            psidLogonSession
            DESKTOP_ALL_ACCESS STANDARD_RIGHTS_REQUIRED OR
            0x3 ( SUB_CONTAINERS_AND_OBJECTS_INHERIT)  INHERIT_ONLY OR
            ACL_REVISION pdacl 
            ADD-ACCESS-ALLOWED-ACE
        ELSE
            hws 0 GetUserObjectDacl TO pdacl
            psidLogonSession pdacl DeleteMatchingAces 
        THEN

        0 pdacl 0 0 DACL_SECURITY_INFORMATION 7 ( SE_WINDOW_OBJECT) hws SetSecurityInfo ?THROW" SetSecurityInfo1"
        pdacl FREE THROW
    hws CloseWindowStation DROP
    
    GetCurrentThreadId GetThreadDesktop DUP TO hd  ?ERR" GetThreadDesktop"
   
        0 TO pdacl
        bGrant
        IF
           psidLogonSession CalcAceSizeFromSid 2*
           hd SWAP GetUserObjectDacl TO pdacl
            psidLogonSession
            DESKTOP_ALL_ACCESS STANDARD_RIGHTS_REQUIRED OR
            ACL_REVISION pdacl
            AddAccessAllowedAce
\    DBG( DUP ERR ?DUP IF ." AddAccessAllowedAce=" . CR ELSE ." AddAccessAllowedAce ok" . CR THEN )            
            ?ERR" AddAccessAllowedAce"
        ELSE
            hd 0 GetUserObjectDacl TO pdacl
            psidLogonSession pdacl DeleteMatchingAces
        THEN
        0 pdacl 0 0 DACL_SECURITY_INFORMATION 7 ( SE_WINDOW_OBJECT) hd SetSecurityInfo  ?THROW" SetSecurityInfo2"
        pdacl FREE THROW
    hd CloseDesktop DROP
;

USER m_hModule
USER pProfInfo
USER AsLoggedOk

: userenv.dll ( a u -- ?)
    m_hModule @ 0= 
    IF 
        S" userenv.dll" DROP LoadLibraryA DUP ?ERR" LoadLibrary( userenv.dll )"
        m_hModule !
    THEN
    DROP
    m_hModule @ GetProcAddress DUP ?ERR" GetProcAddress"
    API-CALL
;

: m_createEnvironmentBlock     S" CreateEnvironmentBlock"  userenv.dll ;
: m_destroyEnvironmentBlock    S" DestroyEnvironmentBlock" userenv.dll ;
: m_loadUserProfile            S" LoadUserProfileW"        userenv.dll ;
: m_unloadUserProfile          S" UnloadUserProfile"       userenv.dll ;

: CreateEnvironmentBlock ( htok -- )
    1 SWAP APP-ENV-BLOCK m_createEnvironmentBlock ?ERR" m_createEnvironmentBlock"
;
: loadUserProfile { htok \ szUserName cchUserName -- }
    htok ImpersonateLoggedOnUser ?ERR" ImpersonateLoggedOnUser"

    128 TO cchUserName
    cchUserName ALLOCATE THROW TO szUserName
    AT cchUserName szUserName GetUserNameA ?ERR" GetUserName"

    RevertToSelf DROP

    8 CELLS ALLOCATE THROW pProfInfo !
    8 CELLS pProfInfo @ !
    0       pProfInfo @ CELL+ !
    szUserName pProfInfo @ 2 CELLS + !
    pProfInfo @ htok m_loadUserProfile ?ERR" m_loadUserProfile"
;

:NONAME { load_profile htok \ szUserName cchUserName -- }
    APP-ENV-BLOCK 0!
    pProfInfo 0!
    load_profile 
    IF
        RevertToSelf DROP
        AsLoggedOk @ 0= IF htok TRUE ['] GrantSessionSIDAccessToWinstationAndDesktop CATCH IF 2DROP THEN THEN
        htok ['] loadUserProfile CATCH IF DROP THEN
        htok ['] CreateEnvironmentBlock CATCH IF DROP APP-ENV-BLOCK 0! THEN
        htok ImpersonateLoggedOnUser ?ERR" ImpersonateLoggedOnUser"
    THEN
;

: LoadUserProfile ( load_profile? htok -- ) 
    DBG( ." LoadUserProfile[" DUP . ." ]=" )
    LITERAL CATCH ?DUP 
    IF 
        DBG( DUP . CR )
        2DROP 
    ELSE
        DBG( ." ok" CR )
    THEN ;

:NONAME  { htok -- }
    APP-ENV-BLOCK @ ?DUP IF m_destroyEnvironmentBlock DROP THEN
    pProfInfo @ ?DUP 
    IF 7 CELLS + @ htok m_unloadUserProfile DROP 
       pProfInfo @ 2 CELLS + @ FREE DROP
       pProfInfo @ FREE DROP
    THEN
    AsLoggedOk @ 0= IF htok FALSE ['] GrantSessionSIDAccessToWinstationAndDesktop CATCH IF 2DROP THEN THEN
\    htok CloseHandle DROP

    m_hModule @ ?DUP IF FreeLibrary DROP THEN
;

: UnloadUserProfile LITERAL CATCH IF DROP THEN ;

<EOF>

: (StartAppAsUserWithProfile) { si szcmd u1 htok0 evt \ htok szUserName cchUserName profinfo pEnvBlock error -- ? }
    AT htok 1 ( <-TokenPrimary) 2 ( <-SecurityImpersonation) 0 0 htok0 DuplicateTokenEx 
            ?ERR" DuplicateTokenEx"

    htok TRUE GrantSessionSIDAccessToWinstationAndDesktop

    1024 ALLOCATE THROW TO szUserName
    1024 TO cchUserName
    htok ImpersonateLoggedOnUser ?ERR" ImpersonateLoggedOnUser"

    AT cchUserName szUserName GetUserNameA ?ERR" GetUserName"
    RevertToSelf DROP

    8 CELLS ALLOCATE THROW TO profinfo
    8 CELLS profinfo !
    0       profinfo CELL+ !
    szUserName profinfo 2 CELLS + !
    profinfo htok m_loadUserProfile ?ERR" m_loadUserProfile"

    0 TO pEnvBlock
     FALSE htok AT pEnvBlock m_createEnvironmentBlock ?ERR" m_createEnvironmentBlock"

    0 TO error
    evt SetEvent DROP

    pEnvBlock APP-ENV-BLOCK !
    APP-Flags @ CREATE_UNICODE_ENVIRONMENT OR APP-Flags !
    si szcmd u1 htok StartAppAsUserWait DUP 0= IF GetLastError TO error THEN


    pEnvBlock m_destroyEnvironmentBlock DROP

    profinfo 7 CELLS + @ htok m_unloadUserProfile DROP

    htok FALSE GrantSessionSIDAccessToWinstationAndDesktop

    htok CloseHandle DROP

    szUserName FREE THROW
    m_hModule @ FreeLibrary DROP
    error SetLastError DROP
;

0
1 CELLS -- .si
1 CELLS -- .szcmd
1 CELLS -- .htok
1 CELLS -- .sacode
1 CELLS -- .sares
1 CELLS -- .saerr
1 CELLS -- .saevt
1 CELLS -- .saflags
1 CELLS -- .sadir
CONSTANT /SAAUWP

: SAAUWPfree { buf -- }
    GLOBAL
    buf .si @ FREE DROP
    buf .szcmd @ FREE DROP
    buf FREE DROP
    LOCAL
;

:NONAME { buf -- }
    buf .saflags @ APP-Flags !
    buf .sadir   @ APP-Dir !
    buf .si @
    buf .szcmd @ ASCIIZ> 2DUP TYPE CR
    buf .htok @
    buf .saevt @ 
    ['] (StartAppAsUserWithProfile) CATCH ?DUP
    IF buf .saerr ! 2DROP 2DROP FALSE 
    ELSE 
        DUP ERR ( DUP . CR) buf .saerr !
    THEN
    buf .sares !
    ExitCodeProc buf .sacode !
; TASK: SAAUWP

: SAAUWPbuf { si szcmd u1 htok \ buf -- buf }
    GLOBAL
    /SAAUWP ALLOCATE THROW TO buf
    szcmd u1 S>ZALLOC buf .szcmd !
    si ?DUP IF 
              /STARTUPINFO ALLOCATE THROW DUP buf .si !
              /STARTUPINFO CMOVE
            ELSE
                buf .si 0!
            THEN
    LOCAL
    htok buf .htok !
    0 0 1 0 CreateEventA buf .saevt !
    APP-Dir @ buf .sadir !
    APP-Flags @ buf .saflags !
    buf
;


: (SAAUWP) { si szcmd u1 htok timeout \ buf h -- ? }
    si szcmd u1 htok SAAUWPbuf TO buf
    buf SAAUWP START TO h
    30000 buf .saevt @ WaitForSingleObject DROP
    buf .saevt @ CloseHandle DROP
    timeout h WaitForSingleObject WAIT_TIMEOUT =
    h CLOSE-FILE DROP
    IF TRUE 0
    ELSE
        buf .sares @
        buf .saerr @ 
        buf .sacode @ TO ExitCodeProc 
    THEN
    buf SAAUWPfree
\    THROW
    DROP
;

: StartAppAsUserWithProfile ( si szcmd u1 htok -- ?)
    1000 (SAAUWP) ;

: StartAppAsUserWithProfileWait  ( si szcmd u1 htok -- ?)
    INFINITE (SAAUWP) ;
 
<EOF>
: test { \ htok -- }
\    .S
    0 S" e:\win\the bat!1\thebat.exe /NOLOGO" 
    0 TO htok
    AT htok 
    LOGON32_PROVIDER_DEFAULT 
    LOGON32_LOGON_INTERACTIVE 
    S" mycomputer" DROP
    S" COMPUTERNAME" ENV DROP
    S" Nicholas"  DROP
    LogonUserA ?ERR" LogonUser"
    htok
    StartAppAsUserWithProfile . CR
\    .S
    htok CloseHandle DROP
;
1 2 3 test
