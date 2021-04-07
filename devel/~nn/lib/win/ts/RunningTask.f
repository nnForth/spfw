\ $Id: RunningTask.f,v 1.2 2013/02/22 15:30:48 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 16:11


CLASS: RunningTaskCollection <SUPER CTaskSchedulerInit 
    CONSTR: init init ;
    DESTR: free free ;

IID_IDispatch Interface: IID_IRunningTaskCollection {6a67614b-6828-4fec-aa54-6d52e8f1f2db}
\     IRunningTaskCollection : public IDispatch
\     {
\     public:
 Method: .get_Count 
\             /* [retval][out] */ __RPC__out LONG *pCount) = 0;
 Method: .get_Item 
\             /* [in] */ VARIANT index,
\             /* [retval][out] */ __RPC__deref_out_opt IRunningTask **ppRunningTask) = 0;
\         
 Method: .get__NewEnum 
\             /* [retval][out] */ __RPC__deref_out_opt IUnknown **ppEnum) = 0;
\         
\     };
Interface;
    VM: IID_Interface IID_IRunningTaskCollection ;
    M: Count ( -- n) 0 SP@ comObj @ .get_Count err! ;
;CLASS

CLASS: RunningTask <SUPER CTaskSchedulerInit 
    CONSTR: init init ;
    DESTR: free free ;

IID_IDispatch Interface: IID_IRunningTask {653758fb-7b9a-4f1e-a471-beeb8e9b834e}
\     IRunningTask : public IDispatch
\     {
\     public:
 Method: .get_Name 
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pName) = 0;
\         
 Method: .get_InstanceGuid 
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pGuid) = 0;
\         
 Method: .get_Path 
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pPath) = 0;
\         
 Method: .get_State 
\             /* [retval][out] */ __RPC__out TASK_STATE *pState) = 0;
\         
 Method: .get_CurrentAction 
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pName) = 0;
\         
 Method: .Stop
    \ void) = 0;
\         
 Method: .Refresh 
    \ void) = 0;
\         
 Method: .get_EnginePID 
\             /* [retval][out] */ __RPC__out DWORD *pPID) = 0;
\         
\     };
Interface;
    VM: IID_Interface IID_IRunningTask ;
;CLASS

RunningTaskCollection REOPEN
    M: GetItem ( n -- RunningTask/0)
        >R 0 SP@ R> _int >variant comObj @ .get_Item err!
        DUP IF RunningTask NEW THEN
    ;
;CLASS
