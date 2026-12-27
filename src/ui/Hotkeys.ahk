; Teclas que valem enquanto a janela de busca está aberta. O atalho que abre a busca é HOTKEY_OPEN (Config.ahk)

#HotIf SearchWindow.Hwnd && WinActive("ahk_id " SearchWindow.Hwnd)
Up::ResultList.MoveSelection(-1)
Down::ResultList.MoveSelection(1)
Tab::ResultList.MoveSelection(1)
+Tab::ResultList.MoveSelection(-1)
Enter::SearchWindow.LaunchSelected()
NumpadEnter::SearchWindow.LaunchSelected()
^Enter::SearchWindow.LaunchSelected(true)        ; Ctrl+Enter = executar como administrador
F5::(ReloadEverything(), SearchWindow.Refresh())
#HotIf
