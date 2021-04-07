\ : INCLUDED 2DUP TYPE ." ..." HERE >R INCLUDED HERE R> - . CR ;
HERE
REQUIRE UseDLL ~nn/lib/win/usedll.f
REQUIRE " ~yz/lib/common.f 
REQUIRE RESOURCES: ~yz/lib/resources.f

UseDLL USER32.DLL
UseDLL KERNEL32.DLL
UseDLL GDI32.DLL
UseDLL COMCTL32.DLL

\ S" wfunc.f" INCLUDED
S" font.f" INCLUDED
S" window.f" INCLUDED
S" framewindow.f" INCLUDED
S" menu.f" INCLUDED
S" control.f" INCLUDED
S" controls/link.f" INCLUDED
S" controls/datetimepicker.f" INCLUDED
S" filedialogs.f" INCLUDED
S" image.f" INCLUDED

\ Идентификаторы меню
105 CONSTANT MI_CLOSE
106 CONSTANT MI_EXIT
107 CONSTANT MI_CUT
108 CONSTANT MI_PASTE
109 CONSTANT MI_CONTENT
110 CONSTANT MI_ABOUT
111 CONSTANT MI_TEXTFILE
111 CONSTANT MI_BINARY

CLASS: MyWindow <SUPER FrameWindow

        Button OBJ button
        Button OBJ button2
        Edit   OBJ edit1
        Static OBJ st1
        Static OBJ st2

        OpenDialog OBJ openDialog

        ListBox OBJ listBox1
        CheckBox OBJ chk1
        GroupBox OBJ grp1

        GroupBox OBJ grp2
        RadioButton OBJ rb21
        RadioButton OBJ rb22
        RadioButton OBJ rb23

        GroupBox OBJ grp3
        RadioButton OBJ rb31
        RadioButton OBJ rb32
        RadioButton OBJ rb33

        Button OBJ but3
        Static OBJ img
        Static OBJ xy
        LinkStatic OBJ link
        DateTimePicker OBJ dt
        DatePicker OBJ date
        TimePicker OBJ time
        Bevel OBJ b1
            :init auto visible 0 0 pos 100 10 size ;

VM: CreatePopup
   POPUPMENU
    POPUP
      S" &he he"                MI_CUT          MENUITEM
      S" &ha ha"        MI_PASTE        MENUITEM
    S" &yahho" END-POPUP
    POPUP
      S" &ku ku"        MI_CONTENT      MENUITEM
      S" &la la"        MI_ABOUT        MENUITEM
    S" &uhha" END-POPUP
   END-MENU   
;
        
VM: CreateMenu
    MENU
    POPUP
      POPUP
        S" &Text file"          MI_TEXTFILE     MENUITEM
        S" &Binary data"        MI_BINARY       MENUITEM
      S" &Open" END-POPUP
      S" &Close"        MI_CLOSE        MENUITEM
      MENUSEPARATOR
      S" &Exit"         MI_EXIT         MENUITEM
    S" &File" END-POPUP
    POPUP
      S" &Cut"          MI_CUT          MENUITEM
      S" &Paste"        MI_PASTE        MENUITEM
    S" &Edit" END-POPUP
    POPUP
      S" &Content"      MI_CONTENT      MENUITEM
      S" &About"        MI_ABOUT        MENUITEM
    S" &Help" END-POPUP
    END-MENU
    DUP vMenu !
;

MM: MI_ABOUT
   S" Демонстрация возможностей jOOP" ShowMessage
   ." thrID=" GetCurrentThreadId . CR
;

MM: MI_EXIT
   BYE
;
MM: MI_BINARY
    openDialog Execute DROP
    openDialog FileName edit1 SetText
;
               
M: InitListBox
  \ Вывести список только директорий в c:
    S" c:\*" DROP
    DDL_DIRECTORY DDL_EXCLUSIVE  OR
    LB_DIR listBox1 handle @
    SendMessageA DROP
;

M: button1Click
   S" Выберите меню File\open\text file" ShowMessage
;
VECT (button2Click)
M: button2Click  (button2Click) ;

M: but3Click
   <# 0 HOLD
        grp2 GetState S>D #S BL HOLD 2DROP 
        chk1 GetState S>D #S BL HOLD 2DROP
        rb23 GetState S>D #S BL HOLD 2DROP
        rb22 GetState S>D #S BL HOLD 2DROP
        rb21 GetState S>D #S BL HOLD 2DROP
        rb33 GetState S>D #S BL HOLD 2DROP
        rb32 GetState S>D #S BL HOLD 2DROP
        rb31 GetState S>D #S BL HOLD 2DROP
        link OrigProc @ S>D #S 
    #> ShowMessage
;

UseDLL shell32.dll

W: WM_DEVICECHANGE 
    S" WM_DEVICECHANCE" ShowMessage   
;
M: link_click
   SW_SHOWNORMAL    
   0 0
   S" http://nemtsev.virtualave.net/" DROP 
   S" open" DROP 
   0 ShellExecuteA DROP
;

:NONAME { Param Name Type hModule -- }
    ." BMP " Type . ." =" Name ASCIIZ> TYPE CR
    TRUE
; WNDPROC: enumBMP

Font POINTER sfont
M: Create \ { \ sfont }
\   WS_EX_CLIENTEDGE vExStyle !   
   Create
   S" my group " 2 2 170 120 this grp1 Install
   BS_ICON BS_TEXT OR BS_RIGHT OR button vStyle !
   S" click me" 10 10 20 20 this button Install
   ['] button1Click button OnClick !
   S" bigicon256" DROP LoadIconResource32 IMAGE_ICON button SetImage
   S" click me" button SetText
   
   S" asd"  110 1 40 40 this listBox1 Install
   InitListBox
    
   WS_TABSTOP edit1 vStyle !
   S" Hello"  10 35 80 11 this edit1 Install
   max-path edit1 SetLimit

   S" Check Box" 10 45 80 11 this chk1 Install

   S" Модальное окно" 40 60 50 20 this button2 Install
   ['] button2Click button2 OnClick !
   S" Это просто текст, причем особенным шрифтом. Обратите на это внимание"
   100 40 70 80 this st1 Install
   
   Font NEW TO sfont
   S" Comic Sans MS" DROP sfont lpszFace !
   20 sfont height !
   sfont Create
   sfont handle @ st1 SetFont

   
   S" Кликните правой кнопкой мыши на форме. Это окно - не диалог Windows!!!"
   20 100 150 30 this st2 Install      



   WS_TABSTOP grp2 vStyle !
   S"  Group1 " 18 120 60 55 this grp2 Install
   WS_TABSTOP WS_GROUP OR rb21 vStyle !
   S" Radio1" 20 130 50 16 this rb21 Install
   rb21 Checked
   S" Radio2" 20 145 50 16 this rb22 Install
   S" Radio3" 20 160 50 16 this rb23 Install

   WS_TABSTOP grp3 vStyle !
   S"  Group2 " 88 120 60 55 this grp3 Install
   WS_TABSTOP WS_GROUP OR rb31 vStyle !
   S" Radio1" 90 130 50 16 this rb31 Install
   rb31 Checked
   S" Radio2" 90 145 50 16 this rb32 Install
   S" Radio3" 90 160 50 16 this rb33 Install
   
\   S" Test radio" 150 130 50 20 this but3 Install
\   ['] but3Click but3 OnClick !
   S" :" 150 150 50 16 this xy Install

   ['] link_click link OnClick !
   S" http://nemtsev.virtualave.net/" 180 100 100 10 this link Install

\   S" " 180 110 35 10 this dt Install
\   S" " 180 120 30 10 this time Install
\   S" HH':'mm" time SetFormat
\   23 25 26 time Set
\   S" " 180 130 40 10 this date Install
\   1999 1 20 3 date Set


   S" Times New Roman" DROP sfont lpszFace !   
   TRUE sfont italic !
   FW_BOLD sfont weight !
   sfont Create
   sfont handle @ st2 SetFont

   SS_BITMAP img vStyle !
   S" sundial" 180 10 208 164 this img Install

   S" pooh2" DROP IMAGE-BASE LoadBitmapA 
\   LR_LOADFROMFILE 164 208 IMAGE_BITMAP  S" sundial2-half.bmp" DROP HINST LoadImageA
   IMAGE_BITMAP STM_SETIMAGE img SendMessage DROP
   ." Main thrID=" GetCurrentThreadId . CR
;


M: button2ClickX { \ w }
   MyWindow NEW TO w
   this w => Create
   105 55 200 160 w => Move       
   S" Classes by Nicholas Nemtsev" w => SetText   
   w => ShowModal DROP

   w DELETE
;

' button2ClickX TO (button2Click)

W: WM_MOUSEMOVE
    lparam @ DUP 0xFFFF AND SWAP 16 RSHIFT 
    FromPixels 
\    SP@ handle @ ScreenToClient DROP
    <# 0 HOLD S>D #S 2DROP [CHAR] : HOLD S>D #S #>
    xy SetText
    0
;
M: TimeDate
    time Get . . . CR
    date Get . . . . CR
;

;CLASS

MyWindow POINTER w
: test 
\   TlsAlloc TO TlsIndexStore
\   SaveTlsIndex

   AT-PROCESS-STARTING
   AT-THREAD-STARTING
   MyWindow NEW TO w
   0 w Create
   S" Nicholas Nemtsev's Classes" w SetText
\   w GetText ShowMessage
   50 50 300 200 w Move    
   w Show
\   w Update
   w Run 
   w TimeDate
   w Delete
   BYE
;

CR HERE SWAP - .( Size is ) . CR
\ test BYE
\ 85000 TO IMAGE-SIZE
' test MAINX !
\ TRUE TO ?GUI

\ 512 1024 * TO IMAGE-SIZE 


\ RESOURCES: wintest.fres 
\ S" wintest.exe" SAVE BYE
test
