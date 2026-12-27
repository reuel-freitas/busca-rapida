; O Windows anota aqui cada app da Microsoft Store que instala. Só serve de aviso: quem lista os apps é StartMenuApps
STORE_PACKAGES_KEY := "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\Repository\Packages"

; Tudo que aparece em "Todos os apps" do menu Iniciar (Win32 + Store): a fonte principal.
; withPaths também descobre para onde cada item aponta (só o indexador precisa disso)
StartMenuApps(withPaths := false) {
    apps := []
    try {
        folder := ComObject("Shell.Application").NameSpace("shell:::{4234d49b-0245-4df3-b780-3893943456e1}")
        for item in folder.Items() {
            app := {name: item.Name, id: item.Path, target: ""}
            if (app.name = "" || IsUninstallEntry(app.name, app.id))
                continue
            if withPaths
                try app.target := item.ExtendedProperty("System.Link.TargetParsingPath")
            apps.Push(app)
        }
    }
    return apps
}

IsUninstallEntry(name, id) => name ~= "i)^(uninstall|desinstalar)(?![a-z])" || id ~= "i)\\unins[^\\]*\.exe$"
