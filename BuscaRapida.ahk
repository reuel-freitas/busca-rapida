#Requires AutoHotkey v2.0
#SingleInstance Off          ; ver src\SingleInstance.ahk
#NoTrayIcon                  ; o ícone aparece em CreateTrayMenu; o processo auxiliar não tem um
;@Ahk2Exe-SetName Busca Rápida
;@Ahk2Exe-SetDescription Busca Rápida
;@Ahk2Exe-SetVersion 1.0.0
;@Ahk2Exe-SetCopyright MIT License
;@Ahk2Exe-SetMainIcon icon.ico

#Include src\Config.ahk
#Include src\Search.ahk
#Include src\History.ahk
#Include src\Catalog.ahk
#Include src\Launcher.ahk
#Include src\Installer.ahk
#Include src\SingleInstance.ahk

; Onde e como os apps são encontrados
#Include src\discovery\Paths.ahk
#Include src\discovery\Drives.ahk
#Include src\discovery\Names.ahk
#Include src\discovery\Executable.ahk
#Include src\discovery\Classification.ahk
#Include src\discovery\FolderListing.ahk
#Include src\discovery\FolderRules.ahk
#Include src\discovery\FileScanner.ahk
#Include src\discovery\KnownApps.ahk
#Include src\discovery\sources\StartMenu.ahk
#Include src\discovery\sources\Steam.ahk
#Include src\discovery\sources\EpicGames.ahk
#Include src\discovery\sources\WindowsRegistry.ahk

; Quando procurar, e em qual processo
#Include src\indexing\IndexStore.ahk
#Include src\indexing\Indexer.ahk
#Include src\indexing\IndexerProcess.ahk
#Include src\indexing\Watchers.ahk
#Include src\indexing\Changes.ahk
#Include src\indexing\IndexScheduler.ahk

#Include src\ui\Graphics.ahk
#Include src\ui\Icons.ahk
#Include src\ui\ResultList.ahk
#Include src\ui\SearchWindow.ahk
#Include src\ui\TrayMenu.ahk
#Include src\ui\Hotkeys.ahk

Main()

; Argumentos: /welcome (depois de instalar), /show (auto-recuperação, ver SearchWindow.Show),
; /preview [texto] (usado só para tirar print) e /index (processo auxiliar, ver IndexerProcess.ahk)
Main() {
    if IsIndexerProcess() {
        HideFromOtherInstances()
        RunIndexerProcess()          ; não volta
    }

    ; O .exe baixado se instala sozinho na pasta do usuário (sem pedir admin)
    if (A_IsCompiled && A_ScriptFullPath != INSTALL_EXE)
        Install()

    CloseOtherInstances()
    Icons.Init()
    SearchWindow.Create()
    History.Load()
    Catalog.Reload()
    SetTimer(() => Catalog.Reload(), 5 * 60 * 1000)   ; atualiza a lista a cada 5 min
    CreateTrayMenu()
    Hotkey(HOTKEY_OPEN, (*) => SearchWindow.Toggle())

    mode := A_Args.Length ? A_Args[1] : ""
    if (mode = "/preview") {
        SearchWindow.Show(false)
        SearchWindow.input.Value := A_Args.Length > 1 ? A_Args[2] : ""
        SearchWindow.Refresh()
        return
    }
    if (mode = "/welcome")
        SetTimer(Welcome, -300)
    if (mode = "/show")
        SetTimer(() => SearchWindow.Show(), -200)
    IndexScheduler.Start(() => Catalog.Reload())
}
