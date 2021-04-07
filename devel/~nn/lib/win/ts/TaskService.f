\ $Id: TaskService.f,v 1.5 2013/03/29 15:43:16 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 09:48

CLASS: TaskService <SUPER CTaskScheduler

    var serverName
    var user
    var domain
    var password

    : ?var! ( a u var -- ) 
        >R 
        ?DUP IF S>ZALLOC _str make-variant DUP R> ! variant! 
        ELSE DROP make-variant R> ! THEN ;
    
    CONSTR: init ( server u user u domain u password u -- )
        password ?var!
        domain ?var!
        user ?var!
        serverName ?var!
        init
    ;

IID_IDispatch Interface: IID_ITaskService {2faba4c7-4da9-4013-9697-20cc3fd40f85}
    Method: .GetFolder
\             /* [in] */ __RPC__in BSTR path,
\             /* [retval][out] */ __RPC__deref_out_opt ITaskFolder **ppFolder) = 0;
    Method: .GetRunningTasks        
\             /* [in] */ LONG flags,
\             /* [retval][out] */ __RPC__deref_out_opt IRunningTaskCollection **ppRunningTasks) = 0;
    Method: .NewTask         
\             /* [in] */ DWORD flags,
\             /* [retval][out] */ __RPC__deref_out_opt ITaskDefinition **ppDefinition) = 0;
    Method: .Connect         
\             /* [optional][in] */ VARIANT serverName,
\             /* [optional][in] */ VARIANT user,
\             /* [optional][in] */ VARIANT domain,
\             /* [optional][in] */ VARIANT password) = 0;
    Method: .get_Connected         
\             /* [retval][out] */ __RPC__out VARIANT_BOOL *pConnected) = 0;
    Method: .get_TargetServer         
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pServer) = 0;
    Method: .get_ConnectedUser         
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pUser) = 0;
    Method: .get_ConnectedDomain         
\             /* [retval][out] */ __RPC__deref_out_opt BSTR *pDomain) = 0;
    Method: .get_HighestVersion         
\             /* [retval][out] */ __RPC__out DWORD *pVersion) = 0;
Interface;

    VM: IID_Interface IID_ITaskService ;
    
    M: GetFolder ( a u -- TaskFolder/0) 
        TaskFolder ['] .GetFolder GetParSObject 
    ;
    
    M: NewTask ( flags -- TaskDefinition/0) TaskDefinition ['] .NewTask GetParObject ;

    M: Connect 
        ?Create
        password @ variant>SP domain @     variant>SP 
        user @     variant>SP serverName @ variant>SP 
        comObj @ .Connect 
        [err!]
    ;
    
    M: Connected?
        0 SP@ comObj @ .get_Connected err!
        0<>
    ;
;CLASS

