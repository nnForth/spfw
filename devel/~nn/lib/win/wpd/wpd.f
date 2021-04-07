\ $Id: wpd.f,v 1.7 2013/02/06 18:10:27 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-24 20:05

REQUIRE [[ ~yz/lib/automate.f
REQUIRE COMClass ~nn/lib/win/com.f
REQUIRE PROPKEYS ~nn/lib/win/wpd/PropertyKey.f

IID_IUnknown 
COMCLASS: PortableDeviceManager {0af10cec-2ecd-4b92-9581-34f6ae0637f3} {A1567595-4C2F-4574-A6FA-ECEF917B9A40}
 IM: GetDevices \             /* [unique][out][in] */ __RPC__deref_opt_inout_opt LPWSTR *pPnPDeviceIDs,
\             /* [out][in] */ __RPC__inout DWORD *pcPnPDeviceIDs) = 0;
 IM: RefreshDeviceList \ void) = 0;
 IM: GetDeviceFriendlyName \             /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\             /* [unique][out][in] */ __RPC__inout_opt WCHAR *pDeviceFriendlyName,
\             /* [out][in] */ __RPC__inout DWORD *pcchDeviceFriendlyName) = 0;
 IM: GetDeviceDescription \             /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\             /* [unique][out][in] */ __RPC__inout_opt WCHAR *pDeviceDescription,
\             /* [out][in] */ __RPC__inout DWORD *pcchDeviceDescription) = 0;
 IM: GetDeviceManufacturer \             /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\             /* [unique][out][in] */ __RPC__inout_opt WCHAR *pDeviceManufacturer,
\             /* [out][in] */ __RPC__inout DWORD *pcchDeviceManufacturer) = 0;
 IM: GetDeviceProperty \             /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\             /* [in] */ __RPC__in LPCWSTR pszDevicePropertyName,
\             /* [unique][out][in] */ __RPC__inout_opt BYTE *pData,
\             /* [unique][out][in] */ __RPC__inout_opt DWORD *pcbData,
\             /* [unique][out][in] */ __RPC__inout_opt DWORD *pdwType) = 0;
 IM: GetPrivateDevices \             /* [unique][out][in] */ __RPC__deref_opt_inout_opt LPWSTR *pPnPDeviceIDs,
\             /* [out][in] */ __RPC__inout DWORD *pcPnPDeviceIDs) = 0;
;COMCLASS

IID_IUnknown 
COMCLASS: PortableDeviceValues {0c15d503-d017-47ce-9016-7b3f978721cc} {6848f6f2-3155-4f86-b6f5-263eeeab3143}
 IM: GetCount \             /* [in] */ __RPC__in DWORD *pcelt) = 0;
 IM: GetAt \             /* [in] */ const DWORD index,
\             /* [unique][out][in] */ __RPC__inout_opt PROPERTYKEY *pKey,
\             /* [unique][out][in] */ __RPC__inout_opt PROPVARIANT *pValue) = 0;
 IM: SetValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in const PROPVARIANT *pValue) = 0;
 IM: GetValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out PROPVARIANT *pValue) = 0;
 IM: SetStringValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in LPCWSTR Value) = 0;
 IM: GetStringValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__deref_out_opt LPWSTR *pValue) = 0;
 IM: SetUnsignedIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const ULONG Value) = 0;
 IM: GetUnsignedIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out ULONG *pValue) = 0;
 IM: SetSignedIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const LONG Value) = 0;
 IM: GetSignedIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out LONG *pValue) = 0;
 IM: SetUnsignedLargeIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const ULONGLONG Value) = 0;
 IM: GetUnsignedLargeIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out ULONGLONG *pValue) = 0;
 IM: SetSignedLargeIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const LONGLONG Value) = 0;
 IM: GetSignedLargeIntegerValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out LONGLONG *pValue) = 0;
 IM: SetFloatValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const FLOAT Value) = 0;
 IM: GetFloatValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out FLOAT *pValue) = 0;
 IM: SetErrorValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const HRESULT Value) = 0;
 IM: GetErrorValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out HRESULT *pValue) = 0;
 IM: SetKeyValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in REFPROPERTYKEY Value) = 0;
 IM: GetKeyValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out PROPERTYKEY *pValue) = 0;
 IM: SetBoolValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ const BOOL Value) = 0;
 IM: GetBoolValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out BOOL *pValue) = 0;
 IM: SetIUnknownValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in_opt IUnknown *pValue) = 0;
 IM: GetIUnknownValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__deref_out_opt IUnknown **ppValue) = 0;
 IM: SetGuidValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in REFGUID Value) = 0;
 IM: GetGuidValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__out GUID *pValue) = 0;
 IM: SetBufferValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [size_is][in] */ __RPC__in_ecount_full(cbValue) BYTE *pValue,
\             /* [in] */ DWORD cbValue) = 0;
 IM: GetBufferValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [size_is][size_is][out] */ __RPC__deref_out_ecount_full_opt(*pcbValue) BYTE **ppValue,
\             /* [out] */ __RPC__out DWORD *pcbValue) = 0;
 IM: SetIPortableDeviceValuesValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in_opt IPortableDeviceValues *pValue) = 0;
 IM: GetIPortableDeviceValuesValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceValues **ppValue) = 0;
 IM: SetIPortableDevicePropVariantCollectionValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in_opt IPortableDevicePropVariantCollection *pValue) = 0;
 IM: GetIPortableDevicePropVariantCollectionValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__deref_out_opt IPortableDevicePropVariantCollection **ppValue) = 0;
 IM: SetIPortableDeviceKeyCollectionValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in_opt IPortableDeviceKeyCollection *pValue) = 0;
 IM: GetIPortableDeviceKeyCollectionValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceKeyCollection **ppValue) = 0;
 IM: SetIPortableDeviceValuesCollectionValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [in] */ __RPC__in_opt IPortableDeviceValuesCollection *pValue) = 0;
 IM: GetIPortableDeviceValuesCollectionValue \             /* [in] */ __RPC__in REFPROPERTYKEY key,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceValuesCollection **ppValue) = 0;
 IM: RemoveValue \             /* [in] */ __RPC__in REFPROPERTYKEY key) = 0;
 IM: CopyValuesFromPropertyStore \             /* [in] */ __RPC__in_opt IPropertyStore *pStore) = 0;
 IM: CopyValuesToPropertyStore \             /* [in] */ __RPC__in_opt IPropertyStore *pStore) = 0;
 IM: Clear \ void) = 0;
;COMCLASS


IID_IUnknown
COMCLASS: PortableDeviceProperties {} {7f6d695c-03df-4439-a809-59266beee3a6}
 IM: GetSupportedProperties \ 
\             /* [in] */ __RPC__in LPCWSTR pszObjectID,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceKeyCollection **ppKeys) = 0;
 IM: GetPropertyAttributes \ 
\             /* [in] */ __RPC__in LPCWSTR pszObjectID,
\             /* [in] */ __RPC__in REFPROPERTYKEY Key,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceValues **ppAttributes) = 0;
 IM: GetValues \ 
\             /* [in] */ __RPC__in LPCWSTR pszObjectID,
\             /* [unique][in] */ __RPC__in_opt IPortableDeviceKeyCollection *pKeys,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceValues **ppValues) = 0;
 IM: SetValues \ 
\             /* [in] */ __RPC__in LPCWSTR pszObjectID,
\             /* [in] */ __RPC__in_opt IPortableDeviceValues *pValues,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceValues **ppResults) = 0;
 IM: Delete \ 
\             /* [in] */ __RPC__in LPCWSTR pszObjectID,
\             /* [in] */ __RPC__in_opt IPortableDeviceKeyCollection *pKeys) = 0;
 IM: Cancel \ void) = 0;
;COMCLASS

IID_IUnknown
COMCLASS: PortableDeviceContent {} {6a96ed84-7c73-4480-9938-bf5af477d426}
 IM: EnumObjects \             /* [in] */ const DWORD dwFlags,
\             /* [in] */ __RPC__in LPCWSTR pszParentObjectID,
\             /* [unique][in] */ __RPC__in_opt IPortableDeviceValues *pFilter,
\             /* [out] */ __RPC__deref_out_opt IEnumPortableDeviceObjectIDs **ppEnum) = 0;
 IM: Properties \             /* [out] */ __RPC__deref_out_opt IPortableDeviceProperties **ppProperties) = 0;
 IM: Transfer \             /* [out] */ __RPC__deref_out_opt IPortableDeviceResources **ppResources) = 0;
 IM: CreateObjectWithPropertiesOnly \             /* [in] */ __RPC__in_opt IPortableDeviceValues *pValues,
\             /* [unique][out][in] */ __RPC__deref_opt_inout_opt LPWSTR *ppszObjectID) = 0;
 IM: CreateObjectWithPropertiesAndData \             /* [in] */ __RPC__in_opt IPortableDeviceValues *pValues,
\             /* [out] */ __RPC__deref_out_opt IStream **ppData,
\             /* [unique][out][in] */ __RPC__inout_opt DWORD *pdwOptimalWriteBufferSize,
\             /* [unique][out][in] */ __RPC__deref_opt_inout_opt LPWSTR *ppszCookie) = 0;
 IM: Delete \             /* [in] */ const DWORD dwOptions,
\             /* [in] */ __RPC__in_opt IPortableDevicePropVariantCollection *pObjectIDs,
\             /* [unique][out][in] */ __RPC__deref_opt_inout_opt IPortableDevicePropVariantCollection **ppResults) = 0;
 IM: GetObjectIDsFromPersistentUniqueIDs \             /* [in] */ __RPC__in_opt IPortableDevicePropVariantCollection *pPersistentUniqueIDs,
\             /* [out] */ __RPC__deref_out_opt IPortableDevicePropVariantCollection **ppObjectIDs) = 0;
 IM: Cancel \ void) = 0;
 IM: Move \             /* [in] */ __RPC__in_opt IPortableDevicePropVariantCollection *pObjectIDs,
\             /* [in] */ __RPC__in LPCWSTR pszDestinationFolderObjectID,
\             /* [unique][out][in] */ __RPC__deref_opt_inout_opt IPortableDevicePropVariantCollection **ppResults) = 0;
 IM: Copy \             /* [in] */ __RPC__in_opt IPortableDevicePropVariantCollection *pObjectIDs,
\             /* [in] */ __RPC__in LPCWSTR pszDestinationFolderObjectID,
\             /* [unique][out][in] */ __RPC__deref_opt_inout_opt IPortableDevicePropVariantCollection **ppResults) = 0;
;COMCLASS

IID_IUnknown 
COMCLASS: PortableDevice  {f7c0039a-4762-488a-b4b3-760ef9a1ba9b} {625e2df8-6392-4cf0-9ad1-3cfa5f17775c}
 IM: Open 
\             /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\             /* [in] */ __RPC__in_opt IPortableDeviceValues *pClientInfo) = 0;
 IM: SendCommand 
\             /* [in] */ const DWORD dwFlags,
\             /* [in] */ __RPC__in_opt IPortableDeviceValues *pParameters,
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceValues **ppResults) = 0;
 IM: Content 
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceContent **ppContent) = 0;
 IM: Capabilities 
\             /* [out] */ __RPC__deref_out_opt IPortableDeviceCapabilities **ppCapabilities) = 0;
 IM: Cancel \ void ) = 0;
 IM: Close \ void ) = 0;
 IM: Advise 
\             /* [in] */ const DWORD dwFlags,
\             /* [in] */ __RPC__in_opt IPortableDeviceEventCallback *pCallback,
\             /* [unique][in] */ __RPC__in_opt IPortableDeviceValues *pParameters,
\             /* [out] */ __RPC__deref_out_opt LPWSTR *ppszCookie) = 0;
 IM: Unadvise 
\             /* [in] */ __RPC__in LPCWSTR pszCookie) = 0;
 IM: GetPnPDeviceID 
\             /* [out] */ __RPC__deref_out_opt LPWSTR *ppszPnPDeviceID) = 0;
;COMCLASS
PortableDevice REOPEN
    var isConnected
    var deviceId 
    var content
    var props
    M: Connect ( -- ior)
        { \ vals -- }
        isConnected 0!
        CreateInstance S_OK?
        IF
            PortableDeviceValues NEW TO vals vals -> CreateInstance 
            S_OK?
            IF
                vals -> comObj @ deviceId @ Open 
                S_OK? isConnected !
            THEN
            vals -> Delete
        THEN
        lastError @
    ;
    
    M: Content@ ( -- contentInstance )  
        content @ ?DUP 0=
        IF
            0 SP@ Content S_OK?
            IF PortableDeviceContent >COMCLASS THEN 
            DUP content !
        THEN
    ;
    M: Properties@ ( -- propInstance )
        props @ ?DUP 0=
        IF
            0 SP@ Content@ ->CLASS PortableDeviceContent Properties S_OK?
            IF PortableDeviceProperties >COMCLASS THEN
            DUP props !
        THEN
    ;
    
    var devValues
    M: GetStringProperty ( prop -- a u )
        devValues @ 0=
        IF
            Properties@ ?DUP
            IF 
                >R 0 SP@ 0 Z" DEVICE" R> ->CLASS PortableDeviceProperties GetValues S_OK?
                IF
                    PortableDeviceValues >COMCLASS
                THEN
                devValues !
            THEN
        THEN
        devValues @ ?DUP
        IF
            >R >R 0 SP@ R> R> ->CLASS PortableDeviceValues GetStringValue S_OK?
            IF ASCIIZ> ELSE DROP S" ?" THEN
        THEN
    ;
    
    ALSO PROPKEYS 
    M: SerialNumber ( -- a u )   WPD_DEVICE_SERIAL_NUMBER GetStringProperty    ;
    M: PowerLevel ( -- a u )   WPD_DEVICE_POWER_LEVEL GetStringProperty    ;
    M: Model WPD_DEVICE_MODEL GetStringProperty ;
\    M: DateTime WPD_DEVICE_DATETIME GetStringProperty ;

    PREVIOUS

    CONSTR: init ( a u -- ) 
        init
        S>ZALLOC deviceId !
        content 0!
        
        isConnected 0!
    ;
;CLASS

PortableDeviceManager POINTER mgr
PortableDevice POINTER dev
PortableDeviceValues POINTER vals
PortableDeviceContent POINTER content
VARIABLE cnt
VARIABLE devIds
VARIABLE devName
VARIABLE devId
: test 
    ComInit
    PortableDeviceManager NEW TO mgr
    mgr CreateInstance
    mgr RefreshDeviceList
    cnt 0 mgr GetDevices 
    cnt @ . CR
    cnt @ 0 >
    IF
       cnt @ CELLS ALLOCATE THROW devIds !
       cnt devIds @ mgr GetDevices
       cnt @ 0
       DO
             devIds @ I CELLS + @ DUP ASCIIZ> TYPE CR
             DUP devId ! ASCIIZ> PortableDevice NEW TO dev
             dev Connect
             dev SerialNumber TYPE CR
             dev PowerLevel TYPE CR
             dev Model TYPE CR
\             >R 128 SP@ PAD R> mgr GetDeviceFriendlyName 
\             PAD SWAP TYPE CR
\             PortableDeviceValues NEW TO vals vals CreateInstance
\             PortableDevice NEW TO dev  dev CreateInstance
\             vals comObj @ devId @ dev Open 
\             0 SP@ dev Content PortableDeviceContent >COMCLASS TO content
\            0 SP@ dev Capabilities . CR
       LOOP
    THEN
    .S
    ComDestroy
;

WITH PortableDeviceManager
: test2 { \ mgr cnt devIds -- } \ }
    ?ComInit
    PortableDeviceManager NEW TO mgr
    mgr -> CreateInstance
    mgr -> RefreshDeviceList
    AT cnt 0 mgr -> GetDevices 
    cnt . CR
    cnt 0 >
    IF
       cnt CELLS ALLOCATE THROW TO devIds
       AT cnt devIds mgr -> GetDevices
       cnt 0
       DO
            I . CR
            devIds I CELLS + @ ASCIIZ> TYPE CR
       LOOP
    THEN
    ComDestroy
;

ENDWITH

test
\ test2

BYE
