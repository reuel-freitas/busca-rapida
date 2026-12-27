; Jogos instalados pela Steam, lidos dos manifestos de cada biblioteca.
; Abrem por steam://rungameid/{appid}: quem escolhe o executável é a própria Steam.

SteamFolder() {
    for entry in [["HKCU\Software\Valve\Steam", "SteamPath"], ["HKLM\SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath"], ["HKLM\SOFTWARE\Valve\Steam", "InstallPath"]] {
        dir := StrReplace(RegRead(entry[1], entry[2], ""), "/", "\")
        if (dir != "" && DirExist(dir))
            return RTrim(dir, "\")
    }
    return ""
}

; iconOf(appid) → caminho do ícone, ou "" se não houver
SteamGames(steamDir, iconOf := SteamGameIcon) {
    games := []
    if (steamDir = "")
        return games
    for library in SteamLibraries(steamDir) {
        loop files library "\steamapps\appmanifest_*.acf" {
            game := ReadSteamManifest(A_LoopFileFullPath)
            if !game
                continue
            icon := iconOf(game.appId)
            games.Push({name: game.name, target: "steam://rungameid/" game.appId, icon: icon != "" ? icon : steamDir "\steam.exe"})
        }
    }
    return games
}

SteamLibraries(steamDir) {
    libraries := [steamDir], seen := TextMap()
    seen[steamDir] := true
    try
        text := FileRead(steamDir "\steamapps\libraryfolders.vdf", "UTF-8")
    catch
        return libraries
    ; Formato atual: "path" "D:\\SteamLibrary". Formato antigo: "1" "D:\\SteamLibrary"
    position := 1
    while (position := RegExMatch(text, 'i)"(?:path|\d+)"\s+"([a-z]:(?:\\.|[^"\\])*)"', &match, position)) {
        position += match.Len
        dir := RTrim(UnescapeVdf(match[1]), "\")
        if !seen.Has(dir)
            seen[dir] := true, libraries.Push(dir)
    }
    return libraries
}

; Devolve "" para o que ainda está baixando, foi removido ou não é jogo
ReadSteamManifest(path) {
    static FULLY_INSTALLED := 4
        , TOOLS := "i)^(steamworks common redistributables|steam linux runtime.*|proton( .*)?)$"
    try
        text := FileRead(path, "UTF-8")
    catch
        return ""
    appId := VdfValue(text, "appid"), name := VdfValue(text, "name")
    state := VdfValue(text, "StateFlags"), folder := VdfValue(text, "installdir")
    if (!(appId ~= "^\d+$") || !IsInteger(state) || name = "" || folder = "")
        return ""
    if (!(state & FULLY_INSTALLED) || name ~= TOOLS || !DirExist(ParentFolder(path) "\common\" folder))
        return ""
    return {appId: appId, name: CollapseSpaces(name)}
}

SteamGameIcon(appId) {
    icon := RegRead("HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App " appId, "DisplayIcon", "")
    return FileExist(icon) ? icon : ""
}

VdfValue(text, key) => RegExMatch(text, 'i)"' key '"\s+"((?:\\.|[^"\\])*)"', &match) ? UnescapeVdf(match[1]) : ""

UnescapeVdf(text) => RegExReplace(text, "\\(.)", "$1")
