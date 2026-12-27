; Ícones dos apps, tirados da lista de ícones do sistema (48px, reduzidos ao desenhar)

class Icons {
    static imageList := 0, indexes := Map(), handles := Map()

    static Init() {
        iid := Buffer(16)
        DllCall("ole32\CLSIDFromString", "wstr", "{46EB5926-582E-4017-9FDF-E8998DAA0950}", "ptr", iid)     ; IImageList
        DllCall("shell32\SHGetImageList", "int", 2, "ptr", iid, "ptr*", &list := 0)
        this.imageList := list
    }

    ; Posição do ícone na lista do sistema. kind "app" é um item do menu Iniciar; o resto é um arquivo
    static IndexOf(target, kind) {
        key := kind ":" target
        if this.indexes.Has(key)
            return this.indexes[key]
        info := Buffer(A_PtrSize + 688, 0)          ; SHFILEINFOW
        index := 0
        if (kind = "app") {
            if DllCall("shell32\SHParseDisplayName", "wstr", "shell:AppsFolder\" target, "ptr", 0, "ptr*", &pidl := 0, "uint", 0, "ptr", 0) = 0 {
                if DllCall("shell32\SHGetFileInfoW", "ptr", pidl, "uint", 0, "ptr", info, "uint", info.Size, "uint", 0x4008)  ; SYSICONINDEX|PIDL
                    index := NumGet(info, A_PtrSize, "int")
                DllCall("ole32\CoTaskMemFree", "ptr", pidl)
            }
        } else if DllCall("shell32\SHGetFileInfoW", "wstr", target, "uint", 0, "ptr", info, "uint", info.Size, "uint", 0x4000) {
            index := NumGet(info, A_PtrSize, "int")
        }
        return this.indexes[key] := index
    }

    static HandleOf(index) {
        if !this.handles.Has(index)
            this.handles[index] := DllCall("comctl32\ImageList_GetIcon", "ptr", this.imageList, "int", index, "uint", 0, "ptr")
        return this.handles[index]
    }
}
