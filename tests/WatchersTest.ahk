; Usa os avisos de verdade do Windows, na pasta e na chave de cada teste
class WatchersTest {
    static Avisa_quando_um_arquivo_surge_muda_de_nome_ou_some(ws) {
        watcher := FolderWatcher(ws.root, FolderWatcher.FILES)
        ws.Write("sub\baixando.tmp", "")
        FileMove(ws.Path("sub\baixando.tmp"), ws.Path("sub\foo.exe"))
        FileDelete(ws.Path("sub\foo.exe"))
        changes := WaitForChanges(watcher, 4)
        AssertEqual(ChangeText(changes[1]), FolderWatcher.ADDED " sub\baixando.tmp")
        AssertEqual(ChangeText(changes[3]), FolderWatcher.RENAMED_TO " sub\foo.exe")
        AssertEqual(ChangeText(changes[4]), FolderWatcher.REMOVED " sub\foo.exe")

        ChangeText(change) => change.action " " SubStr(change.path, StrLen(ws.root) + 2)
    }

    static Continua_avisando_depois_da_primeira_consulta(ws) {
        watcher := FolderWatcher(ws.root, FolderWatcher.FILES)
        for name in ["a.exe", "b.exe"] {
            ws.Write(name, "")
            AssertEqual(WaitForChanges(watcher, 1)[1].path, ws.Path(name))
        }
        AssertEqual(watcher.Poll().changes.Length, 0)
    }

    static Conta_quando_houve_mudanças_demais_para_listar(ws) {
        watcher := FolderWatcher(ws.root, FolderWatcher.FILES)
        name := "nome-bem-comprido-para-encher-a-memória-reservada-pelo-Windows-mais-depressa-"
        loop 1200
            ws.Write(name name A_Index ".txt", "")
        AssertTrue(WaitFor(() => watcher.Poll().isIncomplete))
        ws.Write("depois.exe", "")
        AssertEqual(WaitForChanges(watcher, 1)[1].path, ws.Path("depois.exe"))
    }

    static Avisa_quando_um_programa_é_registrado(ws) {
        ws.Registry("antigo", Map())
        watcher := RegistryWatcher(ws.registryKey)
        AssertTrue(!watcher.Poll())
        ws.Registry("novo", Map("DisplayName", "Foo"))
        AssertTrue(WaitFor(() => watcher.Poll()))
    }

    static Consegue_vigiar_as_chaves_que_o_app_usa(ws) {
        for key in ["HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall", STORE_PACKAGES_KEY]
            AssertTrue(!RegistryWatcher(key).Poll())
    }

    static Pasta_ou_chave_que_não_existe_dá_erro_na_criação(ws) {
        AssertThrows(() => FolderWatcher(ws.Path("nao-existe"), FolderWatcher.FILES))
        AssertThrows(() => RegistryWatcher(ws.registryKey "\nao-existe"))
    }
}

WaitForChanges(watcher, count) {
    changes := []
    WaitFor(() => (changes := Concat(changes, watcher.Poll().changes), changes.Length >= count))
    if (changes.Length < count)
        throw Error("só vieram " changes.Length " avisos", -1)
    return changes
}

WaitFor(condition) {
    loop 100 {
        if condition()
            return true
        Sleep(20)
    }
    return false
}
