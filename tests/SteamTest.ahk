class SteamTest {
    static Lê_os_jogos_de_todas_as_bibliotecas(ws) {
        AddSteamGame(ws, "Steam", {appid: 1752080, name: "Hunger"})
        AddSteamGame(ws, "Outro disco\Jogos", {appid: 49520, name: "Borderlands 2"})
        WriteSteamLibraries(ws, '"0"`n{`n"path" "{Steam}"`n"apps" { "1752080" "123" }`n}`n"1"`n{`n"path" "{Outro disco\Jogos}"`n}')
        AssertNames(FindSteamGames(ws), "Hunger", "Borderlands 2")
    }

    static Lê_o_formato_antigo_da_lista_de_bibliotecas(ws) {
        AddSteamGame(ws, "Jogos", {appid: 49520, name: "Borderlands 2"})
        WriteSteamLibraries(ws, '"TimeNextStatsReport" "1640000000"`n"1" "{Jogos}"')
        AssertNames(FindSteamGames(ws), "Borderlands 2")
    }

    static Sem_a_lista_de_bibliotecas_usa_a_pasta_da_Steam(ws) {
        AddSteamGame(ws, "Steam", {appid: 1752080, name: "Hunger"})
        AssertNames(FindSteamGames(ws), "Hunger")
    }

    static Biblioteca_de_disco_desconectado_não_atrapalha_as_outras(ws) {
        AddSteamGame(ws, "Steam", {appid: 1752080, name: "Hunger"})
        WriteSteamLibraries(ws, '"path" "{Steam}"`n"path" "{Disco que sumiu}"')
        AssertNames(FindSteamGames(ws), "Hunger")
    }

    static Abre_pelo_endereço_da_Steam_e_nunca_por_um_executável(ws) {
        AddSteamGame(ws, "Steam", {appid: 1752080, name: "Hunger"})
        ws.Exe("Steam\steamapps\common\Hunger\Hunger.exe")
        AssertEqual(FindSteamGames(ws)[1].target, "steam://rungameid/1752080")
    }

    static Só_mostra_jogos_totalmente_instalados(ws) {
        for state in [4, 6, 516]                ; instalado; com atualização pendente; atualizando
            AddSteamGame(ws, "Steam", {appid: state, name: "Pronto " state, StateFlags: state})
        for state in [0, 2, 1026, 1048576]      ; na fila, a baixar, baixando
            AddSteamGame(ws, "Steam", {appid: 9000 + state, name: "Incompleto " state, StateFlags: state})
        AssertNames(FindSteamGames(ws), "Pronto 4", "Pronto 6", "Pronto 516")
    }

    static Ignora_jogo_cuja_pasta_foi_apagada(ws) {
        AddSteamGame(ws, "Steam", {appid: 1, name: "Apagado"})
        DirDelete(ws.Path("Steam\steamapps\common\Apagado"))
        AssertNames(FindSteamGames(ws))
    }

    static Ignora_ferramentas_da_própria_Steam(ws) {
        for name in ["Steamworks Common Redistributables", "Proton 9.0", "Steam Linux Runtime 3.0 (sniper)"]
            AddSteamGame(ws, "Steam", {appid: A_Index, name: name})
        AssertNames(FindSteamGames(ws))
    }

    static Ignora_manifestos_estragados(ws) {
        AddSteamGame(ws, "Steam", {appid: 1752080, name: "Hunger"})
        AddSteamGame(ws, "Steam", {appid: '1 & calc.exe', name: "Endereço malicioso"}, "2")
        AddSteamGame(ws, "Steam", {appid: 3, name: ""}, "3")
        AddSteamGame(ws, "Steam", {appid: 4, name: "Sem estado", StateFlags: ""}, "4")
        ws.Write("Steam\steamapps\appmanifest_5.acf", "")
        ws.Write("Steam\steamapps\appmanifest_6.acf", '"AppState" { "appid" "6" "name" "Cortado no me')
        AssertNames(FindSteamGames(ws), "Hunger")
    }

    static Entende_aspas_e_símbolos_no_nome(ws) {
        AddSteamGame(ws, "Steam", {appid: 1, name: 'Jogo \"Especial\"™  Ação', installdir: "jogo"})
        AssertEqual(FindSteamGames(ws)[1].name, 'Jogo "Especial"™ Ação')
    }

    static Sem_a_Steam_não_há_jogos(ws) {
        AssertNames(SteamGames(""))
        AssertNames(SteamGames(ws.Path("nao-existe")))
    }

    static Sem_ícone_próprio_usa_o_da_Steam(ws) {
        AddSteamGame(ws, "Steam", {appid: 1, name: "Hunger"})
        AssertEqual(SteamGames(ws.Path("Steam"), (appId) => "")[1].icon, ws.Path("Steam\steam.exe"))
        AssertEqual(SteamGames(ws.Path("Steam"), (appId) => "C:\" appId ".ico")[1].icon, "C:\1.ico")
    }
}

FindSteamGames(ws) => SteamGames(ws.Path("Steam"), (appId) => "")

; fields: appid, name e, se for diferente do comum, StateFlags e installdir
AddSteamGame(ws, library, fields, fileId := fields.appid) {
    game := {StateFlags: 4, installdir: RegExReplace(fields.name, '[\\/:*?"<>|]')}
    for name, value in fields.OwnProps()
        game.%name% := value
    text := '"AppState"`n{`n'
    for name, value in game.OwnProps()
        text .= '`t"' name '"`t`t"' value '"`n'
    ws.Write(library "\steamapps\appmanifest_" fileId ".acf", text "}`n")
    ws.Folder(library "\steamapps\common\" game.installdir)
}

; Troca {Pasta} pelo caminho dela dentro da pasta do teste, com as barras dobradas como a Steam grava
WriteSteamLibraries(ws, entries) {
    while RegExMatch(entries, "\{([^{}``\n]+)\}", &folder)
        entries := StrReplace(entries, folder[0], StrReplace(ws.Path(folder[1]), "\", "\\"))
    ws.Write("Steam\steamapps\libraryfolders.vdf", '"libraryfolders"`n{`n' entries '`n}')
}
