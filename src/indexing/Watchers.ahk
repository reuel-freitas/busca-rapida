; Avisos do Windows sobre mudanças no disco e no registro. São consultados por um timer (Poll) e nunca
; bloqueiam: entre uma consulta e outra, o próprio Windows acumula os avisos.

class FolderWatcher {
    static FILES := 1, FOLDERS := 2                     ; o que observar (nomes de arquivos ou de pastas)
    static ADDED := 1, REMOVED := 2, RENAMED_FROM := 4, RENAMED_TO := 5

    __New(root, kind) {
        static LIST_DIRECTORY := 1, SHARE_ALL := 7, OPEN_EXISTING := 3, BACKUP_SEMANTICS_OVERLAPPED := 0x42000000
        this.root := RTrim(root, "\")
        this.kind := kind
        this.buffer := Buffer(256 * 1024)
        this.overlapped := Buffer(8 + 3 * A_PtrSize, 0)
        this.signal := DllCall("CreateEventW", "ptr", 0, "int", true, "int", false, "ptr", 0, "ptr")
        this.handle := DllCall("CreateFileW", "wstr", this.root "\", "uint", LIST_DIRECTORY, "uint", SHARE_ALL, "ptr", 0
            , "uint", OPEN_EXISTING, "uint", BACKUP_SEMANTICS_OVERLAPPED, "ptr", 0, "ptr")
        if (this.handle = -1)
            throw OSError()
        this.Listen()
    }

    Listen() {
        NumPut("ptr", this.signal, this.overlapped, 8 + 2 * A_PtrSize)
        if !DllCall("ReadDirectoryChangesW", "ptr", this.handle, "ptr", this.buffer, "uint", this.buffer.Size, "int", true
            , "uint", this.kind, "ptr", 0, "ptr", this.overlapped, "ptr", 0)
            throw OSError()
    }

    ; {changes: [{action, path}], isIncomplete}. isIncomplete: foram tantas mudanças que o Windows descartou a lista
    Poll() {
        result := {changes: [], isIncomplete: false}
        if (DllCall("WaitForSingleObject", "ptr", this.signal, "uint", 0) != 0)
            return result
        if !DllCall("GetOverlappedResult", "ptr", this.handle, "ptr", this.overlapped, "uint*", &size := 0, "int", false)
            throw OSError()
        result.isIncomplete := size = 0
        entry := this.buffer.Ptr
        while size {
            path := this.root "\" StrGet(entry + 12, NumGet(entry, 8, "uint") // 2)
            result.changes.Push({action: NumGet(entry, 4, "uint"), path: path})
            next := NumGet(entry, 0, "uint")
            if !next
                break
            entry += next
        }
        this.Listen()
        return result
    }

    __Delete() {
        if (this.HasOwnProp("handle") && this.handle != -1) {
            ; O Windows ainda pode escrever em buffer; espera o cancelamento antes de liberar a memória
            if DllCall("CancelIoEx", "ptr", this.handle, "ptr", this.overlapped)
                DllCall("GetOverlappedResult", "ptr", this.handle, "ptr", this.overlapped, "uint*", 0, "int", true)
            DllCall("CloseHandle", "ptr", this.handle)
        }
        DllCall("CloseHandle", "ptr", this.signal)
    }
}

class RegistryWatcher {
    ; key: "HKLM\SOFTWARE\..." ou "HKCU\Software\..."
    __New(key) {
        static ROOTS := Map("HKCU", 0x80000001, "HKLM", 0x80000002), NOTIFY_64BIT := 0x110
        root := ROOTS[SubStr(key, 1, 4)]
        this.key := 0
        if DllCall("advapi32\RegOpenKeyExW", "ptr", root, "wstr", SubStr(key, 6), "uint", 0, "uint", NOTIFY_64BIT, "ptr*", &handle := 0) != 0
            throw OSError("Chave não encontrada: " key)
        this.key := handle
        this.signal := DllCall("CreateEventW", "ptr", 0, "int", false, "int", false, "ptr", 0, "ptr")
        this.Listen()
    }

    Listen() {
        static NAMES_AND_VALUES := 0x5
        DllCall("advapi32\RegNotifyChangeKeyValue", "ptr", this.key, "int", true, "uint", NAMES_AND_VALUES, "ptr", this.signal, "int", true)
    }

    ; true se algo mudou desde a última consulta
    Poll() {
        if (DllCall("WaitForSingleObject", "ptr", this.signal, "uint", 0) != 0)
            return false
        this.Listen()
        return true
    }

    __Delete() {
        if !this.key
            return
        DllCall("advapi32\RegCloseKey", "ptr", this.key)
        DllCall("CloseHandle", "ptr", this.signal)
    }
}
