\ S" ~nn/lib/registry.f" INCLUDED
REQUIRE EVAL-SUBST ~nn/lib/subst.f
REQUIRE REG-SZ ~nn/lib/win/registry.f
REQUIRE ServiceCommandline ~nn/lib/win/svc/services.f

HKEY_CURRENT_USER VALUE  HKEY-INSTALL
: REG-PATH-RUN ( a u -- a1 u1) 
    S" %HKEY-INSTALL HKEY_NAME%\SOFTWARE\Microsoft\Windows\CurrentVersion\Run\%1 esPICKS%" 
    EVAL-SUBST ;

: doInstallRun ( a u -- ior )
   REG-PATH-RUN 
   ServiceCommandline ?DUP 0= IF DROP ModuleName THEN
   ['] REG-SZ CATCH DUP IF >R 2DROP 2DROP R> THEN  
;

: doUninstallRun ( S" ServiceName" -- ior )
    REG-PATH-RUN ['] REG-DELETE-VALUE 
    CATCH DUP IF >R 2DROP R> THEN  
;
