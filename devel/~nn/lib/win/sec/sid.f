REQUIRE S>SZ ~nn/lib/string.f
REQUIRE ?FREE ~nn/lib/tools.f

WINAPI: LookupAccountSidW ADVAPI32.DLL
WINAPI: ConvertSidToStringSidW ADVAPI32.DLL
WINAPI: LocalFree KERNEL32.DLL
WINAPI: GetTokenInformation ADVAPI32.DLL
WINAPI: AllocateAndInitializeSid ADVAPI32.DLL
WINAPI: LookupAccountNameW ADVAPI32.DLL
WINAPI: FreeSid ADVAPI32.DLL

CREATE SECURITY_NULL_SID_AUTHORITY         0 C, 0 C, 0 C, 0 C, 0 C, 0 C,
CREATE SECURITY_WORLD_SID_AUTHORITY        0 C, 0 C, 0 C, 0 C, 0 C, 1 C,
CREATE SECURITY_LOCAL_SID_AUTHORITY        0 C, 0 C, 0 C, 0 C, 0 C, 2 C,
CREATE SECURITY_CREATOR_SID_AUTHORITY      0 C, 0 C, 0 C, 0 C, 0 C, 3 C,
CREATE SECURITY_NON_UNIQUE_AUTHORITY       0 C, 0 C, 0 C, 0 C, 0 C, 4 C,
CREATE SECURITY_RESOURCE_MANAGER_AUTHORITY 0 C, 0 C, 0 C, 0 C, 0 C, 9 C,
CREATE SECURITY_NT_AUTHORITY               0 C, 0 C, 0 C, 0 C, 0 C, 5 C,

: NAME2SID { a-user u-user \ az cbSid cbDomain sid dom -- sid ior }
    0 TO cbSid 
    0 TO cbDomain
    0 TO dom 
    0 TO az
    0 TO sid
    [NONAME
        a-user u-user S>ZALLOC TO az
        0 SP@ AT cbDomain 0 AT cbSid 0 az 0 LookupAccountNameW ERR 
        DUP ERROR_INSUFFICIENT_BUFFER <> 
            IF THROW  ELSE DROP THEN
        DROP
        cbSid CHARS ALLOCATE THROW TO sid
        cbDomain CHARS ALLOCATE THROW TO dom
        0 SP@ AT cbDomain dom AT cbSid sid az 0 LookupAccountNameW ERR THROW
        DROP
    NONAME] CATCH 
    dom ?FREE 
    az ?FREE
    sid SWAP
;

: NAME2SIDS ( a-user u-user -- a u ior )
    { \ az sid pSid  -- a u ior }
    NAME2SID ?DUP IF S" " ROT EXIT THEN
    TO sid  0 TO pSid
    AT pSid sid ConvertSidToStringSidW ERR ?DUP IF S" " ROT EXIT THEN 
    pSid ASCIIZ> S>SZ
    pSid LocalFree DROP
    0
;

: SID2NAME { psid \ ulen dlen uname dname sidt -- a u ior }
    psid 0= IF S" " 0 EXIT THEN
    128 CHARS TO ulen
    128 CHARS TO dlen
    ulen ALLOCATE THROW TO uname
    dlen ALLOCATE THROW TO dname
    AT sidt AT dlen dname AT ulen uname psid 0
    LookupAccountSidW dname FREE DROP ERR 
    uname ulen S>TEMP ROT
    uname FREE DROP
;

: TOKEN2SID { ptok \ len need buf -- sid ior }
    AT need 0 0 1 ptok GetTokenInformation ERR DUP 122 =
    IF
        DROP
        need ALLOCATE THROW TO buf
        AT need need buf 1 ptok GetTokenInformation ERR 
        buf @ SWAP
        buf FREE DROP
    ELSE
       0 SWAP
    THEN
;

: ALLOC-SID { auth sub1 sub2 \ sid -- sid ior }
    AT sid 0 0 0 0 0 0 sub2 sub1 
        sub2 IF 2 ELSE 1 THEN 
    auth AllocateAndInitializeSid ERR 
    sid SWAP ;
: FREE-SID ( sid -- ) FreeSid DROP ;
: GetLocalSystemSID 
 	SECURITY_NT_AUTHORITY SECURITY_LOCAL_SYSTEM_RID 0 ALLOC-SID ;
: GetAliasAdministratorsSID
    SECURITY_NT_AUTHORITY SECURITY_BUILTIN_DOMAIN_RID
    DOMAIN_ALIAS_RID_ADMINS ALLOC-SID ;
: GetEveryoneSID  SECURITY_WORLD_SID_AUTHORITY 0 0 ALLOC-SID ;
: GetAuthenticatedUsersSID
    SECURITY_NT_AUTHORITY SECURITY_AUTHENTICATED_USER_RID 0 ALLOC-SID ;
: GetInteractiveSID
    SECURITY_NT_AUTHORITY SECURITY_INTERACTIVE_RID 0 ALLOC-SID ;
: GetLocalSID  SECURITY_LOCAL_SID_AUTHORITY 0 0 ALLOC-SID ;
: GetServiceSID  SECURITY_NT_AUTHORITY SECURITY_SERVICE_RID 0 ALLOC-SID ;
: GetBatchSID SECURITY_NT_AUTHORITY	SECURITY_BATCH_RID 0 ALLOC-SID ;

\ PSID* QueryLocalGroupSIDs(LPCTSTR pszUserName)
\ {
\ 	//Suppose Local Groups' Max Number 64
\ #define MAX_LOCAL_GROUP_NUMBER 64
\ 	LPVOID lpData = (LPVOID)LocalAlloc(LPTR, sizeof(PSID) * MAX_LOCAL_GROUP_NUMBER);
\ 	LPVOID lpData2 = NULL;
\ 
\     NET_API_STATUS netStatus;
\     LOCALGROUP_USERS_INFO_0* pinfoGroups = NULL;
\ 	ULONG  lTotal = 0;
\     ULONG  lReturned = 0;
\     ULONG  lIndex = 0;
\ 	DWORD  dwSID = 0; //total sid fetched
\ 	BOOL   bSuccess = FALSE;
\ 	__try
\ 	{
\ 		netStatus = NetUserGetLocalGroups(NULL, pszUserName,
\ 				0, LG_INCLUDE_INDIRECT, (PBYTE*)&pinfoGroups, 
\                 MAX_PREFERRED_LENGTH,&lReturned, &lTotal);
\         if(netStatus == NERR_Success)
\ 		{
\ 			for (lIndex = 0; lIndex < lReturned; lIndex++) 
\ 			{
\ 				//pinfoGroups[lIndex].lgrui0_name;
\ 				PSID lpsid = ::Name2SID(pinfoGroups[lIndex].lgrui0_name, NULL);
\ 				if(lpsid == NULL) continue;
\ 				PSID* pSIDArray = (PSID*)lpData;
\ 				pSIDArray[dwSID] = lpsid;
\ 				dwSID++;
\             }
\ 			NetApiBufferFree(pinfoGroups);
\ 			pinfoGroups = NULL;
\ 		}
\ 		else if(netStatus == ERROR_MORE_DATA)
\ 		{
\ 			NetApiBufferFree(pinfoGroups);
\ 			pinfoGroups = NULL;
\ 			err_handler(EvtLogName, _T("QueryLocalGroupSIDs NetUserGetLocalGroups ERROR_MORE_DATA"));
\ 			__leave;
\ 		}
\ 		else
\ 		{
\ 			err_handler(EvtLogName, _T("QueryLocalGroupSIDs NetUserGetLocalGroups Unknown Error"));
\ 			__leave;
\ 		}
\ 		if(dwSID == 0) __leave;
\ 		lpData2 = (LPVOID)LocalAlloc(LPTR, sizeof(PSID) * dwSID);
\ 		if(lpData2 == NULL) __leave;
\ 		ZeroMemory(lpData2, sizeof(PSID) * (dwSID + 1));
\ 		CopyMemory(lpData2, lpData, sizeof(PSID) * dwSID);
\ 		bSuccess = TRUE;
\ 	}
\ 	__finally
\ 	{
\ 		if(pinfoGroups) NetApiBufferFree(pinfoGroups);
\ 		if(lpData) LocalFree(lpData);
\ 		if(!bSuccess && lpData2) LocalFree(lpData2);
\         if(!bSuccess)
\ 		{
\ 			err_handler(EvtLogName, _T("QueryLocalGroupSIDs exception caught in __finally"));
\ 			return NULL;
\ 		}
\ 		else
\ 			return (PSID*)lpData2;
\ 	}
\ }
\ 

