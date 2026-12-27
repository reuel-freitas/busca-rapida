; Processo auxiliar que roda o indexador fora da janela de busca, para ela nunca travar:
;   BuscaRapida.exe /index                 varredura completa
;   BuscaRapida.exe /index <arquivo.txt>   só os caminhos listados no arquivo (um por linha)

IsIndexerProcess() => A_Args.Length && A_Args[1] = "/index"

RunIndexerProcess() {
    log := IndexLog(INDEX_LOG)
    OnError((e, *) => (log.Add("ERRO: " e.Message), ExitApp(1)))        ; nunca mostra uma caixa de erro ao usuário

    drives := LocalDrives()
    rules := FolderRules.ForThisComputer(drives)
    worker := Indexer(IndexStore(INDEX_FILE), rules, ThisComputerSources(rules), log)
    if (A_Args.Length > 1) {
        ProcessSetPriority("BelowNormal")
        worker.Refresh(ReadPathList(A_Args[2]))
    } else {
        worker.RebuildAll(drives, UseBackgroundPriority)
    }
    log.Add("concluído")
    ExitApp()
}

ThisComputerSources(rules) {
    programs := [
        {name: "Steam", find: () => SteamGames(SteamFolder())},
        {name: "Epic Games", find: () => EpicGames(EpicManifestFolder())},
        {name: "Programas instalados", find: () => InstalledPrograms(RegistryKeys("Uninstall"), rules)}
    ]
    return {menu: () => StartMenuApps(true), programs: programs, appPaths: () => AppPathPrograms(RegistryKeys("App Paths"), rules)}
}

; CPU e disco só quando ninguém mais estiver usando
UseBackgroundPriority() {
    static PROCESS_MODE_BACKGROUND_BEGIN := 0x00100000
    DllCall("SetPriorityClass", "ptr", DllCall("GetCurrentProcess", "ptr"), "uint", PROCESS_MODE_BACKGROUND_BEGIN)
}

ReadPathList(listFile) {
    paths := []
    loop parse FileRead(listFile, "UTF-8"), "`n", "`r"
        if (A_LoopField != "")
            paths.Push(A_LoopField)
    try FileDelete(listFile)
    return paths
}
