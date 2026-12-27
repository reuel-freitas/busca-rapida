; Funções pequenas de caminho e texto usadas pelas fontes de aplicativos

ParentFolder(path) => (p := InStr(path, "\", , -1)) ? SubStr(path, 1, p - 1) : ""

FileNameOf(path) => SubStr(path, InStr(path, "\", , -1) + 1)

FileStem(path) => RegExReplace(FileNameOf(path), "\.[^.]*$")

IsExePath(path) => SubStr(path, -4) = ".exe"

; Caminho de disco ("C:\..."), e não um endereço como steam://
IsFilePath(target) => target ~= "i)^[a-z]:\\"

StartsWith(text, prefix) => SubStr(text, 1, StrLen(prefix)) = prefix

; Map que ignora maiúsculas e minúsculas, como o Windows faz com caminhos
TextMap() {
    entries := Map()
    entries.CaseSense := "Off"
    return entries
}

; Junta listas numa só
Concat(lists*) {
    joined := []
    for list in lists
        for value in list
            joined.Push(value)
    return joined
}

; Tira aspas e resolve %VARIÁVEIS%, como aparecem no registro
ExpandPath(text) {
    text := Trim(text, " `t`"")
    if !InStr(text, "%")
        return text
    size := DllCall("ExpandEnvironmentStringsW", "wstr", text, "ptr", 0, "uint", 0, "uint")
    expanded := Buffer(size * 2)
    DllCall("ExpandEnvironmentStringsW", "wstr", text, "ptr", expanded, "uint", size, "uint")
    return StrGet(expanded)
}

; Pasta conhecida do Windows, mesmo quando foi movida para outro disco ou para o OneDrive
KnownFolder(id) {
    guid := Buffer(16)
    DllCall("ole32\CLSIDFromString", "wstr", id, "ptr", guid)
    if DllCall("shell32\SHGetKnownFolderPath", "ptr", guid, "uint", 0, "ptr", 0, "ptr*", &text := 0) != 0
        return ""
    path := StrGet(text)
    DllCall("ole32\CoTaskMemFree", "ptr", text)
    return path
}
