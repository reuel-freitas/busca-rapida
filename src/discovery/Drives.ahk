; Discos locais e pendrives conectados: ["C:", "D:"]. Discos de rede ficam de fora
LocalDrives(kinds := ["FIXED", "REMOVABLE"]) {
    drives := []
    for kind in kinds
        loop parse DriveGetList(kind)
            if (DriveGetStatus(A_LoopField ":\") = "Ready")
                drives.Push(A_LoopField ":")
    return drives
}

; Pendrive, cartão ou HD externo. O Windows chama HD externo de "fixo", por isso a pergunta vai ao próprio disco
IsExternalDrive(drive) {
    static STORAGE_QUERY_PROPERTY := 0x2D1400, BUS_TYPE := 28, EXTERNAL_BUSES := Map(4, "FireWire", 7, "USB", 12, "SD", 13, "MMC")
    if (DriveGetType(drive "\") != "Fixed")
        return true
    handle := DllCall("CreateFileW", "wstr", "\\.\" drive, "uint", 0, "uint", 3, "ptr", 0, "uint", 3, "uint", 0, "ptr", 0, "ptr")
    if (handle = -1)
        return false
    query := Buffer(12, 0), descriptor := Buffer(40, 0)
    DllCall("DeviceIoControl", "ptr", handle, "uint", STORAGE_QUERY_PROPERTY, "ptr", query, "uint", query.Size
        , "ptr", descriptor, "uint", descriptor.Size, "uint*", 0, "ptr", 0)
    DllCall("CloseHandle", "ptr", handle)
    return EXTERNAL_BUSES.Has(NumGet(descriptor, BUS_TYPE, "uint"))
}
