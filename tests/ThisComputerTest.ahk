; Confere as fontes com o que existe neste computador. Só lê: nada é aberto nem instalado
class ThisComputerTest {
    static O_menu_Iniciar_é_lido(ws) {
        AssertTrue(StartMenuApps(true).Length > 0)
    }

    ; Finge que nenhum jogo tem atalho: a busca precisa achar todos só pelos manifestos da Steam
    static Todo_jogo_da_Steam_é_achado_sem_atalho(ws) {
        games := SteamGames(SteamFolder()), menu := []
        for item in StartMenuApps(true)
            if !IsGameShortcut(item, games)
                menu.Push(item)
        apps := SelectNewApps(menu, SteamGames(SteamFolder()), [], FolderRules.ForThisComputer(LocalDrives()))
        for game in games {
            found := RankApps(apps, game.name, 1)
            AssertTrue(found.Length && found[1].target = game.target, "não achou " game.name)
        }

        IsGameShortcut(item, games) {
            for game in games
                if (NameKey(item.name) = NameKey(game.name) || item.target = game.target)
                    return true
            return false
        }
    }

    static Todo_programa_registrado_que_é_oferecido_existe_e_abre(ws) {
        rules := FolderRules.ForThisComputer(LocalDrives())
        for program in Concat(InstalledPrograms(RegistryKeys("Uninstall"), rules), AppPathPrograms(RegistryKeys("App Paths"), rules)) {
            AssertTrue(IsExePath(program.target) && FileExist(program.target), program.target " não existe")
            AssertTrue(!IsInstallerName(FileStem(program.target)), program.target " é um desinstalador")
        }
    }
}
