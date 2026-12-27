; Procura aplicativos portáteis e sem registro direto nos arquivos.
; Regra geral: na dúvida entre mostrar um auxiliar e escondê-lo, esconde.
class FileScanner {
    static MAX_DEPTH := 8

    ; inspect(caminho) → informações do executável (ver InspectExecutable); os testes passam um de mentira
    __New(rules, inspect := InspectExecutable) {
        this.rules := rules
        this.inspect := inspect
        this.found := []
    }

    ScanDrives(drives) {
        for drive in drives
            this.ScanSharedFolder(drive)
        for dir in this.rules.allowed
            this.ScanSharedFolder(dir)
        return this.found
    }

    ; Um lugar só: a pasta que mudou, um .exe solto ou um disco recém-conectado
    ScanPath(path) {
        if this.rules.IsBlocked(path)
            return this.found
        if this.rules.IsShared(path)
            this.ScanSharedFolder(path)
        else if InStr(FileExist(path), "D")
            this.ScanChangedFolder(path)
        else if IsExePath(path)
            for file in ListFolder(ParentFolder(path)).executables
                if (file.name = FileNameOf(path))
                    this.AddLooseFile(ParentFolder(path), file)
        return this.found
    }

    ; Dá o mesmo resultado da varredura completa: se uma pasta acima já é a de um programa, esta é parte dele
    ScanChangedFolder(dir) {
        unit := this.rules.UnitOf(dir), parent := dir, depth := 1
        while (parent != unit) {
            parent := ParentFolder(parent), depth += 1
            listing := ListFolder(parent)
            if this.IsWholeApp(this.ChooseApps(parent, unit, listing), listing)
                return
        }
        if (depth <= FileScanner.MAX_DEPTH)
            this.ScanAppFolder(dir, unit, depth)
    }

    ScanSharedFolder(dir) {
        listing := ListFolder(dir)
        for file in listing.executables
            this.AddLooseFile(dir, file)
        for name in listing.folders
            this.EnterFolder(dir "\" name)
    }

    EnterFolder(dir, unit := "", depth := 1) {
        if this.rules.IsBlockedFolder(dir)
            return
        if this.rules.IsShared(dir)
            this.ScanSharedFolder(dir)
        else
            this.ScanAppFolder(dir, unit != "" ? unit : dir, depth)
    }

    ; Executável solto em Downloads, na Área de Trabalho etc.: vale por si, sem depender dos vizinhos
    AddLooseFile(dir, file) {
        if this.rules.IsDataFolder(dir)
            return
        candidate := this.Evaluate(dir, file, [])
        if candidate
            this.found.Push(candidate.app)
    }

    ScanAppFolder(dir, unit, depth := 1) {
        listing := ListFolder(dir)
        apps := this.ChooseApps(dir, unit, listing)
        for candidate in apps
            this.found.Push(candidate.app)

        if (this.IsWholeApp(apps, listing) || depth >= FileScanner.MAX_DEPTH)
            return
        for name in listing.folders
            this.EnterFolder(dir "\" name, unit, depth + 1)
    }

    ; Achou o programa a que a pasta pertence: o que está nas subpastas é parte dele
    IsWholeApp(apps, listing) => apps.Length && (listing.hasDll || apps[1].isNamedAfterFolder)

    ; Com DLLs, a pasta é de um programa só: fica o principal.
    ; Sem DLLs, pode ser uma coleção de ferramentas: ficam todas, a menos que alguma tenha o nome da pasta
    ChooseApps(dir, unit, listing) {
        folders := this.AppFolderNames(dir, unit)
        candidates := [], main := "", named := []
        for file in listing.executables {
            candidate := this.Evaluate(dir, file, folders)
            if (!candidate || !this.BelongsTo(unit, dir, candidate))
                continue
            candidates.Push(candidate)
            if (!main || candidate.score > main.score)
                main := candidate
            if candidate.isNamedAfterFolder
                named.Push(candidate)
        }
        if (listing.hasDll && main)
            return [main]
        return named.Length ? named : candidates
    }

    ; Devolve "" para o que não é aplicativo. folders vazio = arquivo solto
    Evaluate(dir, file, folders) {
        path := dir "\" file.name, stem := FileStem(file.name)
        if (IsAuxiliaryName(stem) || IsInstallerName(stem))
            return ""
        info := (this.inspect)(path)
        if (!info || !info.isGui || IsAuxiliaryName(info.description) || IsInstaller(stem, info))
            return ""

        byFile := 0, byInfo := 0
        for folder in folders {
            byFile := Max(byFile, NameSimilarity(stem, folder))
            byInfo := Max(byInfo, NameSimilarity(info.product, folder), NameSimilarity(info.description, folder))
        }
        if folders.Length {
            isUninstallTool := stem ~= "i)uninstaller$"
            if ((!info.hasIcon && !byFile) || (isUninstallTool && byFile < 1))
                return ""
        }
        name := ChooseAppName(stem, folders, info)
        if !HasLetters(name)
            return ""
        return {
            app: {name: name, target: path, alias: stem, product: info.product, modified: file.modified},
            score: byFile * 4 + byInfo * 2 + info.hasIcon + Min(file.size / 2 ** 30, 0.9),
            isNamedAfterFolder: byFile >= 0.5
        }
    }

    ; Em pastas de dados, só vale o programa que tem o nome da própria pasta (Discord\...\Discord.exe)
    BelongsTo(unit, dir, candidate) {
        if !this.rules.IsDataFolder(ParentFolder(unit))
            return true
        stem := candidate.app.alias, unitName := FileNameOf(unit)
        if (NameSimilarity(stem, unitName) || NameKey(candidate.app.product) = NameKey(unitName))
            return true
        while (dir != unit) {
            if (NameKey(FileNameOf(dir)) = NameKey(stem))
                return true
            dir := ParentFolder(dir)
        }
        return false
    }

    ; Nomes de pasta que podem identificar o app, da mais próxima até a unidade
    AppFolderNames(dir, unit) {
        names := []
        loop {
            if !IsGenericFolder(FileNameOf(dir))
                names.Push(FileNameOf(dir))
            if (dir = unit)
                return names.Length ? names : [FileNameOf(unit)]
            dir := ParentFolder(dir)
        }
    }
}
