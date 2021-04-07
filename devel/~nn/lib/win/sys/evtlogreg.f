\ $Id: evtlogreg.f,v 1.1 2013/02/26 19:06:59 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-26 20:23

\ registering own evt log

REQUIRE REG-DWORD ~nn/lib/win/registry.f

WINAPI: RegisterEventSourceW advapi32.dll 
WINAPI: DeregisterEventSource advapi32.dll

WINAPI: ReportEventW advapi32.dll

\ BOOL ReportEvent( _In_  HANDLE hEventLog, _In_  WORD wType, _In_  WORD wCategory, _In_  DWORD dwEventID,
\  _In_  PSID lpUserSid,  _In_  WORD wNumStrings,  _In_  DWORD dwDataSize,  _In_  LPCTSTR *lpStrings,
\  _In_  LPVOID lpRawData);

: REGISTER-EVTLOG { a-dll u-dll a-log u-log \ a-key u-key h -- ior }
    a-log u-log F" HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Eventlog\{s}" 
    TO u-key TO a-key
    a-key u-key F" {s}\CategoryMessageFile"  a-dll u-dll REG-EXPAND-SZ
    a-key u-key F" {s}\EventMessageFile"     a-dll u-dll REG-EXPAND-SZ
    a-key u-key F" {s}\ParameterMessageFile" a-dll u-dll REG-EXPAND-SZ
    a-key u-key F" {s}\CategoryCount"                  3 REG-DWORD
    a-key u-key F" {s}\TypesSupported"       
        EVENTLOG_ERROR_TYPE EVENTLOG_INFORMATION_TYPE OR EVENTLOG_WARNING_TYPE OR
                                                         REG-DWORD

    a-log u-log S>ZTEMP 0 RegisterEventSourceW DUP ERR ?DUP IF NIP EXIT THEN TO h
    0 0 0 0 0 1 1 0 h ReportEventW ERR
    h DeregisterEventSource DROP
;

: EVTLOG-EVENT { type cat event_id a-log u-log \ h -- }
    a-log u-log S>ZTEMP 0 RegisterEventSourceW DUP ERR ?DUP IF NIP EXIT THEN TO h
    0 0 0 0 0 event_id cat type h ReportEventW ERR
    h DeregisterEventSource DROP
;

\ EOF
: test
    S" C:\Windows\Microsoft.NET\Framework\v2.0.50727\EventLogMessages.dll" 
    S" nnSoft-nnCron" REGISTER-EVTLOG . CR
;
: test2
    0 1 1 S" nnSoft-nnCron" EVTLOG-EVENT . CR
;
test2
