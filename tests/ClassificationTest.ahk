class ClassificationTest {
    static Reconhece_instaladores_pelo_nome_do_arquivo(ws) {
        AssertAll(["Claude Setup (1)", "VSCodeUserSetup-x64-1.107.0", "CapCut_7681_installer", "EAappInstaller", "Instalador do Fulano"
            , "unins000", "Uninstall", "Uninstall Kimi", "uninstallRGSCRedistributable", "vcredist_x64", "FooPortable_1.2.paf"], IsInstallerName, true)
    }

    static Reconhece_instaladores_com_o_nome_do_programa(ws) {
        AssertTrue(IsInstaller("Antigravity", ProgramInfo({product: "Antigravity", comments: "This installation was built with Inno Setup."})))
        AssertTrue(IsInstaller("Granola - AI Notepad", ProgramInfo({product: "Granola", packer: "nsis"})))
        AssertTrue(IsInstaller("tailscale", ProgramInfo({product: "Tailscale", packer: "wix"})))
        AssertTrue(IsInstaller("MediaCreationTool", ProgramInfo({description: "Windows 11 Setup"})))
        AssertTrue(IsInstaller("AMD_Chipset_Drivers", ProgramInfo({description: "AMD_Chipset_Drivers Installation"})))
        AssertTrue(IsInstaller("jogo", ProgramInfo({originalName: "uninstall.exe"})))
    }

    static Não_confunde_programas_com_instaladores(ws) {
        isInstallerProgram := (name) => IsInstaller(name, ProgramInfo({product: name, description: name}))
        AssertAll(["rufus-4.13", "Display Driver Uninstaller", "Geek Uninstaller", "AnyDesk", "firefox"], isInstallerProgram, false)
        AssertTrue(!IsInstaller("7-ZipPortable", ProgramInfo({product: "7-Zip Portable", packer: "nsis"})), "launcher portátil feito com NSIS")
    }

    static Reconhece_auxiliares(ws) {
        AssertAll(["UnityCrashHandler64", "CrashReportClient", "steamerrorreporter64", "msedgewebview2", "plugin-container", "nvfvsdksvc_x64"
            , "Updater", "GoogleUpdate", "EpicGamesUpdater", "pythonw", "squirrel", "chrome_proxy", "AMDSplashScreen", "Discord Helper"], IsAuxiliaryName, true)
    }

    static Não_confunde_programas_com_auxiliares(ws) {
        AssertAll(["CrashBandicootNSaneTrilogy", "8BitDo Firmware Updater", "Discord", "Hunger", "Proxifier", "node-red-desktop"
            , "Plex Media Server"], IsAuxiliaryName, false)
    }
}
