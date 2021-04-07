\ $Id: changes.f,v 1.1 2013/02/13 18:00:36 nncron38 Exp $
\ Author: Nicholas Nemtsev
\ Creation time: 2013-02-13 20:41


\ void PrintNotifyInfo(PFILE_NOTIFY_INFORMATION pNotify)
\ {
\     WCHAR szwFileName[MAX_PATH];
\     ULONG ulCount = min(pNotify->FileNameLength/2, MAX_PATH-1);
\     wcsncpy(szwFileName, pNotify->FileName, ulCount);
\     szwFileName[ulCount] = L'\0';
\     wprintf(L"%d. %s\n", pNotify->Action, szwFileName);
\ }
\  
\ int _tmain(int argc, _TCHAR* argv[])
\ {
\     LPCTSTR lpszRootFolder = "C:\\MSD\\ai9";
\     
\     HANDLE hDir = CreateFile(lpszRootFolder,
\             GENERIC_READ,
\             FILE_SHARE_READ|FILE_SHARE_WRITE|FILE_SHARE_DELETE,
\             NULL,
\             OPEN_EXISTING,
\             FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OVERLAPPED,
\             NULL
\             );
\  
\         // Специальная структура для асинхронных операций
\     OVERLAPPED o = {};
\         // Событие завершения операции
\     o.hEvent = CreateEvent(0, FALSE, FALSE, 0);
\  
\     DWORD nBufferLength = 60*1024;
\     BYTE* lpBuffer = new BYTE[nBufferLength];
\     bool bStop = false;
\     while(!bStop)
\     { 
\         // Запускаем функцию в асинхронном режиме и сразу же получаем управление. Код возврата не интересует.
\         DWORD returnedBytes = 0;
\         ReadDirectoryChangesW(hDir, lpBuffer, nBufferLength, TRUE,
\             FILE_NOTIFY_CHANGE_FILE_NAME | FILE_NOTIFY_CHANGE_DIR_NAME,
\             &returnedBytes, &o, 0);//указать адрес структуры overlapped
\  
\                 // Теперь необходимо дождаться начатой операции
\         DWORD dwWaitStatus = WaitForSingleObject(o.hEvent, INFINITE);
\  
\                // Всё закончтлось, можем обработать результат
\         switch(dwWaitStatus) 
\         { 
\         case WAIT_OBJECT_0: 
\             {
\                 DWORD seek = 0;
\                 while(seek < nBufferLength)
\                 {
\                     PFILE_NOTIFY_INFORMATION pNotify = PFILE_NOTIFY_INFORMATION(lpBuffer + seek);
\                     seek += pNotify->NextEntryOffset;
\  
\                     PrintNotifyInfo(pNotify);
\  
\                     if(pNotify->NextEntryOffset == 0)
\                         break;
\                 } // while
\             }
\             break; 
\         default: 
\             bStop = true;
\             break;
\         } // switch
\     } // while
\  
\         // В конце обязательно подчистим ресурсы
\     CloseHandle(o.hEvent);
\     delete [] lpBuffer;
\ }

