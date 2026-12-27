; Lê o cabeçalho e as informações de versão de um .exe, sem executá-lo

; Devolve "" quando o arquivo não é um programa que este Windows consiga abrir
InspectExecutable(path) {
    header := ReadPeHeader(path)
    if !header
        return ""
    info := ReadVersionInfo(path)
    info.isGui := header.isGui
    info.packer := header.packer
    info.hasIcon := header.isGui && DllCall("shell32\ExtractIconExW", "wstr", path, "int", -1, "ptr", 0, "ptr", 0, "uint", 0, "uint") > 0
    return info
}

; ================= Formato PE =================
ReadPeHeader(path) {
    static DLL_FLAG := 0x2000, GUI_SUBSYSTEM := 2
    try
        file := FileOpen(path, "r")
    catch
        return ""

    dos := ReadBytes(file, 0, 64)
    if (dos.Size < 64 || NumGet(dos, 0, "ushort") != 0x5A4D)                ; "MZ"
        return ""
    start := NumGet(dos, 0x3C, "uint")
    pe := ReadBytes(file, start, 120)
    if (pe.Size < 120 || NumGet(pe, 0, "uint") != 0x4550)                   ; "PE"
        return ""
    if (NumGet(pe, 22, "ushort") & DLL_FLAG || !CanRunMachine(NumGet(pe, 4, "ushort")))
        return ""

    sections := ReadBytes(file, start + 24 + NumGet(pe, 20, "ushort"), NumGet(pe, 6, "ushort") * 40)
    return {isGui: NumGet(pe, 92, "ushort") = GUI_SUBSYSTEM, packer: DetectPacker(file, sections)}
}

ReadBytes(file, position, size) {
    bytes := Buffer(size, 0)
    file.Pos := position
    bytes.Size := file.RawRead(bytes, size)
    return bytes
}

CanRunMachine(machine) {
    static X86 := 0x14C, X64 := 0x8664, ARM64 := 0xAA64
        , isArm := EnvGet("PROCESSOR_IDENTIFIER") ~= "i)^ARM"
    return machine = X86 || (machine = X64 && A_Is64bitOS) || (machine = ARM64 && isArm)
}

; Instaladores levam o conteúdo colado depois da última seção (NSIS, 7-Zip) ou numa seção própria (WiX)
DetectPacker(file, sections) {
    overlay := 0
    loop sections.Size // 40 {
        entry := sections.Ptr + (A_Index - 1) * 40
        if (StrGet(entry, 8, "CP0") = ".wixburn")
            return "wix"
        overlay := Max(overlay, NumGet(entry, 16, "uint") + NumGet(entry, 20, "uint"))
    }
    mark := ReadBytes(file, overlay, 16)
    if (mark.Size < 16)
        return ""
    if (NumGet(mark, 4, "uint") = 0xDEADBEEF)
        return "nsis"
    return NumGet(mark, 0, "uint") = 0xAFBC7A37 || StrGet(mark, 11, "CP0") = ";!@Install@" ? "7zip" : ""
}

; ================= Informações de versão =================
ReadVersionInfo(path) {
    static FIELDS := Map("product", "ProductName", "description", "FileDescription", "comments", "Comments"
        , "internalName", "InternalName", "originalName", "OriginalFilename")
    info := {}
    for field in FIELDS
        info.%field% := ""

    size := DllCall("version\GetFileVersionInfoSizeW", "wstr", path, "ptr", 0, "uint")
    data := Buffer(size)
    if (!size || !DllCall("version\GetFileVersionInfoW", "wstr", path, "uint", 0, "uint", size, "ptr", data))
        return info

    language := "040904b0"
    if (DllCall("version\VerQueryValueW", "ptr", data, "wstr", "\VarFileInfo\Translation", "ptr*", &value := 0, "uint*", &length := 0) && length >= 4)
        language := Format("{:04x}{:04x}", NumGet(value, 0, "ushort"), NumGet(value, 2, "ushort"))
    for field, key in FIELDS
        if (DllCall("version\VerQueryValueW", "ptr", data, "wstr", "\StringFileInfo\" language "\" key, "ptr*", &value := 0, "uint*", &length := 0) && length)
            info.%field% := CollapseSpaces(StrGet(value))
    return info
}
