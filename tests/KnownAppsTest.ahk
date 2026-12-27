class KnownAppsTest {
    static Jogo_com_atalho_não_aparece_duas_vezes(ws) {
        hunger := {name: "Hunger", target: "steam://rungameid/1752080"}
        AssertNames(NewApps(ws, [MenuItem("Hunger")], [hunger], []))
        AssertNames(NewApps(ws, [MenuItem("Outra coisa")], [hunger], []), "Hunger")
    }

    static Reconhece_o_mesmo_nome_escrito_de_outro_jeito(ws) {
        game := {name: "Street Fighter™ 6", target: "steam://rungameid/1"}
        AssertNames(NewApps(ws, [MenuItem("Street Fighter 6")], [game], []))
    }

    static Reconhece_o_mesmo_arquivo_com_outro_nome(ws) {
        exe := ws.Exe("Foo\foo.exe")
        AssertNames(NewApps(ws, [MenuItem("Nome do atalho", exe)], [{name: "Foo", target: exe}], [Finding(StrUpper(exe))]))
    }

    static Esconde_auxiliares_de_um_app_conhecido(ws) {
        exe := ws.Exe("Foo\bin\foo.exe", {product: "Foo Suite"})
        tool := Finding(ws.Exe("Foo\ferramenta.exe")), sibling := Finding(ws.Exe("Foo\outra\outra.exe"))
        AssertNames(NewApps(ws, [MenuItem("Foo", exe)], [], [tool, sibling]))
    }

    static Esconde_outro_executável_do_mesmo_produto(ws) {
        exe := ws.Exe("Suite\Editor\editor.exe", {product: "Suite Legal"})
        assistant := Finding(ws.Exe("Suite\Assistente\assistente.exe")), assistant.product := "Suite Legal"
        AssertNames(NewApps(ws, [MenuItem("Editor", exe)], [], [assistant]))
    }

    static Não_esconde_os_jogos_guardados_na_pasta_do_launcher(ws) {
        launcher := ws.Exe("Launcher\Launcher.exe")
        game := Finding(ws.Exe("Launcher\games\Jogo\Jogo.exe")), helper := Finding(ws.Exe("Launcher\extra\extra.exe"))
        AssertNames(NewApps(ws, [MenuItem("Launcher", launcher)], [], [game, helper]), "Jogo")
    }

    static Um_atalho_para_a_pasta_de_ferramentas_não_esconde_as_outras(ws) {
        rufus := ws.Exe("Ferramentas\rufus.exe"), wiztree := Finding(ws.Exe("Ferramentas\wiztree.exe"))
        AssertNames(NewApps(ws, [MenuItem("Rufus", rufus)], [], [wiztree]), "wiztree")
    }

    static Versões_lado_a_lado_aparecem_com_o_nome_completo(ws) {
        old := {name: "Unity", fullName: "Unity 2022.3.1", target: ws.Exe("Unity 2022\Unity.exe")}
        AssertNames(NewApps(ws, [MenuItem("Unity 6000.5.0")], [old], []), "Unity 2022.3.1")
    }

    static A_mesma_versão_não_aparece_duas_vezes(ws) {
        for title in ["Foo", "Foo 1.2", "Foo 1.2.3"]
            AssertNames(NewApps(ws, [MenuItem(title)], [{name: "Foo", fullName: "Foo 1.2.3", target: ws.Exe("Foo\foo.exe")}], []))
    }

    static Entre_cópias_fica_a_mais_nova(ws) {
        old := Finding(ws.Exe("app-1\foo.exe"), 10), new := Finding(ws.Exe("app-2\foo.exe"), 20)
        AssertEqual(NewApps(ws, [], [], [old, new])[1].target, new.target)
        AssertEqual(NewApps(ws, [], [], [old, new]).Length, 1)
    }

    static Cópia_instalada_vale_mais_que_saída_de_compilação(ws) {
        installed := Finding(ws.Exe("Foo\foo.exe"), 10), build := Finding(ws.Exe("projeto\dist\win-unpacked\foo.exe"), 20)
        AssertEqual(NewApps(ws, [], [], [build, installed])[1].target, installed.target)
        AssertEqual(NewApps(ws, [], [], [build])[1].target, build.target)
    }
}

NewApps(ws, menu, programs, findings) => SelectNewApps(menu, programs, findings, ws.Rules(), FakeInspect)

MenuItem(name, target := "") => {name: name, id: name, target: target}

Finding(path, modified := 0) => {name: FileStem(path), target: path, alias: FileStem(path), product: "", modified: modified}
