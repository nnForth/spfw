\ $Id: RegisteredTask.f,v 1.3 2013/03/29 15:43:16 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 15:19

CLASS: RegisteredTaskCollection <SUPER CTaskSchedulerInit 
\     CONSTR: init init ;
\     DESTR: free free ;

IID_IDispatch Interface: IID_IRegisredTaskCollection {86627eb4-42a7-41e4-a4d9-ac33a72f2d52}
    Method: .get_Count
\             /* [retval][out] */ __RPC__out LONG *pCount) = 0;
    Method: .get_Item         
\             /* [in] */ VARIANT index,
\             /* [retval][out] */ __RPC__deref_out_opt IRegisteredTask **ppRegisteredTask) = 0;
    Method: .get__NewEnum         
\             /* [retval][out] */ __RPC__deref_out_opt IUnknown **ppEnum) = 0;
Interface;
    
    VM: IID_Interface IID_IRegisredTaskCollection ;

    M: Count ( -- n) 0 SP@ comObj @ .get_Count err! ;
    
;CLASS

CLASS: RegisteredTask <SUPER CTaskSchedulerInit 
\     CONSTR: init init ;
\     DESTR: free free ;

IID_IDispatch Interface: IID_IRegisredTask {9c86f320-dee3-4dd1-b972-a303f26b061e}
\     IRegisteredTask : public IDispatch
\     {
\     public:
    Method: .get_Name
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pName) = 0;
    Method: .get_Path         
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pPath) = 0;
    Method: .get_State         
\             /* [retval][out] */ __RPC__out TASK_STATE *pState) = 0;
    Method: .get_Enabled
\             /* [retval][out] */ __RPC__out VARIANT_BOOL *pEnabled) = 0;
    Method: .put_Enabled         
\             VARIANT_BOOL enabled) = 0;
    Method: .Run         
\             /* [in] */ VARIANT params,
\             /* [retval][out] */ __RPC__deref_out_opt IRunningTask **ppRunningTask) = 0;
    Method: .RunEx         
\             /* [in] */ VARIANT params,
\             /* [in] */ LONG flags,
\             /* [in] */ LONG sessionID,
\             /* [in] */ __RPC__in BSTR user,
\             /* [retval][out] */ __RPC__deref_out_opt IRunningTask **ppRunningTask) = 0;
    Method: .GetInstances         
\             /* [in] */ LONG flags,
\             /* [retval][out] */ __RPC__deref_out_opt IRunningTaskCollection **ppRunningTasks) = 0;
    Method: .get_LastRunTime         
\             /* [retval][out] */ __RPC__out DATE *pLastRunTime) = 0;
    Method: .get_LastTaskResult         
\             /* [retval][out] */ __RPC__out LONG *pLastTaskResult) = 0;
    Method: .get_NumberOfMissedRuns
\             /* [retval][out] */ __RPC__out LONG *pNumberOfMissedRuns) = 0;
    Method: .get_NextRunTime
\             /* [retval][out] */ __RPC__out DATE *pNextRunTime) = 0;
    Method: .get_Definition
\             /* [retval][out] */ __RPC__deref_out_opt ITaskDefinition **ppDefinition) = 0;
    Method: .get_Xml         
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pXml) = 0;
    Method: .GetSecurityDescriptor         
\             /* [in] */ LONG securityInformation,
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pSddl) = 0;
    Method: .SetSecurityDescriptor         
\             /* [in] */ __RPC__in BSTR sddl,
\             /* [in] */ LONG flags) = 0;
    Method: .Stop         
\             /* [in] */ LONG flags) = 0;
    Method: .GetRunTimes         
\             /* [in] */ __RPC__in const LPSYSTEMTIME pstStart,
\             /* [in] */ __RPC__in const LPSYSTEMTIME pstEnd,
\             /* [out][in] */ __RPC__inout DWORD *pCount,
\             /* [out] */ __RPC__deref_out_opt LPSYSTEMTIME *pRunTimes) = 0;
\         
\     };
Interface;

    VM: IID_Interface IID_IRegisredTask ;

    M: GetName ( -- a u)
        0 SP@ comObj @ .get_Name err!
        ASCIIZ>
    ;
    M: GetPath ( -- a u)
        0 SP@ comObj @ .get_Path err!
        ASCIIZ>
    ;
    M: GetState ( -- n)
        0 SP@ comObj @ .get_State err!
    ;

    M: Run ( -- RunningTask/0)
        0 SP@ 0 0 >variant comObj @ .Run err!
        DUP IF RunningTask NEW THEN
    ;
    M: GetXml ['] .get_Xml GetString  ;


;CLASS

RegisteredTaskCollection REOPEN
    M: GetItem ( n -- RegisteredTask/0)
        RegisteredTask ['] .get_Item GetCollectionItem
    ;
;CLASS
