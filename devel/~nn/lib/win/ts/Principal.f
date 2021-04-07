\ $Id: Principal.f,v 1.1 2013/02/22 11:35:49 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 20:56


CLASS: Principal <SUPER CTaskSchedulerInit 

IID_IDispatch Interface: IID_IPrincipal {D98D51E5-C9B4-496a-A9C1-18980261CF0F}
 Method: .get_Id 
\             /* [retval][out] */ BSTR *pId) = 0;
 Method: .put_Id 
\             /* [in] */ BSTR Id) = 0;
 Method: .get_DisplayName 
\             /* [retval][out] */ BSTR *pName) = 0;
 Method: .put_DisplayName 
\             /* [in] */ BSTR name) = 0;
 Method: .get_UserId 
\             /* [retval][out] */ BSTR *pUser) = 0;
 Method: .put_UserId 
\             /* [in] */ BSTR user) = 0;
 Method: .get_LogonType 
\             /* [retval][out] */ TASK_LOGON_TYPE *pLogon) = 0;
 Method: .put_LogonType 
\             /* [in] */ TASK_LOGON_TYPE logon) = 0;
 Method: .get_GroupId 
\             /* [retval][out] */ BSTR *pGroup) = 0;
 Method: .put_GroupId 
\             /* [in] */ BSTR group) = 0;
 Method: .get_RunLevel 
\             /* [retval][out] */ TASK_RUNLEVEL_TYPE *pRunLevel) = 0;
 Method: .put_RunLevel 
\             /* [in] */ TASK_RUNLEVEL_TYPE runLevel) = 0;
Interface;
    VM: IID_Interface IID_IPrincipal ;
;CLASS
