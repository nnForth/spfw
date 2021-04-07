\ $Id: test.f,v 1.3 2013/02/26 19:06:40 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-01-25 11:15

TRUE TO DEBUG?
~nn/lib/win/ts/ts.f
\ REQUIRE TaskService ~nn/lib/win/ts/TaskService.f
\ REQUIRE TaskFolder  ~nn/lib/win/ts/TaskFolder.f
\ REQUIRE TaskDefinition ~nn/lib/win/ts/TaskDefinition.f

TaskService POINTER ts
TaskFolder POINTER folder
TaskFolder POINTER folder2
TaskFolder POINTER folder3
TaskFolder POINTER root
TaskFolderCollection POINTER folders
RegisteredTaskCollection POINTER tasks
RegisteredTask POINTER task
RegistrationInfo POINTER ri
TaskDefinition POINTER td
ActionCollection POINTER actions
TriggerCollection POINTER triggers
ExecAction POINTER exec_act
TaskSettings POINTER tset
TimeTrigger POINTER trigger

: test
    ComInit
\    S" n3" S" nemtsev" S" " S" tofemiv" TaskService NEW TO ts
    S" " S" " S" " S" " TaskService NEW TO ts
    ts Connect
    ts Connected? ." conn?=" . CR
    S" nnSync" ts GetFolder TO folder
    S" test_Task_Name" folder DeleteTask
    S" " ts GetFolder TO root
    folder GetPath TYPE CR
    S" testSubFolder" folder CreateFolder TO folder2
    0 S" testSubFolder" folder DeleteFolder

    folder GetTasks TO tasks
    tasks Count DUP . CR 1+
    1 DO
        I tasks GetItem ?DUP
        IF TO task
            task GetName TYPE SPACE 
            task GetPath TYPE SPACE 
            task GetState . CR
\            task GetName S" nnSync_Task_ToNas" COMPARE 0=
\            IF task Run . CR THEN
        THEN
    LOOP

    0 root GetFolders TO folders
    folders Count . CR
    folders Count 0
    DO
        I 1+ folders GetItem ?DUP 
        IF  TO folder3
            folder3 GetPath TYPE CR
        ELSE ." Can't get item " I 1+ . CR THEN
    LOOP

    0 ts NewTask TO td
    td GetRegistrationInfo TO ri
    S" This is a description" ri SetDescription
    td GetActions TO actions
    actions CreateExecAction TO exec_act
    S" C:\windows\system32\cmd.exe" exec_act SetPath
    S" /k" exec_act SetArgs
    td GetSettings TO tset
    FALSE tset SetStopIfGoingOnBatteries
    FALSE tset SetDisallowStartIfOnBatteries
    FALSE tset SetAllowHardTerminate 

    td GetTriggers TO triggers
    triggers CreateTimeTrigger TO trigger
    \ S" 2013-01-30T18:46:00" trigger SetStartBoundary
    TIME@ 1 MINUTE+ TIME>S trigger SetStartBoundary
 \   td GetXmlText TYPE CR
    S" test_Task_Name" td SELF folder RegisterTask TO task
\    task GetXml TYPE CR

    ComDestroy
;
test
