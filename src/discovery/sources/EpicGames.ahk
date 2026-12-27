; Jogos instalados pela Epic Games, lidos dos manifestos (.item) do launcher

EpicManifestFolder() {
    data := RegRead("HKLM\SOFTWARE\WOW6432Node\Epic Games\EpicGamesLauncher", "AppDataPath", "")
    return (data != "" ? RTrim(data, "\") : A_AppDataCommon "\Epic\EpicGamesLauncher\Data") "\Manifests"
}

EpicGames(manifestDir) {
    games := []
    loop files manifestDir "\*.item" {
        game := ReadEpicManifest(A_LoopFileFullPath)
        if game
            games.Push(game)
    }
    return games
}

; Devolve "" para instalação incompleta, conteúdo adicional (DLC) ou executável que sumiu
ReadEpicManifest(path) {
    try
        text := FileRead(path, "UTF-8")
    catch
        return ""
    name := JsonText(text, "DisplayName"), appName := JsonText(text, "AppName")
    mainApp := JsonText(text, "MainGameAppName")
    folder := RTrim(StrReplace(JsonText(text, "InstallLocation"), "/", "\"), "\")
    executable := StrReplace(JsonText(text, "LaunchExecutable"), "/", "\")
    if (name = "" || appName = "" || folder = "" || executable = "")
        return ""
    if (text ~= 'i)"bIsIncompleteInstall"\s*:\s*true' || (mainApp != "" && mainApp != appName) || !FileExist(folder "\" executable))
        return ""
    ; Manifestos antigos só têm o AppName, e o launcher ainda o aceita sozinho
    namespace := JsonText(text, "CatalogNamespace"), item := JsonText(text, "CatalogItemId")
    id := namespace != "" && item != "" ? namespace "%3A" item "%3A" appName : appName
    if !(id ~= "^[\w.%-]+$")
        return ""
    return {name: CollapseSpaces(name), target: "com.epicgames.launcher://apps/" id "?action=launch&silent=true"
        , icon: folder "\" executable, folder: folder}
}

; Valor de texto de um campo de primeiro nível. Os manifestos são simples; não vale um leitor de JSON completo
JsonText(text, key) {
    if !RegExMatch(text, '"' key '"\s*:\s*"((?:\\.|[^"\\])*)"', &match)
        return ""
    raw := match[1], value := "", position := 1
    while (found := RegExMatch(raw, "\\(?:u([0-9a-fA-F]{4})|(.))", &escape, position)) {
        value .= SubStr(raw, position, found - position) (escape[1] != "" ? Chr("0x" escape[1]) : escape[2])
        position := found + escape.Len
    }
    return value SubStr(raw, position)
}
