class IndexStoreTest {
    static Lê_o_que_gravou(ws) {
        store := IndexStore(ws.Path("index.tsv"))
        store.Save([{name: "Street Fighter™ 6", target: "steam://rungameid/1364780", icon: "C:\sf6.ico"}]
            , [{name: "Dois  espaços", target: "C:\a  b\c.exe", alias: "c", product: "Produto`tcom tab", modified: 134301680969671207}])
        content := store.Load()
        AssertEqual(content.apps[1].name, "Street Fighter™ 6")
        AssertEqual(content.apps[1].target, "steam://rungameid/1364780")
        AssertEqual(content.apps[1].icon, "C:\sf6.ico")
        AssertEqual(content.apps[1].alias, "")
        AssertEqual(content.scanned[1].target, "C:\a  b\c.exe")
        AssertEqual(content.scanned[1].product, "Produto com tab")
        AssertEqual(content.scanned[1].modified, 134301680969671207)
        AssertTrue(!FileExist(ws.Path("index.tsv.tmp")), "sobrou o rascunho")
    }

    static Sem_arquivo_o_índice_é_vazio(ws) {
        content := IndexStore(ws.Path("index.tsv")).Load()
        AssertEqual(content.apps.Length + content.scanned.Length, 0)
    }

    static Arquivo_de_outra_versão_ou_estragado_é_ignorado(ws) {
        line := "`napp`tHunger`tsteam://rungameid/1`t`t"
        for text in ["", "lixo", "busca-rapida-index 99" line, "PK" Chr(3) Chr(4) line]
            AssertNames(IndexStore(ws.Write("index.tsv", text)).Load().apps)
    }

    static Linha_estragada_não_derruba_as_outras(ws) {
        lines := ["app`tHunger`tsteam://rungameid/1`t`t", "app`tFaltam colunas", "app`t`tsem nome`t`t", "outra coisa", ""
            , "scan`tFoo`tC:\foo.exe`tfoo`t`tnão é número", "app`tCortado no me"]
        text := IndexStore.HEADER
        for line in lines
            text .= "`r`n" line
        content := IndexStore(ws.Write("index.tsv", text)).Load()
        AssertNames(content.apps, "Hunger")
        AssertEqual(content.scanned.Length, 0)
    }

    static Arquivo_preso_por_outro_programa_mantém_o_índice_e_explica_o_erro(ws) {
        store := IndexStore(ws.Path("index.tsv"))
        store.Save([{name: "Hunger", target: "steam://rungameid/1"}], [])
        reader := FileOpen(store.path, "r-w-d")         ; ninguém mais pode gravar nem trocar o arquivo
        reason := ""
        try store.Save([], [])
        catch as e
            reason := e.Message
        reader.Close()
        AssertTrue(InStr(reason, "index.tsv") && InStr(reason, "(32)"), "não diz o arquivo e o motivo: " reason)
        AssertNames(store.Load().apps, "Hunger")
    }
}
