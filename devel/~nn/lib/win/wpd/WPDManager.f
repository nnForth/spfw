\ $Id: WPDManager.f,v 1.1 2013/01/31 11:56:25 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-31 09:44

REQUIRE [[ ~yz/lib/automate.f
REQUIRE CLASS: ~nn/lib/class.f
CLASS: PortableDeviceManager
IID_IUnknown Interface: IID_IPortableDeviceManager {A1567595-4C2F-4574-A6FA-ECEF917B9A40}
 Method: .GetDevices \  /* [unique][out][in] */ __RPC__deref_opt_inout_opt LPWSTR *pPnPDeviceIDs,
\                       /* [out][in] */ __RPC__inout DWORD *pcPnPDeviceIDs) = 0;
 Method: .RefreshDeviceList \ void) = 0;
 Method: .GetDeviceFriendlyName \   /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\                                   /* [unique][out][in] */ __RPC__inout_opt WCHAR *pDeviceFriendlyName,
\                                   /* [out][in] */ __RPC__inout DWORD *pcchDeviceFriendlyName) = 0;
 Method: .GetDeviceDescription \    /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\                                   /* [unique][out][in] */ __RPC__inout_opt WCHAR *pDeviceDescription,
\                                   /* [out][in] */ __RPC__inout DWORD *pcchDeviceDescription) = 0;
 Method: .GetDeviceManufacturer \   /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\                                   /* [unique][out][in] */ __RPC__inout_opt WCHAR *pDeviceManufacturer,
\                                   /* [out][in] */ __RPC__inout DWORD *pcchDeviceManufacturer) = 0;
 Method: .GetDeviceProperty \       /* [in] */ __RPC__in LPCWSTR pszPnPDeviceID,
\                                   /* [in] */ __RPC__in LPCWSTR pszDevicePropertyName,
\                                   /* [unique][out][in] */ __RPC__inout_opt BYTE *pData,
\                                   /* [unique][out][in] */ __RPC__inout_opt DWORD *pcbData,
\                                   /* [unique][out][in] */ __RPC__inout_opt DWORD *pdwType) = 0;
 Method: .GetPrivateDevices \       /* [unique][out][in] */ __RPC__deref_opt_inout_opt LPWSTR *pPnPDeviceIDs,
\                                   /* [out][in] */ __RPC__inout DWORD *pcPnPDeviceIDs) = 0;

