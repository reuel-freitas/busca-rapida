class IndexerTest {
    static Junta_todas_as_fontes(ws) {
        ws.Exe("portatil.exe")
        paths := Finding(ws.Exe("Registrado\registrado.exe"))
        worker := NewIndexer(ws, {programs: [Source("Steam", {name: "Hunger", target: "steam://rungameid/1"})], appPaths: () => [paths]})
        worker.RebuildAll([])
        AssertNames(SavedApps(ws), "Hunger", "portatil", "registrado")
    }

    static Publica_as_fontes_rápidas_antes_de_varrer_o_disco(ws) {
        ws.Exe("portatil.exe")
        early := ""
        worker := NewIndexer(ws, {programs: [Source("Steam", {name: "Hunger", target: "steam://rungameid/1"})]})
        worker.RebuildAll([], () => early := SavedApps(ws))
        AssertNames(early, "Hunger")
    }

    static Fonte_com_defeito_não_impede_as_outras(ws) {
        broken := {name: "Epic Games", find: () => ThrowError("pasta corrompida")}
        worker := NewIndexer(ws, {programs: [broken, Source("Steam", {name: "Hunger", target: "steam://rungameid/1"})]
            , appPaths: () => ThrowError("sem acesso")})
        worker.RebuildAll([])
        AssertNames(SavedApps(ws), "Hunger")
        log := FileRead(ws.appFolder "\index.log", "UTF-8")
        AssertTrue(InStr(log, "ERRO em Epic Games: pasta corrompida") && InStr(log, "ERRO em App Paths: sem acesso"), "o log não explica o que houve")
    }

    static Sem_ler_o_menu_Iniciar_mantém_o_índice_anterior(ws) {
        NewIndexer(ws, {programs: [Source("Steam", {name: "Hunger", target: "steam://rungameid/1"})]}).RebuildAll([])
        AssertThrows(() => NewIndexer(ws, {menu: () => []}).RebuildAll([]))
        AssertNames(SavedApps(ws), "Hunger")
    }

    static Atualização_parcial_acrescenta_só_o_que_mudou(ws) {
        ws.Exe("antigo.exe")
        NewIndexer(ws).RebuildAll([])
        ws.Exe("Novo\novo.exe"), ws.Exe("despercebido.exe")
        NewIndexer(ws).Refresh([ws.Path("Novo")])
        AssertNames(SavedApps(ws), "antigo", "novo")
    }

    ; Cada arquivo chega como um aviso do Windows, e o resultado tem de ser o de uma varredura completa
    static Atualizar_aos_poucos_dá_no_mesmo_que_varrer_tudo(ws) {
        ws.Write("Com DLL\a.dll", ""), ws.Write("Projetos\Dois\bin\a.dll", "")
        paths := []
        for relative in ["solto.exe", "Foo\Foo.exe", "Foo\extras\conversor.exe", "Com DLL\principal.exe", "Com DLL\sub\outro.exe"
            , "Ferramentas\um.exe", "Ferramentas\dois.exe", "Ferramentas\Disco\três.exe", "Projetos\Um\app-1.2\um-app.exe"
            , "Projetos\Dois\bin\dois-app.exe", "Projetos\Dois\bin\ajudante.exe", "Projetos\node_modules\nada.exe", "setup.exe"]
            if (key := ReviewFileChange(Added(ws.Exe(relative)), ws.Rules()))
                paths.Push(key)
        NewIndexer(ws).Refresh(paths)
        gradual := SavedApps(ws)
        NewIndexer(ws).RebuildAll([])
        expected := []
        for app in SavedApps(ws)
            expected.Push(app.name)
        AssertTrue(expected.Length >= 7, "a árvore de teste devia ter vários apps")
        AssertNames(gradual, expected*)
    }

    static Atualização_parcial_tira_o_que_foi_apagado(ws) {
        ws.Exe("fica.exe"), ws.Exe("sai.exe"), ws.Exe("Pasta\pasta.exe")
        NewIndexer(ws).RebuildAll([])
        FileDelete(ws.Path("sai.exe")), DirDelete(ws.Path("Pasta"), true)
        NewIndexer(ws).Refresh([])
        AssertNames(SavedApps(ws), "fica")
    }

    static Atualização_parcial_troca_o_app_que_mudou_de_versão(ws) {
        ws.Exe("Foo\app-1\foo.exe", {product: "Foo"})
        NewIndexer(ws).RebuildAll([])
        DirMove(ws.Path("Foo\app-1"), ws.Path("Foo\app-2"), "R")
        NewIndexer(ws).Refresh([ws.Path("Foo")])
        AssertNames(SavedApps(ws), "Foo")
        AssertEqual(SavedApps(ws)[1].target, ws.Path("Foo\app-2\foo.exe"))
    }

    static Atualização_parcial_consulta_as_fontes_de_novo(ws) {
        NewIndexer(ws).RebuildAll([])
        AssertNames(SavedApps(ws))
        NewIndexer(ws, {programs: [Source("Steam", {name: "Jogo recém-instalado", target: "steam://rungameid/2"})]}).Refresh([])
        AssertNames(SavedApps(ws), "Jogo recém-instalado")
    }
}

NewIndexer(ws, changes := {}) {
    sources := {menu: () => [MenuItem("Bloco de Notas")], programs: [], appPaths: () => []}
    for name, value in changes.OwnProps()
        sources.%name% := value
    return Indexer(IndexStore(ws.appFolder "\index.tsv"), ws.Rules(), sources, IndexLog(ws.appFolder "\index.log"), FakeInspect)
}

SavedApps(ws) => IndexStore(ws.appFolder "\index.tsv").Load().apps

Source(name, apps*) => {name: name, find: () => apps}

ThrowError(message) {
    throw Error(message)
}
