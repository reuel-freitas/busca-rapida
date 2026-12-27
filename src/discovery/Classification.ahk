; Decide o que NÃO é aplicativo: instaladores, desinstaladores, atualizadores e auxiliares

; info vem de InspectExecutable
IsInstaller(stem, info) {
    static DETAILS := "i)(?<![a-z])(setup|install(er|ation|shield)?|instalador|instalação|uninstall|bootstrapper|self.?extract\w*|sfx)(?![a-z])|inno setup|安装|卸载"
    if IsInstallerName(stem)
        return true
    for text in [info.product, info.description, info.internalName, info.originalName, info.comments]
        if (text ~= DETAILS)
            return true
    ; Launchers portáteis também são feitos com NSIS, mas se identificam como tal
    isPortable := (stem " " info.product " " info.description) ~= "i)portable|portátil"
    return info.packer != "" && !isPortable
}

IsInstallerName(stem) {
    static NAME := "i)setup|install|instalad|^unins|desinstal|redist|bootstrapper|\.paf$|安装|卸载"
    ; "Display Driver Uninstaller" e "Geek Uninstaller" são programas; "Uninstall Foo" não é
    return RegExReplace(stem, "i)(?<=\w)[ _\-]?uninstaller$") ~= NAME
}

; Programas que outros programas usam por baixo dos panos. Vale para nome de arquivo e descrição
IsAuxiliaryName(text) {
    static HELPER := "i)helper|crash[ _\-]?(pad|report|handler|sender|dump|server|data)|(error|bug|problem)[ _\-]?report|webview"
        . "|(service|svc|srv|host|daemon|broker|container|sub[ _\-]?process|webengineprocess|renderer|watchdog|elevator|stub|proxy|splash([ _\-]?screen)?)([ _\-]?(x64|x86|64|32))?$"
        , RUNTIME := "i)^(pythonw?|rubyw?|javaw?|javaws|wish\d*|node|mintty|squirrel|elevate)$"
        , UPDATER := "i)updat(e|er|or)([ _\-]?(x64|x86|64|32))?$|atualizador"
    if (text ~= UPDATER)
        return !(text ~= "i)firmware|bios|driver")      ; atualizador de firmware é um programa de verdade
    return (text ~= HELPER) || (text ~= RUNTIME)
}
