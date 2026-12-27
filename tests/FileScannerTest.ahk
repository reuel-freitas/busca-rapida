; A pasta do teste faz o papel de Downloads ou Program Files: cada item dentro dela é um app
class FileScannerTest {
    static Acha_portátil_solto(ws) {
        ws.Exe("rufus-4.13.exe", {product: "Rufus", description: "Rufus"})
        found := ScanWorkspace(ws)
        AssertNames(found, "Rufus")
        AssertEqual(found[1].target, ws.Path("rufus-4.13.exe"))
        AssertEqual(found[1].alias, "rufus-4.13")
    }

    static Acha_portátil_extraído_numa_pasta(ws) {
        ws.Exe("NucleusCoop\NucleusCoop.exe", {product: "Nucleus Co-op"}), ws.Write("NucleusCoop\a.dll", "")
        ws.Exe("Tor Browser\Browser\firefox.exe", {product: "Tor Browser"}), ws.Write("Tor Browser\Browser\a.dll", "")
        ws.Exe("Foo-win64\Foo\bin\Release\foo.exe", {product: "Foo"})
        AssertNames(ScanWorkspace(ws), "Nucleus Co-op", "Tor Browser", "Foo")
    }

    static Acha_app_em_pasta_com_a_versão(ws) {
        ws.Exe("Discord\app-1.0.9\Discord.exe", {product: "Discord"})
        AssertNames(ScanWorkspace(ws), "Discord")
    }

    static Ignora_o_que_não_é_aplicativo(ws) {
        ws.Exe("Claude Setup.exe"), ws.Exe("FooInstaller.exe"), ws.Exe("App\unins000.exe"), ws.Exe("App\Uninstall App.exe")
        ws.Exe("disfarçado.exe", {packer: "nsis"}), ws.Exe("outro.exe", {description: "Outro Setup"})
        ws.Exe("console.exe", {isGui: 0}), ws.Write("falso.exe", "não é um programa")
        ws.Exe("App\UnityCrashHandler64.exe"), ws.Exe("App\Updater.exe"), ws.Exe("App\ajuda.exe", {description: "App Helper"})
        ws.Exe("App\interno.exe", {hasIcon: 0})
        AssertNames(ScanWorkspace(ws))
    }

    static Em_pasta_com_DLLs_mostra_só_o_programa_principal(ws) {
        ws.Write("Foo\a.dll", ""), ws.Exe("Foo\Foo.exe"), ws.Exe("Foo\relatorio.exe"), ws.Exe("Foo\ferramentas\conversor.exe")
        AssertNames(ScanWorkspace(ws), "Foo")
    }

    static Em_coleção_de_ferramentas_mostra_todas(ws) {
        ws.Exe("Ferramentas\procexp.exe", {product: "Process Explorer"}), ws.Exe("Ferramentas\autoruns.exe", {product: "Autoruns"})
        ws.Exe("Ferramentas\Disco\wiztree.exe", {product: "WizTree"})
        AssertNames(ScanWorkspace(ws), "Process Explorer", "Autoruns", "WizTree")
    }

    static Não_entra_em_pasta_bloqueada(ws) {
        ws.Exe("Projeto\node_modules\electron\electron.exe"), ws.Exe("Foo\Temp\foo.exe"), ws.Exe("Foo\cache\foo.exe"), ws.Exe(".oculta\foo.exe")
        AssertNames(ScanWorkspace(ws))
    }

    static Em_pasta_de_dados_exige_o_nome_da_própria_pasta(ws) {
        rules := ws.Rules()
        rules.Share(ws.Path("AppData"), "data")
        ws.Exe("AppData\Foo\Foo.exe"), ws.Exe("AppData\Bar\qualquer.exe"), ws.Exe("AppData\solto.exe")
        AssertNames(ScanWorkspace(ws, rules), "Foo")
    }

    static Desinstalador_que_é_o_próprio_programa_aparece(ws) {
        ws.Exe("Geek Uninstaller\Geek Uninstaller.exe"), ws.Exe("Foo\Foo.exe"), ws.Exe("Foo\Foo Uninstaller.exe")
        AssertNames(ScanWorkspace(ws), "Geek Uninstaller", "Foo")
    }

    static Não_se_perde_em_pastas_em_círculo(ws) {
        ws.Exe("Foo\bin\foo.exe")
        RunWait(A_ComSpec ' /c mklink /J "' ws.Path("Foo\volta") '" "' ws.root '"', , "Hide")
        AssertTrue(DirExist(ws.Path("Foo\volta")), "a junção não foi criada")
        found := ScanWorkspace(ws)
        DirDelete(ws.Path("Foo\volta"))
        AssertNames(found, "foo")
    }

    static Pasta_sem_permissão_ou_que_sumiu_não_é_erro(ws) {
        AssertNames(FileScanner(ws.Rules(), FakeInspect).ScanDrives([ws.Path("nao-existe")]))
    }

    static Varre_só_o_caminho_pedido(ws) {
        ws.Exe("Foo\foo.exe"), ws.Exe("Bar\bar.exe"), ws.Exe("solto.exe"), ws.Exe("Projeto\obj\saida.exe")
        scan := (relative) => FileScanner(ws.Rules(), FakeInspect).ScanPath(ws.Path(relative))
        AssertNames(scan("Foo"), "foo")
        AssertNames(scan("solto.exe"), "solto")
        AssertNames(scan("sumiu.exe"))
        AssertNames(scan("sumiu"))
        AssertNames(scan("Projeto\obj"))
    }

    static Pasta_que_mudou_dentro_de_um_app_continua_sendo_parte_dele(ws) {
        ws.Exe("Foo\Foo.exe"), ws.Exe("Foo\extras\conversor.exe"), ws.Exe("Projetos\Bar\bin\bar.exe"), ws.Exe("Projetos\Baz\baz.exe")
        scan := (relative) => FileScanner(ws.Rules(), FakeInspect).ScanPath(ws.Path(relative))
        AssertNames(scan("Foo\extras"))
        AssertNames(scan("Projetos\Bar\bin"), "bar")
    }

    static Não_passa_da_profundidade_máxima(ws) {
        ws.Exe("1\2\3\4\5\6\7\8\no-limite.exe"), ws.Exe("1\2\3\4\5\6\7\8\9\fundo-demais.exe")
        AssertNames(ScanWorkspace(ws), "no-limite")
        AssertNames(FileScanner(ws.Rules(), FakeInspect).ScanPath(ws.Path("1\2\3\4\5\6\7\8\9")))
    }
}

ScanWorkspace(ws, rules := ws.Rules()) => FileScanner(rules, FakeInspect).ScanDrives([])
