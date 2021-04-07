\ $Id: TaskSettings.f,v 1.2 2013/03/01 03:15:53 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 16:50

CLASS: TaskSettings <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_ITaskSettings {8FD4711D-2D02-4c8c-87E3-EFF699DE127E}
 Method: .get_AllowDemandStart 
\             /* [retval][out] */ VARIANT_BOOL *pAllowDemandStart) = 0;
 Method: .put_AllowDemandStart 
\             /* [in] */ VARIANT_BOOL allowDemandStart) = 0;
 Method: .get_RestartInterval 
\             /* [retval][out] */ BSTR *pRestartInterval) = 0;
 Method: .put_RestartInterval 
\             /* [in] */ BSTR restartInterval) = 0;
 Method: .get_RestartCount 
\             /* [retval][out] */ int *pRestartCount) = 0;
 Method: .put_RestartCount 
\             /* [in] */ int restartCount) = 0;
 Method: .get_MultipleInstances 
\             /* [retval][out] */ TASK_INSTANCES_POLICY *pPolicy) = 0;
 Method: .put_MultipleInstances 
\             /* [in] */ TASK_INSTANCES_POLICY policy) = 0;
 Method: .get_StopIfGoingOnBatteries 
\             /* [retval][out] */ VARIANT_BOOL *pStopIfOnBatteries) = 0;
 Method: .put_StopIfGoingOnBatteries 
\             /* [in] */ VARIANT_BOOL stopIfOnBatteries) = 0;
 Method: .get_DisallowStartIfOnBatteries 
\             /* [retval][out] */ VARIANT_BOOL *pDisallowStart) = 0;
 Method: .put_DisallowStartIfOnBatteries 
\             /* [in] */ VARIANT_BOOL disallowStart) = 0;
 Method: .get_AllowHardTerminate 
\             /* [retval][out] */ VARIANT_BOOL *pAllowHardTerminate) = 0;
 Method: .put_AllowHardTerminate 
\             /* [in] */ VARIANT_BOOL allowHardTerminate) = 0;
 Method: .get_StartWhenAvailable 
\             /* [retval][out] */ VARIANT_BOOL *pStartWhenAvailable) = 0;
 Method: .put_StartWhenAvailable 
\             /* [in] */ VARIANT_BOOL startWhenAvailable) = 0;
 Method: .get_XmlText 
\             /* [retval][out] */ BSTR *pText) = 0;
 Method: .put_XmlText 
\             /* [in] */ BSTR text) = 0;
 Method: .get_RunOnlyIfNetworkAvailable 
\             /* [retval][out] */ VARIANT_BOOL *pRunOnlyIfNetworkAvailable) = 0;
 Method: .put_RunOnlyIfNetworkAvailable 
\             /* [in] */ VARIANT_BOOL runOnlyIfNetworkAvailable) = 0;
 Method: .get_ExecutionTimeLimit 
\             /* [retval][out] */ BSTR *pExecutionTimeLimit) = 0;
 Method: .put_ExecutionTimeLimit 
\             /* [in] */ BSTR executionTimeLimit) = 0;
 Method: .get_Enabled 
\             /* [retval][out] */ VARIANT_BOOL *pEnabled) = 0;
 Method: .put_Enabled 
\             /* [in] */ VARIANT_BOOL enabled) = 0;
 Method: .get_DeleteExpiredTaskAfter 
\             /* [retval][out] */ BSTR *pExpirationDelay) = 0;
 Method: .put_DeleteExpiredTaskAfter 
\             /* [in] */ BSTR expirationDelay) = 0;
 Method: .get_Priority 
\             /* [retval][out] */ int *pPriority) = 0;
 Method: .put_Priority 
\             /* [in] */ int priority) = 0;
 Method: .get_Compatibility 
\             /* [retval][out] */ TASK_COMPATIBILITY *pCompatLevel) = 0;
 Method: .put_Compatibility 
\             /* [in] */ TASK_COMPATIBILITY compatLevel) = 0;
 Method: .get_Hidden 
\             /* [retval][out] */ VARIANT_BOOL *pHidden) = 0;
 Method: .put_Hidden 
\             /* [in] */ VARIANT_BOOL hidden) = 0;
 Method: .get_IdleSettings 
\             /* [retval][out] */ IIdleSettings **ppIdleSettings) = 0;
 Method: .put_IdleSettings 
\             /* [in] */ IIdleSettings *pIdleSettings) = 0;
 Method: .get_RunOnlyIfIdle 
\             /* [retval][out] */ VARIANT_BOOL *pRunOnlyIfIdle) = 0;
 Method: .put_RunOnlyIfIdle 
\             /* [in] */ VARIANT_BOOL runOnlyIfIdle) = 0;
 Method: .get_WakeToRun 
\             /* [retval][out] */ VARIANT_BOOL *pWake) = 0;
 Method: .put_WakeToRun 
\             /* [in] */ VARIANT_BOOL wake) = 0;
 Method: .get_NetworkSettings 
\             /* [retval][out] */ INetworkSettings **ppNetworkSettings) = 0;
 Method: .put_NetworkSettings 
\             /* [in] */ INetworkSettings *pNetworkSettings) = 0;
Interface;
    VM: IID_Interface IID_ITaskSettings ;

    M: SetAllowDemandStart ( ? -- ) ['] .put_AllowDemandStart SetBoolValue ;
    M: SetStopIfGoingOnBatteries ['] .put_StopIfGoingOnBatteries SetBoolValue ;
    M: SetDisallowStartIfOnBatteries ['] .put_DisallowStartIfOnBatteries SetBoolValue ;
    M: SetAllowHardTerminate ['] .put_AllowHardTerminate SetBoolValue ;
    M: SetHidden ['] .put_Hidden SetBoolValue ;
    M: SetWakeToRun ['] .put_WakeToRun SetBoolValue ;
    VM: Release ;

;CLASS
