; Arquivo com os achados do indexador, uma linha por item, colunas separadas por tabulação:
;   app   nome  destino  ícone    apelido              → o que a busca mostra
;   scan  nome  destino  apelido  produto  modificado  → tudo que a varredura achou, mesmo repetido;
;                                                        é a base para atualizar só o que mudou
class IndexStore {
    static HEADER := "busca-rapida-index 1"

    __New(path) {
        this.path := path
    }

    ; Arquivo ausente, de outra versão ou com linhas estragadas nunca derruba o app: vale o que der para ler
    Load() {
        content := {apps: [], scanned: []}
        try
            text := FileRead(this.path, "UTF-8")
        catch
            return content
        loop parse text, "`n", "`r" {
            if (A_Index = 1) {
                if (A_LoopField != IndexStore.HEADER)
                    return content
                continue
            }
            column := StrSplit(A_LoopField, "`t")
            if (column.Length = 5 && column[1] = "app" && column[2] != "" && column[3] != "")
                content.apps.Push({name: column[2], target: column[3], icon: column[4], alias: column[5]})
            else if (column.Length = 6 && column[1] = "scan" && IsInteger(column[6]))
                content.scanned.Push({name: column[2], target: column[3], alias: column[4], product: column[5], modified: Integer(column[6])})
        }
        return content
    }

    ; Grava ao lado e troca de uma vez: quem estiver lendo nunca vê um arquivo pela metade
    Save(apps, scanned) {
        text := IndexStore.HEADER "`n"
        for app in apps
            text .= this.Line("app", app.name, app.target, app.HasOwnProp("icon") ? app.icon : "", app.HasOwnProp("alias") ? app.alias : "")
        for app in scanned
            text .= this.Line("scan", app.name, app.target, app.alias, app.product, app.modified)
        draft := this.path ".tmp"
        file := FileOpen(draft, "w", "UTF-8-RAW")
        file.Write(text)
        file.Close()
        loop {
            try {
                FileMove(draft, this.path, true)
                return
            } catch {
                if (A_Index = 20)               ; alguém está com o índice aberto há 2 segundos
                    throw Error("Não foi possível gravar " this.path ": " OSError(A_LastError).Message)
                Sleep(100)
            }
        }
    }

    Line(columns*) {
        line := ""
        for value in columns
            line .= (A_Index > 1 ? "`t" : "") RegExReplace(value, "[\x00-\x1F]", " ")
        return line "`n"
    }
}
