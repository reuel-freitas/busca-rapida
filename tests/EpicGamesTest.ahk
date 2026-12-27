class EpicGamesTest {
    static Abre_pelo_endereço_do_launcher(ws) {
        AddEpicGame(ws, {})
        games := EpicGames(ws.Path("Manifests"))
        AssertNames(games, "Jogo Épico™")
        AssertEqual(games[1].target, "com.epicgames.launcher://apps/espaco%3Aitem%3AJogoApp?action=launch&silent=true")
        AssertEqual(games[1].icon, ws.Path("JogoEpico\Binaries\Win64\Jogo.exe"))
        AssertEqual(games[1].folder, ws.Path("JogoEpico"))
    }

    static Manifesto_antigo_abre_só_pelo_nome_interno(ws) {
        AddEpicGame(ws, {CatalogNamespace: ""})
        AssertEqual(EpicGames(ws.Path("Manifests"))[1].target, "com.epicgames.launcher://apps/JogoApp?action=launch&silent=true")
    }

    static Ignora_instalação_incompleta_e_conteúdo_adicional(ws) {
        AddEpicGame(ws, {bIsIncompleteInstall: "true"})
        AddEpicGame(ws, {MainGameAppName: "OutroApp"})
        AssertNames(EpicGames(ws.Path("Manifests")))
    }

    static Ignora_jogo_cujo_executável_sumiu(ws) {
        AddEpicGame(ws, {})
        FileDelete(ws.Path("JogoEpico\Binaries\Win64\Jogo.exe"))
        AssertNames(EpicGames(ws.Path("Manifests")))
    }

    static Ignora_manifestos_estragados(ws) {
        ws.Write("Manifests\vazio.item", "")
        ws.Write("Manifests\cortado.item", '{ "DisplayName": "Jogo", "AppName": "Jo')
        AddEpicGame(ws, {CatalogItemId: "item com espaço"})
        AddEpicGame(ws, {})
        AssertNames(EpicGames(ws.Path("Manifests")), "Jogo Épico™")
    }

    static Sem_a_Epic_não_há_jogos(ws) {
        AssertNames(EpicGames(ws.Path("nao-existe")))
    }

    static Não_confunde_barra_de_pasta_com_código_de_letra(ws) {
        AssertEqual(JsonText('{"a": "D:\\ubeef\\\u00c9pico\"s"}', "a"), 'D:\ubeef\Épico"s')
    }
}

AddEpicGame(ws, changes) {
    static count := 0
    fields := {DisplayName: "Jogo \u00C9pico\u2122", AppName: "JogoApp", MainGameAppName: "JogoApp", CatalogNamespace: "espaco", CatalogItemId: "item"
        , InstallLocation: StrReplace(ws.Path("JogoEpico"), "\", "\\"), LaunchExecutable: "Binaries/Win64/Jogo.exe", bIsIncompleteInstall: "false"}
    for name, value in changes.OwnProps()
        fields.%name% := value
    text := '{`n`t"FormatVersion": 0'
    for name, value in fields.OwnProps()
        text .= ',`n`t"' name '": ' (value ~= "^(true|false)$" ? value : '"' value '"')
    ws.Write("Manifests\" (++count) ".item", text "`n}")
    ws.Exe("JogoEpico\Binaries\Win64\Jogo.exe")
}
