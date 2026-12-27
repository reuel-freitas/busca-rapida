; Tudo acontece numa chave própria em HKCU, apagada no fim de cada teste
class WindowsRegistryTest {
    static Acha_o_programa_pelo_ícone(ws) {
        exe := ws.Exe("App\MeuApp.exe")
        ws.Registry("a", Map("DisplayName", "Meu App 1.2.3", "DisplayIcon", '"' exe '",0'))
        ws.Registry("b", Map("DisplayName", "Outro App", "DisplayIcon", ws.Exe("Outro\outro.exe")))
        AssertNames(FindPrograms(ws), "Meu App", "Outro App")
        RegDeleteKey(ws.registryKey "\b")
        AssertEqual(FindPrograms(ws)[1].target, exe)
        AssertEqual(FindPrograms(ws)[1].fullName, "Meu App 1.2.3")
    }

    static Acha_o_programa_pela_pasta_de_instalação(ws) {
        exe := ws.Exe("App\MeuApp.exe"), ws.Exe("App\ferramenta.exe")
        ws.Registry("a", Map("DisplayName", "Meu App", "InstallLocation", '"' ws.Path("App") '\"'))
        AssertEqual(FindPrograms(ws)[1].target, exe)
    }

    static Nunca_usa_o_comando_de_desinstalar(ws) {
        exe := ws.Exe("App\MeuApp.exe")
        ws.Registry("a", Map("DisplayName", "Meu App", "UninstallString", '"' exe '"', "QuietUninstallString", '"' exe '" /S'))
        AssertNames(FindPrograms(ws))
    }

    static Ícone_que_aponta_para_o_desinstalador_não_serve(ws) {
        ws.Registry("a", Map("DisplayName", "Meu App", "DisplayIcon", ws.Exe("App\unins000.exe"), "InstallLocation", ws.Path("App")))
        AssertNames(FindPrograms(ws))
        exe := ws.Exe("App\MeuApp.exe")
        AssertEqual(FindPrograms(ws)[1].target, exe)
    }

    static Ignora_o_que_não_abre(ws) {
        ws.Registry("sumiu", Map("DisplayName", "Sumiu", "DisplayIcon", ws.Path("Sumiu\sumiu.exe")))
        ws.Registry("icone", Map("DisplayName", "Só o ícone", "DisplayIcon", ws.Write("Icone\app.ico", "")))
        ws.Registry("console", Map("DisplayName", "Console", "DisplayIcon", ws.Exe("Console\console.exe", {isGui: 0})))
        ws.Registry("instalador", Map("DisplayName", "Disfarce", "DisplayIcon", ws.Exe("Disfarce\disfarce.exe", {description: "Disfarce Setup"})))
        ws.Registry("invalido", Map("DisplayName", "Inválido", "DisplayIcon", ws.Write("Invalido\invalido.exe", "não é programa")))
        ws.Registry("nada", Map("DisplayName", "Sem caminho nenhum"))
        AssertNames(FindPrograms(ws))
    }

    static Ignora_componentes_do_Windows_e_atualizações(ws) {
        exe := ws.Exe("App\MeuApp.exe")
        ws.Registry("a", Map("DisplayName", "Componente", "DisplayIcon", exe, "SystemComponent", 1))
        ws.Registry("b", Map("DisplayName", "Atualização", "DisplayIcon", exe, "ParentKeyName", "a"))
        ws.Registry("c", Map("DisplayName", "Hotfix", "DisplayIcon", exe, "ReleaseType", "Hotfix"))
        ws.Registry("d", Map("DisplayIcon", exe))
        AssertNames(FindPrograms(ws))
    }

    static Deixa_os_jogos_da_Steam_para_a_fonte_da_Steam(ws) {
        ws.Registry("Steam App 1752080", Map("DisplayName", "Hunger", "DisplayIcon", ws.Exe("Hunger\Hunger.exe")))
        AssertNames(FindPrograms(ws))
    }

    static Pasta_de_instalação_compartilhada_não_diz_qual_é_o_programa(ws) {
        ws.Exe("MeuApp.exe")
        ws.Registry("a", Map("DisplayName", "Meu App", "InstallLocation", ws.root))
        AssertNames(FindPrograms(ws))
    }

    static Entrada_estragada_não_derruba_as_outras(ws) {
        ws.Registry("a-estragada", Map("DisplayIcon", 5))
        RegWrite("00FF10", "REG_BINARY", ws.registryKey "\a-estragada", "DisplayName")
        RegWrite("um`ndois", "REG_MULTI_SZ", ws.registryKey "\a-estragada", "InstallLocation")
        ws.Registry("b", Map("DisplayName", "Meu App", "DisplayIcon", ws.Exe("App\MeuApp.exe")))
        AssertNames(FindPrograms(ws), "Meu App")
    }

    static Chave_que_não_existe_não_é_erro(ws) {
        AssertNames(InstalledPrograms(["HKCU\Software\BuscaRapidaTestes-nao-existe"], ws.Rules(), FakeInspect))
        AssertNames(AppPathPrograms(["HKCU\Software\BuscaRapidaTestes-nao-existe"], ws.Rules(), FakeInspect))
    }

    static App_Paths_resolve_aspas_e_variáveis(ws) {
        exe := ws.Exe("Ferramenta\ferramenta.exe", {product: "Ferramenta Legal"})
        EnvSet("BUSCA_RAPIDA_TESTE", ws.root)
        ws.Registry("ferramenta.exe", Map("", '"%BUSCA_RAPIDA_TESTE%\Ferramenta\ferramenta.exe"'))
        programs := FindAppPaths(ws)
        AssertNames(programs, "Ferramenta Legal")
        AssertEqual(programs[1].target, exe)
    }

    static App_Paths_valida_o_executável(ws) {
        ws.Registry("sumiu.exe", Map("", ws.Path("sumiu.exe")))
        ws.Registry("vazio.exe", Map("Path", ws.root))
        ws.Registry("setup.exe", Map("", ws.Exe("App\setup.exe")))
        ws.Registry("console.exe", Map("", ws.Exe("App\console.exe", {isGui: 0})))
        ws.Registry("relativo.exe", Map("", "relativo.exe"))
        ws.Registry("script.bat", Map("", ws.Write("App\script.bat", "")))
        AssertNames(FindAppPaths(ws))
    }
}

FindPrograms(ws) => InstalledPrograms([ws.registryKey], ws.Rules(), FakeInspect)

FindAppPaths(ws) => AppPathPrograms([ws.registryKey], ws.Rules(), FakeInspect)
