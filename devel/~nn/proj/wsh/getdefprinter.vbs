function GetDefaultPrinter
    GetDefaultPrinter=vbNullString
    Set objWMIService=GetObject("winmgmts: {impersonationLevel=impersonate}!\\.\root\cimv2")
    Set colInstalledPrinters=objWMIService.ExecQuery("Select * from Win32_Printer")
    For Each objPrinter in colInstalledPrinters
        If objPrinter.Attributes and 4 Then
           GetDefaultPrinter=objPrinter.Name
           Exit For
        End If
    Next
end function


