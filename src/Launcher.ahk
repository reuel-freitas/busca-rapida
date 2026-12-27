; Abre um app do catálogo

LaunchApp(app, admin := false) {
    verb := admin ? "*RunAs " : ""
    try {
        switch app.kind {
            case "app":
                Run(verb 'explorer.exe "shell:AppsFolder\' app.target '"')
            case "uri":
                Run(app.target)                 ; quem abre é a Steam ou a Epic; "como administrador" não se aplica
            default:
                Run(verb '"' app.target '"', ParentFolder(app.target))      ; portáteis costumam procurar arquivos na própria pasta
        }
    } catch as e {
        MsgBox("Falha ao abrir " app.name "`n`n" e.Message, "Launcher", "Iconx")
    }
}
