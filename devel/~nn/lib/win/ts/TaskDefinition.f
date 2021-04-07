\ $Id: TaskDefinition.f,v 1.3 2013/03/29 15:43:16 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 16:33



CLASS: TaskDefinition <SUPER CTaskSchedulerInit 

IID_IDispatch Interface: IID_ITaskDefinition {f5bc8fc5-536d-4f77-b852-fbc1356fdeb6}
\     ITaskDefinition : public IDispatch
\     {
\     public:
    Method: .get_RegistrationInfo
\             /* [retval][out] */ IRegistrationInfo **ppRegistrationInfo) = 0;
    Method: .put_RegistrationInfo         
\             /* [in] */ IRegistrationInfo *pRegistrationInfo) = 0;
    Method: .get_Triggers         
\             /* [retval][out] */ ITriggerCollection **ppTriggers) = 0;
    Method: .put_Triggers         
\             /* [in] */ ITriggerCollection *pTriggers) = 0;
    Method: .get_Settings         
\             /* [retval][out] */ ITaskSettings **ppSettings) = 0;
    Method: .put_Settings         
\             /* [in] */ ITaskSettings *pSettings) = 0;
    Method: .get_Data         
\             /* [retval][out] */ BSTR *pData) = 0;
    Method: .put_Data         
\             /* [in] */ BSTR data) = 0;
    Method: .get_Principal         
\             /* [retval][out] */ IPrincipal **ppPrincipal) = 0;
    Method: .put_Principal         
\             /* [in] */ IPrincipal *pPrincipal) = 0;
    Method: .get_Actions
\             /* [retval][out] */ IActionCollection **ppActions) = 0;
    Method: .put_Actions         
\             /* [in] */ IActionCollection *pActions) = 0;
    Method: .get_XmlText
\             /* [retval][out] */ BSTR *pXml) = 0;
    Method: .put_XmlText
\             /* [in] */ BSTR xml) = 0;
Interface;
    VM: IID_Interface IID_ITaskDefinition ;


    M: GetXmlText ['] .get_XmlText GetString ;

    M: GetRegistrationInfo ( -- RegistrationInfo/0)
        RegistrationInfo ['] .get_RegistrationInfo GetObject
    ;

    M: SetRegistrationInfo ( RegistrationInfo -- )
        ['] .put_RegistrationInfo SetObject
    ;
    
    M: GetTriggers ( -- TriggerCollection/0)
        TriggerCollection ['] .get_Triggers GetObject
    ;

    M: SetTriggers ( TriggerCollection -- )
        ['] .put_Triggers SetObject
    ;
   
    M: GetSettings ( -- TaskSettings/0)
        TaskSettings ['] .get_Settings GetObject ;

    M: SetSettings ( TaskSettings -- )
        ['] .put_Settings SetObject ;

    M: GetPrincipal ( -- Principal/0)
        Principal ['] .get_Principal GetObject ;
    M: SetPrincipal ( Principal -- )
        ['] .put_Principal SetObject ;

    M: GetActions ( -- ActionCollection/0)
        ActionCollection ['] .get_Actions GetObject ;
    M: SetActions ( ActionCollection --)
        ['] .put_Actions SetObject ;

;CLASS

RegisteredTask REOPEN
    M: GetDefinition ( -- TaskDefinition/0 ) TaskDefinition ['] .get_Definition GetObject  ;
;CLASS
