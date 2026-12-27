class FolderRulesTest {
    static A_unidade_é_a_pasta_do_app_ou_o_arquivo_solto(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        AssertEqual(rules.UnitOf("C:\Program Files\Foo\bin\x64\foo.exe"), "C:\Program Files\Foo")
        AssertEqual(rules.UnitOf("C:\Ferramenta\foo.exe"), "C:\Ferramenta")
        AssertEqual(rules.UnitOf("C:\foo.exe"), "C:\foo.exe")
        AssertEqual(rules.UnitOf(A_AppData "\Foo\foo.exe"), A_AppData "\Foo")
    }

    static Não_diferencia_maiúsculas(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        AssertEqual(rules.UnitOf("c:\PROGRAM FILES\Foo\foo.exe"), "c:\PROGRAM FILES\Foo")
        AssertTrue(rules.IsBlocked("c:\WINDOWS\notepad.exe"))
    }

    static Bloqueia_sistema_caches_e_sobras_de_instalação(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        AssertAll(["C:\Windows\System32\cmd.exe", "C:\$Recycle.Bin\S-1\foo.exe", "C:\ProgramData\Package Cache\{1}\foo.exe"
            , "C:\Projeto\node_modules\electron\dist\electron.exe", "C:\Projeto\.venv\Scripts\foo.exe", "C:\NVIDIA\Driver\foo.exe"
            , "C:\Program Files (x86)\Steam\steamapps\common\Hunger\Hunger.exe", "C:\Program Files\WindowsApps\Foo\foo.exe"
            , "C:\Program Files\Common Files\Foo\foo.exe", "C:\Foo\Temp\foo.exe"], (path) => rules.IsBlocked(path), true)
    }

    static Não_bloqueia_onde_os_apps_ficam(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        profile := EnvGet("USERPROFILE")
        AssertAll(["C:\Program Files\Foo\foo.exe", "C:\foo.exe", "C:\Jogos\Foo\foo.exe", profile "\Downloads\foo.exe", profile "\Desktop\Foo\foo.exe"
            , profile "\AppData\Local\Programs\Foo\foo.exe", profile "\AppData\Local\Microsoft\WinGet\Packages\Foo\foo.exe"
            , "C:\Templo\foo.exe"], (path) => rules.IsBlocked(path), false)
    }

    static Pasta_permitida_dentro_de_bloqueada_ainda_tem_filtros(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        AssertTrue(rules.IsBlocked(EnvGet("USERPROFILE") "\AppData\Local\Microsoft\WinGet\Packages\Foo\node_modules\foo.exe"))
    }

    static Reconhece_pastas_de_nome_genérico(ws) {
        AssertAll(["bin", "x64", "app-1.2.3", "24.08", "v2.1", "win-unpacked", "Release"], IsGenericFolder, true)
        AssertAll(["Discord", "Tor Browser", "7-Zip", "x64dbg", "Binance"], IsGenericFolder, false)
    }
}
