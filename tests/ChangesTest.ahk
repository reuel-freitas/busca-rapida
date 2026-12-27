class ChangesTest {
    static Executável_novo_pede_para_varrer_a_pasta_dele(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        AssertEqual(ReviewFileChange(Added("C:\Projetos\Foo\bin\foo.exe"), rules), "C:\Projetos\Foo\bin")
        AssertEqual(ReviewFileChange(Added("C:\Program Files\foo.exe"), rules), "C:\Program Files\foo.exe")
        AssertEqual(ReviewFileChange({action: FolderWatcher.RENAMED_TO, path: "C:\foo.exe"}, rules), "C:\foo.exe")
    }

    static Mudança_nas_fontes_pede_nova_consulta(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        for action in [FolderWatcher.ADDED, FolderWatcher.REMOVED, FolderWatcher.RENAMED_TO]
            for path in ["D:\SteamLibrary\steamapps\appmanifest_1752080.acf", "C:\ProgramData\Epic\EpicGamesLauncher\Data\Manifests\A1.item"
                , "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Foo\Foo.lnk"]
                AssertEqual(ReviewFileChange({action: action, path: path}, rules), RECHECK_SOURCES)
    }

    static Ignora_o_que_não_interessa(ws) {
        rules := FolderRules.ForThisComputer(["C:"])
        for path in ["C:\Foo\foo.dll", "C:\Foo\leia.txt", "C:\Windows\Temp\foo.exe", "C:\Projeto\node_modules\foo.exe"]
            AssertEqual(ReviewFileChange(Added(path), rules), "")
        AssertEqual(ReviewFileChange({action: FolderWatcher.REMOVED, path: "C:\Foo\foo.exe"}, rules), "")
    }

    static Pasta_movida_pede_varredura_mas_pasta_vazia_não(ws) {
        rules := ws.Rules(), folder := ws.Folder("Foo")
        AssertEqual(ReviewFolderChanges([Added(folder)], rules).Length, 0)
        AssertEqual(ReviewFolderChanges([{action: FolderWatcher.RENAMED_TO, path: folder}], rules)[1], folder)
        AssertEqual(ReviewFolderChanges([{action: FolderWatcher.REMOVED, path: "C:\outro\Foo"}, Added(folder)], rules)[1], folder)
    }

    static A_fila_espera_as_mudanças_sossegarem(ws) {
        queue := ChangeQueue()
        queue.Add("C:\Foo", 0), queue.Add("C:\foo", 4000)
        AssertEqual(queue.Count, 1)
        AssertEqual(queue.TakeDue(5000).Length, 0)
        AssertEqual(queue.TakeDue(9000).Length, 1)
    }

    static A_fila_não_espera_para_sempre(ws) {
        queue := ChangeQueue()
        loop 100
            queue.Add("C:\Foo", (A_Index - 1) * 1000)
        AssertEqual(queue.TakeDue(ChangeQueue.MAX_WAIT).Length, 1)
    }

    static A_fila_revê_cada_item_uma_segunda_vez(ws) {
        queue := ChangeQueue()
        queue.Add("C:\Foo", 0)
        AssertEqual(queue.TakeDue(5000).Length, 1)
        AssertEqual(queue.TakeDue(5001).Length, 0)
        AssertEqual(queue.TakeDue(5000 + ChangeQueue.SECOND_LOOK).Length, 1)
        AssertEqual(queue.Count, 0)
    }
}

Added(path) => {action: FolderWatcher.ADDED, path: path}
