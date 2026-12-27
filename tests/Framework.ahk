; O mínimo para escrever testes. Cada conjunto é uma classe e cada método estático dela é um teste: o nome do
; método diz o que se espera, e o parâmetro (TestWorkspace) é uma pasta vazia, apagada no fim.

class Tests {
    static total := 0, failures := 0

    static Run(suites*) {
        for suite in suites
            for name in suite.OwnProps()
                if (HasMethod(suite, name) && SubStr(name, 1, 2) != "__")
                    this.RunOne(suite, name)
        Print("`n" this.total - this.failures " de " this.total " testes passaram")
        ExitApp(this.failures ? 1 : 0)
    }

    static RunOne(suite, name) {
        this.total += 1
        title := RegExReplace(suite.Prototype.__Class, "Test$") ": " StrReplace(name, "_", " ")
        workspace := TestWorkspace(this.total)
        try {
            suite.%name%(workspace)
            Print("ok      " title)
        } catch as e {
            this.failures += 1
            Print("FALHOU  " title "`n        " e.Message "`n        " FileNameOf(e.File) ":" e.Line)
        } finally {
            workspace.Delete()
        }
    }
}

Print(text) => FileAppend(text "`n", "*", "UTF-8-RAW")

; ================= Conferências =================
AssertEqual(actual, expected) {
    if (actual !== expected)
        throw Error(Format("esperado «{}», veio «{}»", expected, actual), -1)
}

AssertTrue(condition, detail := "a condição é falsa") {
    if !condition
        throw Error(detail, -1)
}

AssertThrows(action) {
    try
        action()
    catch
        return
    throw Error("devia ter dado erro", -1)
}

; Confere um classificador com vários exemplos: check(exemplo) tem de dar expected
AssertAll(examples, check, expected) {
    for example in examples
        if (!!check(example) != expected)
            throw Error("classificado errado: " example, -1)
}

; Compara os nomes de uma lista de apps, em qualquer ordem
AssertNames(apps, expected*) {
    actual := []
    for app in apps
        actual.Push(app.name)
    if (SortedText(actual) !== SortedText(expected))
        throw Error(Format("esperado «{}», veio «{}»", SortedText(expected), SortedText(actual)), -1)
}

SortedText(values) {
    text := ""
    for value in values
        text .= value "`n"
    return StrReplace(Sort(RTrim(text, "`n")), "`n", ", ")
}

; ================= Pasta e chave de registro de cada teste =================
class TestWorkspace {
    __New(id) {
        this.appFolder := A_Temp "\busca-rapida-testes-" ProcessExist() "-" id
        this.root := this.appFolder "\disco"        ; o que os testes varrem; os arquivos do app ficam em appFolder
        this.registryKey := "HKCU\Software\BuscaRapidaTestes-" ProcessExist() "-" id
        DirCreate(this.root)
    }

    Path(relative) => this.root "\" relative

    Folder(relative) {
        DirCreate(this.Path(relative))
        return this.Path(relative)
    }

    Write(relative, text) {
        path := this.Path(relative)
        DirCreate(ParentFolder(path))
        file := FileOpen(path, "w", "UTF-8-RAW")
        file.Write(text)
        file.Close()
        return path
    }

    ; Executável de mentira: o texto do arquivo é o que FakeInspect vai devolver
    Exe(relative, fields := "") {
        text := "exe"
        if fields
            for name, value in fields.OwnProps()
                text .= "`n" name "=" value
        return this.Write(relative, text)
    }

    ; Grava valores numa subchave e devolve a chave-mãe, que é o que as fontes do registro recebem
    Registry(subkey, values) {
        RegCreateKey(this.registryKey "\" subkey)
        for name, value in values
            RegWrite(value, IsInteger(value) ? "REG_DWORD" : "REG_SZ", this.registryKey "\" subkey, name)
        return this.registryKey
    }

    ; Regras em que a pasta do teste faz o papel do disco
    Rules() {
        rules := FolderRules()
        rules.Allow(this.root)
        return rules
    }

    Delete() {
        try DirDelete(this.appFolder, true)
        try RegDeleteKey(this.registryKey)
    }
}

; ================= Executáveis de mentira =================
; Sem campos, é um programa comum: com janela, com ícone e sem informações de versão
ProgramInfo(fields := "") {
    info := {isGui: true, hasIcon: true, packer: "", product: "", description: "", comments: "", internalName: "", originalName: ""}
    if fields
        for name, value in fields.OwnProps()
            info.%name% := value
    return info
}

FakeInspect(path) {
    lines := StrSplit(FileRead(path, "UTF-8"), "`n", "`r")
    if (lines.RemoveAt(1) != "exe")
        return ""
    info := ProgramInfo()
    for line in lines {
        field := StrSplit(line, "=", , 2)
        info.%field[1]% := IsInteger(field[2]) ? Integer(field[2]) : field[2]
    }
    return info
}
