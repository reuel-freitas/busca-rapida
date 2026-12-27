; Lista uma pasta: executáveis, subpastas e se há DLLs (sinal de que é a pasta de um programa).
; Usa a API direto porque a varredura passa por dezenas de milhares de pastas.
; Links e junções ficam de fora (evita laços e repetição), assim como arquivos que só existem na nuvem
; (abri-los forçaria o download).
ListFolder(dir) {
    static FOLDER := 0x10, REPARSE := 0x400, CLOUD_ONLY := 0x441000, LINK_TAG := 0x20000000
    listing := {executables: [], folders: [], hasDll: false}
    entry := Buffer(592)                                                    ; WIN32_FIND_DATAW
    handle := DllCall("FindFirstFileExW", "wstr", "\\?\" dir "\*", "int", 1, "ptr", entry, "int", 0, "ptr", 0, "uint", 2, "ptr")
    if (handle = -1)
        return listing
    loop {
        attributes := NumGet(entry, 0, "uint")
        isLink := (attributes & REPARSE) && (NumGet(entry, 36, "uint") & LINK_TAG)
        if (isLink || attributes & CLOUD_ONLY)
            continue
        name := StrGet(entry.Ptr + 44)
        if (attributes & FOLDER) {
            if (name != "." && name != "..")
                listing.folders.Push(name)
            continue
        }
        extension := SubStr(name, -4)
        if (extension = ".dll")
            listing.hasDll := true
        else if (extension = ".exe")
            listing.executables.Push({name: name, size: NumGet(entry, 28, "uint") << 32 | NumGet(entry, 32, "uint")
                , modified: NumGet(entry, 20, "int64")})
    } until !DllCall("FindNextFileW", "ptr", handle, "ptr", entry)
    DllCall("FindClose", "ptr", handle)
    return listing
}
