class CatalogTest {
    static Junta_o_índice_ao_menu_Iniciar(ws) {
        exe := ws.Exe("Portátil de Teste.exe")
        UseIndexFile(ws, [{name: "Jogo de Teste", target: "steam://rungameid/1"}, {name: "Portátil de Teste", target: exe}])
        game := FindInCatalog("Jogo de Teste"), portable := FindInCatalog("Portátil de Teste")
        AssertEqual(game.kind, "uri")
        AssertEqual(portable.kind, "file")
        AssertEqual(portable.iconPath, exe)
        AssertTrue(Catalog.apps.Length > 2, "o menu Iniciar não entrou na lista")
    }

    static Some_da_busca_assim_que_o_arquivo_é_apagado(ws) {
        exe := ws.Exe("Portátil de Teste.exe")
        UseIndexFile(ws, [{name: "Portátil de Teste", target: exe}, {name: "Jogo de Teste", target: "steam://rungameid/1"}])
        AssertTrue(Catalog.IsAvailable(FindInCatalog("Portátil de Teste")))
        FileDelete(exe)
        AssertTrue(!Catalog.IsAvailable(FindInCatalog("Portátil de Teste")))
        AssertTrue(Catalog.IsAvailable(FindInCatalog("Jogo de Teste")))
    }

    static Lista_as_pastas_extras_por_inteiro(ws) {
        global EXTRA_DIRS := [ws.Folder("Ferramentas"), ws.Path("nao-existe")]
        ws.Write("Ferramentas\Script de Teste.bat", ""), ws.Write("Ferramentas\sub\Outro de Teste.ps1", ""), ws.Write("Ferramentas\Nota de Teste.txt", "")
        UseIndexFile(ws, [])
        script := FindInCatalog("Script de Teste")
        AssertEqual(script.kind, "file")
        AssertTrue(Catalog.IsAvailable(script) && FindInCatalog("Outro de Teste"))
        AssertThrows(() => FindInCatalog("Nota de Teste"))
        EXTRA_DIRS := []
    }

    static Sem_índice_ainda_mostra_o_menu_Iniciar(ws) {
        global INDEX_FILE := ws.appFolder "\index.tsv"
        Catalog.Reload()
        AssertTrue(Catalog.apps.Length > 0)
        FileAppend("lixo", INDEX_FILE)
        Catalog.Reload()
        AssertTrue(Catalog.apps.Length > 0)
    }

    static Não_repete_o_que_já_está_no_menu_Iniciar(ws) {
        UseIndexFile(ws, [])
        existing := Catalog.apps[1].name, count := Catalog.apps.Length
        UseIndexFile(ws, [{name: StrUpper(existing), target: "steam://rungameid/1"}])
        AssertEqual(Catalog.apps.Length, count)
    }
}

UseIndexFile(ws, apps) {
    global INDEX_FILE := ws.appFolder "\index.tsv"
    IndexStore(INDEX_FILE).Save(apps, [])
    Catalog.Reload()
}

FindInCatalog(name) {
    for app in Catalog.apps
        if (app.name == name)
            return app
    throw Error("não está na lista: " name, -1)
}
