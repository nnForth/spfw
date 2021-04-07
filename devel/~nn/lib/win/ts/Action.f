\ $Id: Action.f,v 1.3 2013/03/01 03:15:53 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 16:51


CLASS: Action <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_IAction {BAE54997-48B1-4cbe-9965-D6BE263EBEA4}
 Method: .get_Id 
\             /* [retval][out] */ BSTR *pId) = 0;
 Method: .put_Id 
\             /* [in] */ BSTR Id) = 0;
 Method: .get_Type 
\             /* [retval][out] */ TASK_ACTION_TYPE *pType) = 0;
Interface;
    VM: IID_Interface IID_IAction ;
    VM: Release ;
;CLASS

CLASS: ExecAction <SUPER Action
IID_IAction Interface: IID_IExecAction {4c3d624d-fd6b-49a3-b9b7-09cb3cd3f047}
 Method: .get_Path 
\             /* [retval][out] */ BSTR *pPath) = 0;
 Method: .put_Path 
\             /* [in] */ BSTR path) = 0;
 Method: .get_Arguments 
\             /* [retval][out] */ BSTR *pArgument) = 0;
 Method: .put_Arguments 
\             /* [in] */ BSTR argument) = 0;
 Method: .get_WorkingDirectory 
\             /* [retval][out] */ BSTR *pWorkingDirectory) = 0;
 Method: .put_WorkingDirectory 
\             /* [in] */ BSTR workingDirectory) = 0;
Interface;
    VM: IID_Interface IID_IExecAction ;
    M: SetPath ['] .put_Path SetString ;
    M: SetArgs ['] .put_Arguments SetString ;
    M: SetWorkDir ['] .put_WorkingDirectory SetString ;
;CLASS

CLASS: ActionCollection <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_IActionCollection {02820E19-7B98-4ed2-B2E8-FDCCCEFF619B}
 Method: .get_Count 
\             /* [retval][out] */ long *pCount) = 0;
 Method: .get_Item 
\             /* [in] */ long index,
\             /* [retval][out] */ IAction **ppAction) = 0;
 Method: .get__NewEnum 
\             /* [retval][out] */ IUnknown **ppEnum) = 0;
 Method: .get_XmlText 
\             /* [retval][out] */ BSTR *pText) = 0;
 Method: .put_XmlText 
\             /* [in] */ BSTR text) = 0;
 Method: .Create 
\             /* [in] */ TASK_ACTION_TYPE type,
\             /* [retval][out] */ IAction **ppAction) = 0;
 Method: .Remove 
\             /* [in] */ VARIANT index) = 0;
 Method: .Clear \ void) = 0;
 Method: .get_Context 
\             /* [retval][out] */ BSTR *pContext) = 0;
 Method: .put_Context 
\             /* [in] */ BSTR context) = 0;
Interface;
    VM: IID_Interface IID_IActionCollection ;

    M: CreateExecAction 0 ExecAction ['] .Create GetParObject  ;
    VM: Release ;
;CLASS
