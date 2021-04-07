\ $Id: Trigger.f,v 1.4 2013/03/29 15:43:17 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 16:49

CLASS: RepetitionPattern <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_IRepetitionPattern {7FB9ACF1-26BE-400e-85B5-294B9C75DFD6}
 Method: .get_Interval \            /* [retval][out] */ BSTR *pInterval) = 0;
 Method: .put_Interval \            /* [in] */ BSTR interval) = 0;
 Method: .get_Duration \            /* [retval][out] */ BSTR *pDuration) = 0;
 Method: .put_Duration \            /* [in] */ BSTR duration) = 0;
 Method: .get_StopAtDurationEnd \            /* [retval][out] */ VARIANT_BOOL *pStop) = 0;
 Method: .put_StopAtDurationEnd \            /* [in] */ VARIANT_BOOL stop) = 0;
Interface;
    VM: IID_Interface IID_IRepetitionPattern ;
    M: SetInterval ['] .put_Interval SetString ;
    M: SetDuration ['] .put_Duration SetString ;
    M: SetStopAtDurationEnd ['] .put_StopAtDurationEnd SetBoolValue ;
    VM: Release ;
;CLASS

CLASS: Trigger <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_ITrigger {09941815-ea89-4b5b-89e0-2a773801fac3}
 Method: .get_Type \             /* [retval][out] */ TASK_TRIGGER_TYPE2 *pType) = 0;
 Method: .get_Id \             /* [retval][out] */ BSTR *pId) = 0;
 Method: .put_Id \             /* [in] */ BSTR id) = 0;
 Method: .get_Repetition \             /* [retval][out] */ IRepetitionPattern **ppRepeat) = 0;
 Method: .put_Repetition \             /* [in] */ IRepetitionPattern *pRepeat) = 0;
 Method: .get_ExecutionTimeLimit \             /* [retval][out] */ BSTR *pTimeLimit) = 0;
 Method: .put_ExecutionTimeLimit \             /* [in] */ BSTR timelimit) = 0;
 Method: .get_StartBoundary \             /* [retval][out] */ BSTR *pStart) = 0;
 Method: .put_StartBoundary \             /* [in] */ BSTR start) = 0;
 Method: .get_EndBoundary \             /* [retval][out] */ BSTR *pEnd) = 0;
 Method: .put_EndBoundary \             /* [in] */ BSTR end) = 0;
 Method: .get_Enabled \             /* [retval][out] */ VARIANT_BOOL *pEnabled) = 0;
 Method: .put_Enabled \             /* [in] */ VARIANT_BOOL enabled) = 0;
Interface;
    VM: IID_Interface IID_ITrigger ;

    M: GetType ['] .get_Type GetValue ;
    M: GetId ['] .get_Id GetString ;
    M: SetId ['] .put_Id SetString ;
    M: SetStartBoundary ['] .put_StartBoundary SetString ;
    M: SetRepetition ['] .put_Repetition SetObject ;
    M: GetRepetition RepetitionPattern ['] .get_Repetition GetObject ;
    M: SetExecTimeLimit ['] .put_ExecutionTimeLimit SetString ;
    M: SetEndBoundary ['] .put_EndBoundary SetString ;
    M: SetEnabled ['] .put_Enabled SetBoolValue ;
    VM: Release ;
;CLASS

CLASS: TaskNamedValuePair <SUPER CTaskSchedulerInit
IID_IDispatch Interface: IID_ITaskNamedValuePair {39038068-2B46-4afd-8662-7BB6F868D221}
 Method: .get_Name  \             /* [retval][out] */ BSTR *pName) = 0;
 Method: .put_Name  \             /* [in] */ BSTR name) = 0;
 Method: .get_Value \             /* [retval][out] */ BSTR *pValue) = 0;
 Method: .put_Value \             /* [in] */ BSTR value) = 0;
Interface;
    VM: IID_Interface IID_ITaskNamedValuePair ;
    M: GetName ['] .get_Name GetString ;
    M: GetValue ['] .get_Value GetString ;
    M: SetValue ['] .put_Value SetString ;
    M: SetName ['] .put_Name SetString ;
;CLASS

CLASS: TaskNamedValueCollection <SUPER CTaskSchedulerInit
IID_IDispatch Interface: IID_ITaskNamedValueCollection {B4EF826B-63C3-46e4-A504-EF69E4F7EA4D}
 Method: .get_Count \           /* [retval][out] */ long *pCount) = 0;
 Method: .get_Item \            /* [in] */ LONG index,
\                               /* [retval][out] */ ITaskNamedValuePair **ppPair) = 0;
 Method: .get__NewEnum \        /* [retval][out] */ IUnknown **ppEnum) = 0;
 Method: .Create \              /* [in] */ BSTR name,
\                               /* [in] */ BSTR value,
\                               /* [retval][out] */ ITaskNamedValuePair **ppPair) = 0;
 Method: .Remove \              /* [in] */ LONG index) = 0;
 Method: .Clear \ void ) = 0;
Interface;
    VM: IID_Interface IID_ITaskNamedValueCollection ;
    M: Count ['] .get_Count GetValue ;
    M: GetItem TaskNamedValuePair ['] .get_Item GetParObject ;
    M: Create ( a u a u -- TaskNamedValuePair/0)
        S>ZALLOC DUP >R >bstr >R
        S>ZALLOC R> OVER >R >R >bstr >R
        0 SP@ R> R> comObj @ .Create err!
        R> FREEMEM
        R> FREEMEM
        DUP IF TaskNamedValuePair NEW THEN
    ;
;CLASS

CLASS: EventTrigger <SUPER Trigger
IID_ITrigger Interface: IID_IEventTrigger {d45b0167-9653-4eef-b94f-0732ca7af251}
 Method: .get_Subscription \             /* [retval][out] */ BSTR *pQuery) = 0;
 Method: .put_Subscription \             /* [in] */ BSTR query) = 0;
 Method: .get_Delay \                    /* [retval][out] */ BSTR *pDelay) = 0;
 Method: .put_Delay \                    /* [in] */ BSTR delay) = 0;
 Method: .get_ValueQueries \             /* [retval][out] */ ITaskNamedValueCollection **ppNamedXPaths) = 0;
 Method: .put_ValueQueries \             /* [in] */ ITaskNamedValueCollection *pNamedXPaths) = 0;
Interface;
VM: IID_Interface  IID_IEventTrigger ;
    M: SetSubscription ['] .put_Subscription SetString ;
    M: SetDelay ['] .put_Delay SetString ;
    M: GetValueQueries TaskNamedValueCollection ['] .get_ValueQueries GetObject ;
    M: SetValueQueries ['] .put_ValueQueries SetObject ;
;CLASS


CLASS: TimeTrigger <SUPER Trigger
IID_ITrigger Interface: IID_ITimeTrigger {b45747e0-eba7-4276-9f29-85c5bb300006}
 Method: .get_RandomDelay \             /* [retval][out] */ BSTR *pRandomDelay) = 0;
 Method: .put_RandomDelay \             /* [in] */ BSTR randomDelay) = 0;
Interface;
VM: IID_Interface  IID_ITimeTrigger ;
;CLASS


CLASS: DailyTrigger <SUPER Trigger
IID_ITrigger Interface: IID_IDailyTrigger {126c5cd8-b288-41d5-8dbf-e491446adc5c}
 Method: .get_DaysInterval \             /* [retval][out] */ short *pDays) = 0;
 Method: .put_DaysInterval \             /* [in] */ short days) = 0;
 Method: .get_RandomDelay \              /* [retval][out] */ BSTR *pRandomDelay) = 0;
 Method: .put_RandomDelay \              /* [in] */ BSTR randomDelay) = 0;
Interface;
VM: IID_Interface  IID_IDailyTrigger ;
;CLASS

CLASS: IdleTrigger <SUPER Trigger
IID_ITrigger Interface: IID_IIdleTrigger {d537d2b0-9fb3-4d34-9739-1ff5ce7b1ef3}
Interface;
VM: IID_Interface  IID_IIdleTrigger ;
;CLASS

CLASS: TriggerCollection <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_ITriggerCollection {85df5081-1b24-4f32-878a-d9d14df4cb77}
 Method: .get_Count \               /* [retval][out] */ long *pCount) = 0;
 Method: .get_Item \                /* [in] */ long index,
\                                   /* [retval][out] */ ITrigger **ppTrigger) = 0;
 Method: .get__NewEnum \            /* [retval][out] */ IUnknown **ppEnum) = 0;
 Method: .Create \                  /* [in] */ TASK_TRIGGER_TYPE2 type,
\                                   /* [retval][out] */ ITrigger **ppTrigger) = 0;
 Method: .Remove \                  /* [in] */ VARIANT index) = 0;
 Method: .Clear \ void) = 0;
Interface;
    VM: IID_Interface IID_ITriggerCollection ;

{{ TASK-ENUMS
    M: Create ( t -- Trigger/0 )
        >R 0 SP@ R@ comObj @ .Create err!
        DUP 
        IF 
           R@ 
           CASE
                TASK_TRIGGER_EVENT                  OF EventTrigger ENDOF
                TASK_TRIGGER_TIME                   OF TimeTrigger ENDOF
                TASK_TRIGGER_DAILY                  OF DailyTrigger ENDOF
\                 TASK_TRIGGER_WEEKLY                 OF TriggerWeekly ENDOF
\                 TASK_TRIGGER_MONTHLY                OF TriggerMonthly ENDOF
\                 TASK_TRIGGER_MONTHLYDOW             OF TriggerMonthlyDow ENDOF
\                 TASK_TRIGGER_IDLE                   OF TriggerIdle ENDOF
\                 TASK_TRIGGER_REGISTRATION           OF TriggerRegistration ENDOF
\                 TASK_TRIGGER_BOOT                   OF TriggerBoot ENDOF
\                 TASK_TRIGGER_LOGON                  OF TriggerLogon ENDOF
\                 TASK_TRIGGER_SESSION_STATE_CHANGE   OF TriggerSessionState ENDOF
           ENDCASE
           NEW
        THEN
        RDROP
        ;
    M: CreateTimeTrigger TASK_TRIGGER_TIME Create ;
    M: CreateEventTrigger TASK_TRIGGER_EVENT Create ;
    M: CreateDailyTrigger TASK_TRIGGER_DAILY Create ;

}}
    M: Count ( -- n) 0 SP@ comObj @ .get_Count [err!] ; 
    M: Remove ( i -- ) _int >variant comObj @ .Remove [err!] ;
    M: Clear comObj @ .Clear [err!] ;
    M: GetItem ( n -- Trigger/0 ) Trigger ['] .get_Item GetCollectionItemNoVariant ;
;CLASS


