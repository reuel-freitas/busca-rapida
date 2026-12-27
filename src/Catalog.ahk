; A lista de apps em que a busca procura

class Catalog {
    static apps := []        ; {name, target, kind, icon, iconPath, alias, isIndexed}. kind: "app" (menu Iniciar), "file" ou "uri"

    static Reload() {
        list := []
        seen := Map()
        seen.CaseSense := false
        add(app) {
            if seen.Has(app.name)
                return
            seen[app.name] := true
            list.Push(app)
        }

        for item in StartMenuApps()
            if !seen.Has(item.name)
                add({name: item.name, target: item.id, kind: "app", icon: Icons.IndexOf(item.id, "app")})

        ; Pastas extras (ver Config.ahk)
        for dir in EXTRA_DIRS {
            if !DirExist(dir)
                continue
            loop files dir "\*.*", "R" {
                if !InStr("," EXTRA_EXT ",", "," A_LoopFileExt ",")
                    continue
                SplitPath(A_LoopFileName, , , , &base)
                if !seen.Has(base)
                    add({name: base, target: A_LoopFileFullPath, kind: "file", icon: Icons.IndexOf(A_LoopFileFullPath, "file")})
            }
        }

        ; Achados do indexador: jogos, programas instalados sem atalho e portáteis.
        ; O ícone fica para quando o app aparecer na lista: são muitos arquivos para abrir de uma vez
        for item in IndexStore(INDEX_FILE).Load().apps
            add({name: item.name, target: item.target, kind: IsFilePath(item.target) ? "file" : "uri", icon: ""
                , iconPath: item.icon != "" ? item.icon : item.target, alias: item.alias, isIndexed: true})
        this.apps := list
    }

    ; Um arquivo apagado depois da última indexação não pode aparecer na busca. As pastas extras ficam fora
    ; da conferência: podem estar num servidor fora do ar, e a espera travaria a digitação
    static IsAvailable(app) => app.kind != "file" || !app.HasOwnProp("isIndexed") || FileExist(app.target) != ""
}
