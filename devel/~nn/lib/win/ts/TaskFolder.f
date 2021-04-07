\ $Id: TaskFolder.f,v 1.5 2013/03/01 03:15:53 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 12:41

CLASS: TaskFolderCollection <SUPER CTaskSchedulerInit

\     CONSTR: init init ;
\     DESTR: free free ;
    IID_IDispatch Interface: IID_ITaskFolderCollection {79184a66-8664-423f-97f1-637356a5d812}
        Method: .get_Count \  /* [retval][out] */ __RPC__out LONG *pCount) = 0;
        Method: .get_Item  \  /* [in] */ VARIANT index,
\                             /* [retval][out] */ __RPC__deref_out_opt ITaskFolder **ppFolder) = 0;
        Method: .get__NewEnum         
\             /* [retval][out] */ __RPC__deref_out_opt IUnknown **ppEnum) = 0;
\     };
    Interface;
    VM: IID_Interface IID_ITaskFolderCollection ;
    M: Count ( -- n) 0 SP@ comObj @ .get_Count [err!] ;
;CLASS

CLASS: TaskFolder <SUPER CTaskSchedulerInit
\     CONSTR: init init ;
\     DESTR: free free ;
    IID_IDispatch Interface: IID_ITaskFolder {8cfac062-a080-4c15-9a88-aa7c2af80dfc}
        Method: .get_Name   \    /* [retval][out] */ __RPC__deref_out_opt BSTR *pName) = 0;
        Method: .get_Path   \    /* [retval][out] */ __RPC__deref_out_opt BSTR *pPath) = 0;
        Method: .GetFolder  \       __RPC__in BSTR path,
\             /* [retval][out] */ __RPC__deref_out_opt ITaskFolder **ppFolder) = 0;
        Method: .GetFolders  \             /* [in] */ LONG flags,
\             /* [retval][out] */ __RPC__deref_out_opt ITaskFolderCollection **ppFolders) = 0;
        Method: .CreateFolder \             /* [in] */ __RPC__in BSTR subFolderName,
\             /* [optional][in] */ VARIANT sddl,
\             /* [retval][out] */ __RPC__deref_out_opt ITaskFolder **ppFolder) = 0;
        Method: .DeleteFolder \             __RPC__in BSTR subFolderName,
\             /* [in] */ LONG flags) = 0;
        Method: .GetTask \             /* [in] */ __RPC__in BSTR path,
\             /* [retval][out] */ __RPC__deref_out_opt IRegisteredTask **ppTask) = 0;
        Method: .GetTasks \             /* [in] */ LONG flags,
\             /* [retval][out] */ __RPC__deref_out_opt IRegisteredTaskCollection **ppTasks) = 0;
        Method: .DeleteTask \             /* [in] */ __RPC__in BSTR name,
\             /* [in] */ LONG flags) = 0;
        Method: .RegisterTask \             /* [in] */ __RPC__in BSTR path,
\             /* [in] */ __RPC__in BSTR xmlText,
\             /* [in] */ LONG flags,
\             /* [in] */ VARIANT userId,
\             /* [in] */ VARIANT password,
\             /* [in] */ TASK_LOGON_TYPE logonType,
\             /* [optional][in] */ VARIANT sddl,
\             /* [retval][out] */ __RPC__deref_out_opt IRegisteredTask **ppTask) = 0;
        Method: .RegisterTaskDefinition \             /* [in] */ __RPC__in BSTR path,
\             /* [in] */ __RPC__in_opt ITaskDefinition *pDefinition,
\             /* [in] */ LONG flags,
\             /* [in] */ VARIANT userId,
\             /* [in] */ VARIANT password,
\             /* [in] */ TASK_LOGON_TYPE logonType,
\             /* [optional][in] */ VARIANT sddl,
\             /* [retval][out] */ __RPC__deref_out_opt IRegisteredTask **ppTask) = 0;
        Method: .GetSecurityDescriptor \             LONG securityInformation,
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pSddl) = 0;
        Method: .SetSecurityDescriptor \             /* [in] */ __RPC__in BSTR sddl,
\             /* [in] */ LONG flags) = 0;
\         
\     };
    Interface;

    VM: IID_Interface IID_ITaskFolder ;

    M: DeleteTask ( a u -- )
        S>ZALLOC DUP >R >bstr DUP vBSTR ! >R    
        0 ( flags)
        R> comObj @ .DeleteTask [err!]
        R> FREEMEM
        vBSTR @ bstr-free
    ;
    M: RegisterTask ( a u TaskDef -- RegisteredTask/0 )
        { a u TaskDef \ astr bstr -- }
        a u S>ZALLOC DUP TO astr >bstr TO bstr 
        0 SP@
        0 0 >variant
        {{ TASK-ENUMS TASK_LOGON_INTERACTIVE_TOKEN }}
        0 0 >variant
        0 0 >variant
        0
        TaskDef -> comObj @
        bstr
        comObj @
        .RegisterTaskDefinition [err!]
        DUP IF RegisteredTask NEW THEN
        astr FREEMEM
        bstr bstr-free
    ;
    M: GetPath ( -- a u)
        0 SP@ comObj @ .get_Path [err!]
        ASCIIZ>
    ;
    M: CreateFolder ( a u -- TaskFolder/0 )
        S>ZALLOC DUP >R >bstr DUP vBSTR ! >R
        0 SP@ 0 0 0 0 R> comObj @ .CreateFolder [err!]
        DUP IF TaskFolder NEW THEN
        R> FREEMEM
        vBSTR @ bstr-free
    ;
    M: GetFolder ( a u -- TaskFolder/0)
        TaskFolder ['] .GetFolder GetParSObject
    ;
    M: GetFolders ( flags -- TaskFolderCollection/0)
        TaskFolderCollection ['] .GetFolders GetParObject
    ;

    M: DeleteFolder ( flags a u -- )
        S>ZALLOC DUP >R >bstr DUP vBSTR !
        comObj @ .DeleteFolder [err!]
        R> FREEMEM
        vBSTR @ bstr-free
    ;

    M: GetTask ( a u -- RegisteredTask/0)
        RegisteredTask ['] .GetTask GetParSObject
    ;
    M: GetTasks ( flags -- RegisteredTaskCollection/0)
        RegisteredTaskCollection ['] .GetTasks GetParObject 
    ;
;CLASS

TaskFolderCollection REOPEN
    M: GetItem ( i[1-based] -- TaskFolder/0)
        TaskFolder ['] .get_Item GetCollectionItem
    ;
;CLASS

