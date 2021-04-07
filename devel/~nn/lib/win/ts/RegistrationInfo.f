\ $Id: RegistrationInfo.f,v 1.4 2013/03/01 03:15:53 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 16:50

CLASS: RegistrationInfo <SUPER CTaskSchedulerInit 
IID_IDispatch Interface: IID_IRegistrationInfo {416D8B73-CB41-4ea1-805C-9BE9A5AC4A74}
\     IRegistrationInfo : public IDispatch
\     {
\     public:
    Method: .get_Description
\             /* [retval][out] */ BSTR *pDescription) = 0;
    Method: .put_Description         
\             /* [in] */ BSTR description) = 0;
    Method: .get_Author         
\             /* [retval][out] */ BSTR *pAuthor) = 0;
    Method: .put_Author         
\             /* [in] */ BSTR author) = 0;
    Method: .get_Version
\             /* [retval][out] */ BSTR *pVersion) = 0;
    Method: .put_Version
\             /* [in] */ BSTR version) = 0;
    Method: .get_Date         
\             /* [retval][out] */ BSTR *pDate) = 0;
    Method: .put_Date
\             /* [in] */ BSTR date) = 0;
    Method: .get_Documentation
\             /* [retval][out] */ BSTR *pDocumentation) = 0;
    Method: .put_Documentation
\             /* [in] */ BSTR documentation) = 0;
    Method: .get_XmlText
\             /* [retval][out] */ BSTR *pText) = 0;
    Method: .put_XmlText
\             /* [in] */ BSTR text) = 0;
    Method: .get_URI
\             /* [retval][out] */ BSTR *pUri) = 0;
    Method: .put_URI
\             /* [in] */ BSTR uri) = 0;
    Method: .get_SecurityDescriptor
\             /* [retval][out] */ VARIANT *pSddl) = 0;
    Method: .put_SecurityDescriptor
\             /* [in] */ VARIANT sddl) = 0;
    Method: .get_Source
\             /* [retval][out] */ BSTR *pSource) = 0;
    Method: .put_Source
\             /* [in] */ BSTR source) = 0;
Interface;
    VM: IID_Interface IID_IRegistrationInfo ;

    M: GetDescription ['] .get_Description GetString ; 
    M: SetDescription ['] .put_Description SetString ;

    M: GetAuthor ['] .get_Author GetString ;
    M: SetAuthor ['] .put_Author SetString ;

    M: SetDate ['] .put_Date SetString ;
    M: GetDate ['] .get_Date GetString ;
    VM: Release ;
;CLASS
