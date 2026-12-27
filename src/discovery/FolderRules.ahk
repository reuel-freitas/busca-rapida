; O mapa do disco: onde os aplicativos ficam e onde não adianta procurar.
;
; - Pasta compartilhada: agrupa programas independentes (Program Files, Downloads, a raiz do disco...).
;   Cada item dentro dela é uma "unidade": a pasta de um app ou um .exe solto.
; - Pasta de dados: compartilhada, mas feita para dados de programas (AppData, ProgramData).
;   Só entra o que tem claramente o nome da própria pasta.
; - Pasta bloqueada: sistema, caches, pacotes de desenvolvimento e sobras de instalação.
class FolderRules {
    static BLOCKED_NAMES := "i)^(\..*|\$.*|system volume information|windows\.old|perflogs|config\.msi|msocache"
        . "|windowsapps|xboxgames|steamapps|package cache|installers?\d*|__installer|installshield installation information"
        . "|_?commonredist|redist|redists|redistributables?|prerequisites|directx|easyanticheat|battleye"
        . "|te?mp|squirreltemp|patch|patches|updates?|staging|caches?|code cache|user data|crashpad|crashdumps|__macosx"
        . "|node_modules|site-packages|dist-packages|__pycache__|venv|virtualenv|obj|deps|cmakefiles)$"

    __New() {
        this.shared := TextMap()        ; pasta → "apps" ou "data"
        this.blocked := TextMap()
        this.allowed := []              ; pastas compartilhadas que ficam dentro de uma bloqueada
    }

    static ForThisComputer(drives) {
        rules := FolderRules()
        for drive in drives
            rules.AddDrive(drive)
        rules.AddProfile(EnvGet("USERPROFILE"))
        for id in ["{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}", "{374DE290-123F-4565-9164-39C4925E467B}", "{FDD39AD0-238F-46AF-ADB4-6C85480369C7}"]
            rules.Share(KnownFolder(id))                    ; Desktop, Downloads e Documentos (podem ter sido movidos)
        for name in ["OneDrive", "OneDriveConsumer", "OneDriveCommercial"]
            rules.Share(EnvGet(name))
        rules.Block(A_WinDir)
        return rules
    }

    AddDrive(drive) {
        this.Share(drive)
        for name in ["Windows", "Recovery", "AMD", "NVIDIA", "Intel"]       ; os três últimos são drivers descompactados
            this.Block(drive "\" name)
        this.AddProgramFiles(drive "\Program Files")
        this.AddProgramFiles(drive "\Program Files (x86)")
        this.Share(drive "\ProgramData", "data")
        this.Block(drive "\ProgramData\Microsoft")
        this.Share(drive "\ProgramData\chocolatey\lib")
        this.Share(drive "\ProgramData\scoop\apps")
        this.Share(drive "\Users")
        loop files drive "\Users\*", "D"
            this.AddProfile(A_LoopFilePath)
    }

    AddProgramFiles(dir) {
        this.Share(dir)
        for name in ["Common Files", "Internet Explorer", "Windows Defender", "Windows Defender Advanced Threat Protection"
            , "Windows Mail", "Windows Media Player", "Windows NT", "Windows Photo Viewer", "Windows Security", "Windows Sidebar"
            , "WindowsPowerShell", "ModifiableWindowsApps", "Microsoft Update Health Tools", "MSBuild", "Reference Assemblies", "dotnet"]
            this.Block(dir "\" name)
    }

    AddProfile(dir) {
        this.Share(dir)
        for name in ["Desktop", "Downloads", "Documents", "AppData\Local\Programs", "scoop\apps"]
            this.Share(dir "\" name)
        for name in ["AppData", "AppData\Local", "AppData\LocalLow", "AppData\Roaming"]
            this.Share(dir "\" name, "data")
        this.Block(dir "\AppData\Local\Packages")
        this.Block(dir "\AppData\Local\Microsoft")
        this.Allow(dir "\AppData\Local\Microsoft\WinGet\Packages")
    }

    Share(dir, kind := "apps") {
        if (dir != "")
            this.shared[RTrim(dir, "\")] := kind
    }

    Block(dir) => this.blocked[dir] := true

    Allow(dir) {
        this.Share(dir)
        this.allowed.Push(dir)
    }

    IsShared(dir) => this.shared.Has(dir)

    IsDataFolder(dir) => this.shared.Get(dir, "") = "data"

    ; Confere só esta pasta, sem olhar as de cima (a varredura já passou por elas)
    IsBlockedFolder(dir) => this.blocked.Has(dir) || FileNameOf(dir) ~= FolderRules.BLOCKED_NAMES

    ; Confere o caminho inteiro
    IsBlocked(path) {
        for dir in this.allowed
            if StartsWith(path, dir "\")
                return this.HasBlockedFolder(path, dir)
        return this.HasBlockedFolder(path, "")
    }

    HasBlockedFolder(path, trusted) {
        while (path != trusted && path != "") {
            if this.IsBlockedFolder(path)
                return true
            path := ParentFolder(path)
        }
        return false
    }

    ; A pasta do app (ou o .exe solto): o primeiro nível abaixo da pasta compartilhada mais próxima
    UnitOf(path) {
        while ((parent := ParentFolder(path)) != "" && !this.IsShared(parent))
            path := parent
        return path
    }
}

; Nomes que não dizem de qual programa é a pasta ("bin", "x64", "app-1.2.3", "24.08")
IsGenericFolder(name) {
    static GENERIC := "i)^(bin|bin32|bin64|binaries|x64|x86|win32|win64|(64|32)[\s\-]?bits?|windows|win|win-unpacked|apps?|application|programs?"
        . "|release|debug|dist|build|current|live|retail|shipping|client|app-[\d.]+.*|v?[\d.]+)$"
    return name ~= GENERIC
}
