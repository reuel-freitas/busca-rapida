class NamesTest {
    static Tira_versão_e_arquitetura(ws) {
        AssertEqual(CleanName("Unity Hub 3.20.0"), "Unity Hub")
        AssertEqual(CleanName("Stremio version 5.0.27"), "Stremio")
        AssertEqual(CleanName("Postman x64 11.87.4"), "Postman")
        AssertEqual(CleanName("Python 3.11.9 (64-bit)"), "Python")
        AssertEqual(CleanName("Microsoft Visual Studio Code (User)"), "Microsoft Visual Studio Code")
        AssertEqual(CleanName("rufus-4.13"), "rufus")
        AssertEqual(CleanName("  Meu`tApp  "), "Meu App")
    }

    static Mantém_números_que_são_parte_do_nome(ws) {
        for name in ["Hunt: Showdown 1896", "F1® 25", "8BitDo Ultimate Software V2", "Node.js", "Borderlands 2", "7-Zip", "2048"]
            AssertEqual(CleanName(name), name)
    }

    static Separa_a_versão_do_nome(ws) {
        AssertEqual(VersionIn("Unity 6000.5.6f1"), "6000.5.6f1")
        AssertEqual(VersionIn("Python 3.11.9 (64-bit)"), "3.11.9")
        AssertEqual(VersionIn("Borderlands 2"), "")
    }

    static Reconhece_o_mesmo_app_escrito_de_outro_jeito(ws) {
        AssertEqual(NameKey("Street Fighter™ 6"), NameKey("street-fighter 6"))
        AssertEqual(NameKey("Hunt: Showdown 1896"), NameKey("Hunt Showdown 1896"))
        AssertEqual(NameKey("obs64"), NameKey("OBS"))
        AssertEqual(NameKey("Jogo-Win64-Shipping"), NameKey("Jogo"))
    }

    static Não_junta_apps_diferentes(ws) {
        AssertTrue(NameKey("F1 25") != NameKey("F1 24"))
        AssertTrue(NameKey("Super Mario 64") != NameKey("Super Mario"))
        AssertTrue(NameKey("游戏加加") != NameKey("游戏"))
        AssertTrue(NameKey("C++") != "")
    }

    static Semelhança_exige_que_um_nome_contenha_o_outro(ws) {
        AssertEqual(NameSimilarity("Discord", "discord"), 1.0)
        AssertTrue(NameSimilarity("Telegram", "Telegram Desktop") > 0.5)
        AssertEqual(NameSimilarity("firefox", "Tor Browser"), 0)
        AssertEqual(NameSimilarity("ab", "abc"), 0)
        AssertEqual(NameSimilarity("", "abc"), 0)
    }

    static Prefere_o_título_que_combina_com_o_arquivo_ou_a_pasta(ws) {
        AssertEqual(ChooseAppName("firefox", ["Browser", "Tor Browser"], ProgramInfo({product: "Tor Browser", description: "Firefox"})), "Tor Browser")
        AssertEqual(ChooseAppName("procexp", ["Ferramentas"], ProgramInfo({product: "Process Explorer", description: "Sysinternals"})), "Process Explorer")
    }

    static Não_usa_slogan_nem_texto_genérico_como_nome(ws) {
        AssertEqual(ChooseAppName("stremio", ["Stremio"], ProgramInfo({product: "stremio", description: "Freedom to Stream"})), "stremio")
        AssertEqual(ChooseAppName("MeuApp", ["MeuApp"], ProgramInfo({product: "Electron"})), "MeuApp")
        AssertEqual(ChooseAppName("MeuApp", ["MeuApp"], ProgramInfo({product: "TODO: <Product name>"})), "MeuApp")
    }

    static Sem_informação_de_versão_usa_o_nome_do_arquivo(ws) {
        AssertEqual(ChooseAppName("rufus-4.13", [], ProgramInfo()), "rufus")
    }
}
