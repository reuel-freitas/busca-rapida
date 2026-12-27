; Monta o índice: consulta as fontes, varre os arquivos e grava o que o menu Iniciar não mostra

class Indexer {
    ; sources: {menu, programs, appPaths}. menu e appPaths são funções que devolvem listas;
    ; programs é uma lista de {name, find}, na ordem de preferência
    __New(store, rules, sources, log, inspect := InspectExecutable) {
        this.store := store
        this.rules := rules
        this.sources := sources
        this.log := log
        this.inspect := inspect
    }

    ; Varredura completa. Antes dela já publica o que as fontes rápidas acharam
    RebuildAll(drives, beforeScan := "") {
        this.Collect()
        this.scanned := this.StillPresent(this.store.Load().scanned)
        this.Publish()
        if beforeScan
            beforeScan()
        this.scanned := FileScanner(this.rules, this.inspect).ScanDrives(drives)
        this.Publish()
    }

    ; Varre de novo só os caminhos que mudaram e mantém o resto
    Refresh(paths) {
        this.Collect()
        this.scanned := this.StillPresent(this.store.Load().scanned)
        for path in paths {
            untouched := []
            for app in this.scanned
                if (app.target != path && !StartsWith(app.target, path "\"))
                    untouched.Push(app)
            this.scanned := Concat(untouched, FileScanner(this.rules, this.inspect).ScanPath(path))
        }
        this.Publish()
    }

    Collect() {
        this.menu := (this.sources.menu)()
        if !this.menu.Length                    ; sem ele, tudo pareceria novo e a busca ficaria cheia de repetidos
            throw Error("Não foi possível ler o menu Iniciar")
        this.log.Add("menu Iniciar: " this.menu.Length)
        this.programs := []
        for source in this.sources.programs
            this.programs := Concat(this.programs, this.Try(source.name, source.find))
        this.appPaths := this.Try("App Paths", this.sources.appPaths)
    }

    ; Uma fonte com defeito não impede as outras
    Try(name, find) {
        try
            apps := find()
        catch as e {
            this.log.Add("ERRO em " name ": " e.Message)
            return []
        }
        this.log.Add(name ": " apps.Length)
        return apps
    }

    Publish() {
        apps := SelectNewApps(this.menu, this.programs, Concat(this.appPaths, this.scanned), this.rules, this.inspect)
        this.store.Save(apps, this.scanned)
        this.log.Add("varredura: " this.scanned.Length " | novos na busca: " apps.Length)
    }

    StillPresent(apps) {
        present := []
        for app in apps
            if FileExist(app.target)
                present.Push(app)
        return present
    }
}

; Resumo da última execução, para entender o que aconteceu quando algo não aparece na busca
class IndexLog {
    __New(path) {
        this.path := path
        this.started := A_TickCount
        this.text := FormatTime(, "yyyy-MM-dd HH:mm:ss") "`n"
    }

    Add(message) {
        this.text .= Format("{:6.1f}s  {}`n", (A_TickCount - this.started) / 1000, message)
        try {
            file := FileOpen(this.path, "w", "UTF-8")
            file.Write(this.text)
            file.Close()
        }
    }
}
