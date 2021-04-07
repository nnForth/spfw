\ $Id: mixer.f,v 1.1 2013/04/08 18:52:52 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-04-08 21:39

REQUIRE COMCLASS: ~nn/lib/win/com.f

IID_IUnknown
COMCLASS: MMDeviceEnumerator {BCDE0395-E52F-467C-8E3D-C4579291692E} {A95664D2-9614-4F35-A746-DE8DB63617E6}
IM: EnumAudioEndpoints
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE EnumAudioEndpoints( 
\             /* [annotation][in] */  __in  EDataFlow dataFlow,
\             /* [annotation][in] */  __in  DWORD dwStateMask,
\             /* [annotation][out] */ __out  IMMDeviceCollection **ppDevices) = 0;
IM: GetDefaultAudioEndpoint         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE GetDefaultAudioEndpoint( 
\             /* [annotation][in] */  __in  EDataFlow dataFlow,
\             /* [annotation][in] */  __in  ERole role,
\             /* [annotation][out] */ __out  IMMDevice **ppEndpoint) = 0;
IM: GetDevice         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE GetDevice( 
\             /* [annotation][in] */  __in  LPCWSTR pwstrId,
\             /* [annotation][out] */ __out  IMMDevice **ppDevice) = 0;
IM: RegisterEndpointNotificationCallback         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE RegisterEndpointNotificationCallback( 
\             /* [annotation][in] */ __in  IMMNotificationClient *pClient) = 0;
IM: UnregisterEndpointNotificationCallback         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE UnregisterEndpointNotificationCallback( 
\             /* [annotation][in] */ __in  IMMNotificationClient *pClient) = 0;
;COMCLASS

IID_IUnknown
COMCLASS: MMDevice  {} {D666063F-1587-4E43-81F1-B948E807363F}
IM: Activate
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE Activate( 
\             /* [annotation][in] */ __in  REFIID iid,
\             /* [annotation][in] */ __in  DWORD dwClsCtx,
\             /* [annotation][unique][in] */ __in_opt  PROPVARIANT *pActivationParams,
\             /* [annotation][iid_is][out] */__out  void **ppInterface) = 0;
IM: OpenPropertyStore         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE OpenPropertyStore( 
\             /* [annotation][in] */  __in  DWORD stgmAccess,
\             /* [annotation][out] */ __out  IPropertyStore **ppProperties) = 0;
IM: GetId         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE GetId( 
\             /* [annotation][out] */ __deref_out  LPWSTR *ppstrId) = 0;
IM: GetState         
\         virtual /* [helpstring][id] */ HRESULT STDMETHODCALLTYPE GetState( 
\             /* [annotation][out] */ 
\             __out  DWORD *pdwState) = 0;
;COMCLASS 


MMDeviceEnumerator REOPEN
    M: GetDefAudioEndpoint ( -- obj/0 )
        0 SP@ 1 0 GetDefaultAudioEndpoint S_OK?
        IF MMDevice >COMCLASS
        ELSE DROP 0 THEN
    ;
;CLASS

IID_IUnknown
COMCLASS: AudioEndpointVolume {} {5CDF2C82-841E-4546-9722-0CF74078229A}
IM: RegisterControlChangeNotify
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE RegisterControlChangeNotify( 
\             /* [annotation][in] */  __in  IAudioEndpointVolumeCallback *pNotify) = 0;
IM: UnregisterControlChangeNotify         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE UnregisterControlChangeNotify( 
\             /* [annotation][in] */ __in  IAudioEndpointVolumeCallback *pNotify) = 0;
IM: GetChannelCount         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetChannelCount( 
\             /* [annotation][out] */ __out  UINT *pnChannelCount) = 0;
IM: SetMasterVolumeLevel         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE SetMasterVolumeLevel( 
\             /* [annotation][in] */  __in  float fLevelDB,
\             /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: SetMasterVolumeLevelScalar         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE SetMasterVolumeLevelScalar( 
\             /* [annotation][in] */  __in  float fLevel,
\             /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: GetMasterVolumeLevel         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetMasterVolumeLevel( 
\             /* [annotation][out] */__out  float *pfLevelDB) = 0;
IM: GetMasterVolumeLevelScalar         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetMasterVolumeLevelScalar( 
\             /* [annotation][out] */ __out  float *pfLevel) = 0;
IM: SetChannelVolumeLevel         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE SetChannelVolumeLevel( 
\             /* [annotation][in] */  __in  UINT nChannel,
\             float fLevelDB,    /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: SetChannelVolumeLevelScalar         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE SetChannelVolumeLevelScalar( 
\             /* [annotation][in] */ __in  UINT nChannel,
\             float fLevel,      /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: GetChannelVolumeLevel
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetChannelVolumeLevel( 
\             /* [annotation][in] */   __in  UINT nChannel,
\             /* [annotation][out] */  __out  float *pfLevelDB) = 0;
IM: GetChannelVolumeLevelScalar
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetChannelVolumeLevelScalar( 
\             /* [annotation][in] */   __in  UINT nChannel,
\             /* [annotation][out] */  __out  float *pfLevel) = 0;
IM: SetMute         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE SetMute( 
\             /* [annotation][in] */   __in  BOOL bMute,
\             /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: GetMute         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetMute( 
\             /* [annotation][out] */  __out  BOOL *pbMute) = 0;
IM: GetVolumeStepInfo         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetVolumeStepInfo( 
\             /* [annotation][out] */   __out  UINT *pnStep,
\             /* [annotation][out] */   __out  UINT *pnStepCount) = 0;
IM: VolumeStepUp         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE VolumeStepUp( 
\             /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: VolumeStepDown         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE VolumeStepDown( 
\             /* [unique][in] */ LPCGUID pguidEventContext) = 0;
IM: QueryHardwareSupport         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE QueryHardwareSupport( 
\             /* [annotation][out] */  __out  DWORD *pdwHardwareSupportMask) = 0;
IM: GetVolumeRange         
\         virtual /* [helpstring] */ HRESULT STDMETHODCALLTYPE GetVolumeRange( 
\             /* [annotation][out] */  __out  float *pflVolumeMindB,
\             /* [annotation][out] */ __out  float *pflVolumeMaxdB,
\             /* [annotation][out] */ __out  float *pflVolumeIncrementdB) = 0;
;COMCLASS

MMDevice REOPEN
    M: GetEndpointVolume { \ * AudioEndpointVolume pVol -- obj/0 }
        AudioEndpointVolume NEW TO pVol
        0 SP@ 0 clsctx_inproc_server pVol InterfaceID Activate S_OK?
        IF pVol comObj ! pVol SELF
        ELSE DROP 0 
            pVol Delete
        THEN
    ;
;CLASS


MMDeviceEnumerator POINTER pEnum
MMDevice POINTER pDev
AudioEndpointVolume POINTER pVol
: test
    MMDeviceEnumerator NEW TO pEnum
    pEnum CreateInstance . CR
    pEnum GetDefAudioEndpoint DUP . CR TO pDev
    pDev GetEndpointVolume DUP . CR TO pVol
    0 0 pVol SetMute . CR
    20 0 DO 0 pVol VolumeStepUp DROP 100 PAUSE ." ." LOOP

;

test
