class SearchTest {
    static Ordena_por_início_palavra_trecho_e_letras_em_sequência(ws) {
        apps := NamedApps("Os letras têm eu e alguém mais", "Mosteam", "Meu Steam", "Steam")
        AssertOrder(RankApps(apps, "steam", 8), "Steam", "Meu Steam", "Mosteam", "Os letras têm eu e alguém mais")
        AssertOrder(RankApps(NamedApps("Visual Studio Code", "Discord"), "vsc", 8), "Visual Studio Code")
    }

    static Apps_mais_usados_sobem(ws) {
        apps := NamedApps("Foo A", "Foo B")
        AssertOrder(RankApps(apps, "foo", 8, (name) => name = "Foo B" ? 3 : 0), "Foo B", "Foo A")
    }

    static O_nome_do_arquivo_também_acha_mas_depois_do_nome(ws) {
        apps := [{name: "Process Explorer", alias: "procexp"}, {name: "Meu procexp"}, {name: "Outro", alias: ""}]
        AssertOrder(RankApps(apps, "procexp", 8), "Meu procexp", "Process Explorer")
    }

    static App_que_sumiu_dá_lugar_ao_próximo(ws) {
        apps := NamedApps("Foo 1", "Foo 2", "Foo 3")
        AssertOrder(RankApps(apps, "foo", 2, , (app) => app.name != "Foo 1"), "Foo 2", "Foo 3")
    }

    static Aceita_qualquer_texto_digitado(ws) {
        for query in ["\", "\E", ".*", "(", "[", "  ", "``", '"']
            RankApps(NamedApps("Foo", "C:\E"), query, 8)
        AssertOrder(RankApps(NamedApps("Foo"), " FOO ", 8), "Foo")
        AssertOrder(RankApps(NamedApps("Foo"), "xyz", 8))
        AssertOrder(RankApps([], "foo", 8))
    }
}

NamedApps(names*) {
    apps := []
    for name in names
        apps.Push({name: name})
    return apps
}

AssertOrder(apps, expected*) {
    actual := "", wanted := ""
    for app in apps
        actual .= app.name " | "
    for name in expected
        wanted .= name " | "
    if (actual !== wanted)
        throw Error(Format("esperado «{}», veio «{}»", wanted, actual), -1)
}
