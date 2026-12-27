; Instalação na pasta do usuário, início com o Windows e desinstalação

Install() {
    ; fecha uma versão antiga que esteja rodando (atualização)
    for p in ComObjGet("winmgmts:").ExecQuery("SELECT ProcessId, ExecutablePath FROM Win32_Process WHERE Name='" APP_EXE "'")
        if (p.ExecutablePath = INSTALL_EXE)
            ProcessClose(p.ProcessId), ProcessWaitClose(p.ProcessId, 3)
    try {
        DirCreate(INSTALL_DIR)
        FileCopy(A_ScriptFullPath, INSTALL_EXE, true)
        FileCreateShortcut(INSTALL_EXE, STARTUP_LNK, INSTALL_DIR)
        FileCreateShortcut(INSTALL_EXE, MENU_LNK, INSTALL_DIR, , "Busque e abra apps com Alt+Espaço")
    } catch as e {
        MsgBox("Não foi possível instalar o " APP_NAME ".`n`n" e.Message, APP_NAME, "Iconx")
        ExitApp
    }
    Run('"' INSTALL_EXE '" /welcome')
    ExitApp
}

Welcome() {
    MsgBox("Pronto! O " APP_NAME " está instalado.`n`n"
        . "Aperte  Alt + Espaço  em qualquer lugar para buscar e abrir seus apps.`n`n"
        . "Ele já abre sozinho quando o Windows liga. Para desinstalar, clique com o botão "
        . "direito no ícone da lupa, perto do relógio.", APP_NAME, "Iconi")
}

ToggleStartup(item, *) {
    if FileExist(STARTUP_LNK) {
        FileDelete(STARTUP_LNK)
        A_TrayMenu.Uncheck(item)
    } else {
        FileCreateShortcut(A_ScriptFullPath, STARTUP_LNK, A_ScriptDir)
        A_TrayMenu.Check(item)
    }
}

Uninstall(*) {
    if (MsgBox("Remover o " APP_NAME " deste computador?", APP_NAME, "YesNo Icon?") != "Yes")
        return
    IndexScheduler.Stop()                       ; o processo auxiliar seguraria o .exe e a pasta não seria apagada
    try FileDelete(STARTUP_LNK)
    try FileDelete(MENU_LNK)
    if A_IsCompiled
        Run(A_ComSpec ' /c ping -n 3 127.0.0.1 >nul & rmdir /s /q "' INSTALL_DIR '"', , "Hide")
    MsgBox(APP_NAME " foi removido.", APP_NAME, "Iconi T3")
    ExitApp
}
