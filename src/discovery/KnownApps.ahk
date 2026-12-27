; Junta as fontes sem repetir o mesmo app nem mostrar os auxiliares de um app já conhecido

; menu: itens do menu Iniciar (já aparecem na busca)
; programs: Steam, Epic e programas instalados, que têm nome próprio
; findings: App Paths e varredura, onde podem vir auxiliares
; Devolve só o que acrescenta algo novo
SelectNewApps(menu, programs, findings, rules, inspect := InspectExecutable) {
    known := KnownApps(rules, inspect)
    for app in menu
        known.Add(app)
    selected := []
    for app in programs {
        if known.HasTarget(app.target)
            continue
        if known.HasName(app.name) {
            if !known.IsAnotherVersion(app)
                continue
            app.name := app.fullName        ; "Unity 2022.3" ao lado de "Unity 6000.5"
        }
        known.Add(app)
        selected.Push(app)
    }
    for app in BestCopiesFirst(findings) {
        if (known.HasTarget(app.target) || known.HasName(app.name) || known.IsPartOfKnownApp(app))
            continue
        known.AddName(app)
        selected.Push(app)
    }
    return selected
}

; Entre cópias do mesmo programa, a mais recente (app-1.29.3 antes de app-1.28.1).
; Saída de compilação só quando não há outra: a cópia instalada é a que a pessoa usa
BestCopiesFirst(apps) {
    static BUILD_OUTPUT := "i)\\(dist|build|out|target|debug|release|win-unpacked)\\"
    lines := ""
    for index, app in apps
        lines .= (app.target ~= BUILD_OUTPUT ? 0 : app.modified) "`t" index "`n"
    sorted := []
    loop parse Sort(RTrim(lines, "`n"), "N R"), "`n"
        if (A_LoopField != "")
            sorted.Push(apps[Integer(StrSplit(A_LoopField, "`t")[2])])
    return sorted
}

class KnownApps {
    __New(rules, inspect) {
        this.rules := rules
        this.inspect := inspect
        this.names := TextMap()         ; chave do nome → versões conhecidas ("" se o nome não diz a versão)
        this.targets := TextMap()
        this.products := TextMap()      ; unidade|produto
        this.folders := []              ; pastas que pertencem inteiras a um app conhecido
    }

    AddName(app) {
        key := NameKey(app.name)
        if !this.names.Has(key)
            this.names[key] := []
        this.names[key].Push(VersionIn(app.HasOwnProp("fullName") ? app.fullName : app.name))
        if (app.target != "")
            this.targets[app.target] := true
    }

    ; Guarda também a pasta e o produto, para reconhecer os auxiliares do app
    Add(app) {
        this.AddName(app)
        if app.HasOwnProp("folder")
            this.folders.Push(app.folder)
        if (!IsFilePath(app.target) || this.rules.IsBlocked(app.target))
            return
        folder := this.OwnFolder(app)
        if (folder != "")
            this.folders.Push(folder)
        if (IsExePath(app.target) && (info := (this.inspect)(app.target)) && info.product != "")
            this.products[this.ProductKey(app.target, info.product)] := true
    }

    HasName(name) => this.names.Has(NameKey(name))

    ; Mesmo nome, mas outra versão instalada ao lado. Se algum dos nomes não diz a versão, vale como o mesmo app
    IsAnotherVersion(app) {
        version := app.HasOwnProp("fullName") ? VersionIn(app.fullName) : ""
        for known in this.names[NameKey(app.name)]
            if (version = "" || known = "" || StartsWith(known, version) || StartsWith(version, known))
                return false
        return true
    }

    HasTarget(target) => this.targets.Has(target)

    ; Está na pasta de um app conhecido ou é do mesmo produto. Launchers que guardam jogos na própria
    ; pasta (GOG Galaxy\Games, Ubisoft Game Launcher\games) não escondem os jogos
    IsPartOfKnownApp(app) {
        for folder in this.folders
            if (StartsWith(app.target, folder "\") && !(SubStr(app.target, StrLen(folder) + 1) ~= "i)^\\(games|jogos)\\"))
                return true
        return app.product != "" && this.products.Has(this.ProductKey(app.target, app.product))
    }

    ProductKey(target, product) => this.rules.UnitOf(target) "|" NameKey(product)

    ; A pasta que é só deste app, ou "" quando ele divide a pasta com outros programas (C:\Ferramentas\rufus.exe)
    OwnFolder(app) {
        target := app.target, stem := FileStem(target)
        unit := this.rules.UnitOf(target), folder := ParentFolder(target)
        if (unit = target)
            return ""
        hasDll := FileExist(folder "\*.dll") != ""
        while (folder != unit && IsGenericFolder(FileNameOf(folder)))
            folder := ParentFolder(folder)
        own := folder
        while (folder != unit) {
            folder := ParentFolder(folder)
            if (NameKey(FileNameOf(folder)) = NameKey(stem) || NameKey(FileNameOf(folder)) = NameKey(app.name))
                own := folder
        }
        isNamedAfterApp := NameSimilarity(FileNameOf(own), stem) || NameSimilarity(FileNameOf(own), app.name)
        return hasDll || isNamedAfterApp ? own : ""
    }
}
