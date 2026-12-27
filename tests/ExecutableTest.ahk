class ExecutableTest {
    static Distingue_programa_com_janela_de_console_e_DLL(ws) {
        AssertTrue(InspectExecutable(WritePe(ws.Path("janela.exe"))).isGui)
        AssertTrue(!InspectExecutable(WritePe(ws.Path("console.exe"), {subsystem: 3})).isGui)
        AssertEqual(InspectExecutable(WritePe(ws.Path("dll.exe"), {flags: 0x2022})), "")
    }

    static Recusa_arquivo_inválido_sem_dar_erro(ws) {
        AssertEqual(InspectExecutable(ws.Path("nao-existe.exe")), "")
        AssertEqual(InspectExecutable(ws.Write("vazio.exe", "")), "")
        AssertEqual(InspectExecutable(ws.Write("texto.exe", "Isto não é um programa: só tem a extensão. Isto não é um programa.")), "")
        AssertEqual(InspectExecutable(WritePe(ws.Path("cortado.exe"), {size: 0x90})), "")
        AssertEqual(InspectExecutable(WritePe(ws.Path("itanium.exe"), {machine: 0x200})), "")
    }

    static Reconhece_a_assinatura_dos_instaladores(ws) {
        nsis := Buffer(28, 0)
        NumPut("uint", 0xDEADBEEF, nsis, 4), StrPut("NullsoftInst", nsis.Ptr + 8, 12, "CP0")
        sevenZip := Buffer(32, 0)
        NumPut("uint", 0xAFBC7A37, sevenZip)
        AssertEqual(InspectExecutable(WritePe(ws.Path("a.exe"), {overlay: nsis})).packer, "nsis")
        AssertEqual(InspectExecutable(WritePe(ws.Path("b.exe"), {overlay: sevenZip})).packer, "7zip")
        AssertEqual(InspectExecutable(WritePe(ws.Path("c.exe"), {section: ".wixburn"})).packer, "wix")
        AssertEqual(InspectExecutable(WritePe(ws.Path("d.exe"))).packer, "")
    }

    static Lê_nome_e_ícone_de_programas_reais(ws) {
        info := InspectExecutable(A_AhkPath)
        AssertEqual(info.product, "AutoHotkey")
        AssertTrue(info.isGui && info.hasIcon)
        AssertTrue(!InspectExecutable(A_WinDir "\System32\cmd.exe").isGui)
    }
}

; Grava o menor cabeçalho PE que o Windows reconheceria
WritePe(path, fields := "") {
    pe := {machine: 0x8664, flags: 0x22, subsystem: 2, section: ".text", size: 1024, overlay: ""}
    if fields
        for name, value in fields.OwnProps()
            pe.%name% := value
    bytes := Buffer(1024, 0)
    NumPut("ushort", 0x5A4D, bytes, 0), NumPut("uint", 0x80, bytes, 0x3C)       ; "MZ" e onde começa o cabeçalho PE
    NumPut("uint", 0x4550, bytes, 0x80), NumPut("ushort", pe.machine, bytes, 0x84)
    NumPut("ushort", 1, bytes, 0x86)                                            ; uma seção
    NumPut("ushort", 240, bytes, 0x94), NumPut("ushort", pe.flags, bytes, 0x96)
    NumPut("ushort", pe.subsystem, bytes, 0x98 + 68)
    section := 0x98 + 240
    StrPut(pe.section, bytes.Ptr + section, 8, "CP0")
    NumPut("uint", 512, bytes, section + 16), NumPut("uint", 512, bytes, section + 20)
    file := FileOpen(path, "w")
    file.RawWrite(bytes, pe.size)
    if pe.overlay
        file.RawWrite(pe.overlay)
    file.Close()
    return path
}
