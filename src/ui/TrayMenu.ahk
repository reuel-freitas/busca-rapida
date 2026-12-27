; Menu do ícone perto do relógio

CreateTrayMenu() {
    static OPEN_ITEM := "Abrir busca  (Alt+Espaço)", STARTUP_ITEM := "Iniciar com o Windows"
    A_IconTip := APP_NAME "  (Alt+Espaço)"
    tray := A_TrayMenu
    if A_IsCompiled {
        tray.Delete()
        tray.Add(OPEN_ITEM, (*) => SearchWindow.Show())
        tray.Add("Recarregar lista de apps", (*) => ReloadEverything())
        tray.Add()
        tray.Add(STARTUP_ITEM, ToggleStartup)
        if FileExist(STARTUP_LNK)
            tray.Check(STARTUP_ITEM)
        tray.Add("Desinstalar", Uninstall)
        tray.Add()
        tray.Add("Sair", (*) => ExitApp())
    } else {
        tray.Insert("1&", OPEN_ITEM, (*) => SearchWindow.Show())
        tray.Insert("2&", "Recarregar lista de apps", (*) => ReloadEverything())
        tray.Insert("3&")
    }
    tray.Default := OPEN_ITEM
    tray.ClickCount := 1
    A_IconHidden := false
}

; Atualiza já o que está à mão e pede uma varredura completa em segundo plano
ReloadEverything() {
    Catalog.Reload()
    IndexScheduler.RequestFullScan()
}
