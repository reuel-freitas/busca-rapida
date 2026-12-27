; Programas registrados no Windows: lista de instalados e App Paths.
; UninstallString nunca é lido: ele aponta para o desinstalador, não para o programa.

RegistryKeys(subkey) {
    keys := []
    for root in ["HKCU\Software", "HKLM\SOFTWARE", "HKLM\SOFTWARE\WOW6432Node"]
        keys.Push(root "\Microsoft\Windows\CurrentVersion\" subkey)
    return keys
}

; ================= Programas instalados =================
InstalledPrograms(keys, rules, inspect := InspectExecutable) {
    programs := []
    for key in keys
        loop reg key, "K" {
            try program := ReadInstalledProgram(key "\" A_LoopRegName, rules, inspect)
            catch
                continue                    ; uma entrada corrompida não derruba as outras
            if program
                programs.Push(program)
        }
    return programs
}

ReadInstalledProgram(key, rules, inspect) {
    name := CollapseSpaces(RegRead(key, "DisplayName", ""))
    if (name = "" || StrLen(name) > 100 || FileNameOf(key) ~= "i)^Steam App \d+$")       ; ver Steam.ahk
        return ""
    if (RegRead(key, "SystemComponent", 0) = 1 || RegRead(key, "ParentKeyName", "") != "" || RegRead(key, "ReleaseType", "") != "")
        return ""                           ; componentes e atualizações do Windows

    path := ExecutableFromIcon(RegRead(key, "DisplayIcon", ""))
    if !IsLaunchable(path, rules, inspect)
        path := MainExecutableIn(ExpandPath(RegRead(key, "InstallLocation", "")), name, rules, inspect)
    return path = "" ? "" : {name: CleanName(name), fullName: name, target: path}
}

; "C:\App\app.exe",0 → C:\App\app.exe. Ícones .ico e .dll não dizem qual é o programa
ExecutableFromIcon(icon) {
    path := ExpandPath(RegExReplace(Trim(icon), ",\s*-?\d+$"))
    return IsExePath(path) ? path : ""
}

; Executável da pasta de instalação que tem o nome do programa
MainExecutableIn(dir, programName, rules, inspect) {
    dir := RTrim(dir, "\"), best := "", bestScore := 0.4
    if (!IsFilePath(dir) || rules.IsShared(dir))
        return ""
    for file in ListFolder(dir).executables {
        score := NameSimilarity(FileStem(file.name), programName)
        if (score >= bestScore && IsLaunchable(dir "\" file.name, rules, inspect))
            best := dir "\" file.name, bestScore := score
    }
    return best
}

IsLaunchable(path, rules, inspect) {
    if (!IsFilePath(path) || !IsExePath(path) || rules.IsBlocked(path) || !FileExist(path))
        return false
    stem := FileStem(path)
    if (IsInstallerName(stem) || IsAuxiliaryName(stem))
        return false
    info := inspect(path)
    return info && info.isGui && !IsInstaller(stem, info)
}

; ================= App Paths =================
; Lista também auxiliares, por isso o resultado passa pelos mesmos filtros da varredura (ver KnownApps.ahk)
AppPathPrograms(keys, rules, inspect := InspectExecutable) {
    programs := []
    for key in keys
        loop reg key, "K" {
            try path := ExpandPath(RegRead(key "\" A_LoopRegName, , ""))
            catch
                continue
            if !IsLaunchable(path, rules, inspect)
                continue
            stem := FileStem(path), info := inspect(path)
            name := ChooseAppName(stem, [FileNameOf(ParentFolder(path))], info)
            programs.Push({name: name, target: path, alias: stem, product: info.product, modified: 0})
        }
    return programs
}
