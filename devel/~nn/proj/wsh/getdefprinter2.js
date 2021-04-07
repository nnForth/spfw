function GetDefaultPrinter() 
{
    var objWMIService=GetObject("winmgmts: {impersonationLevel=impersonate}!\\.\root\cimv2");
    var colInstalledPrinters=objWMIService.ExecQuery("Select * from Win32_Printer");
    var objPrinter;
    for(objPrinter in colInstalledPrinters){
        If((objPrinter.Attributes&4)==4)
	{
           return objPrinter.Name;
        }
    }
    return "";
}
