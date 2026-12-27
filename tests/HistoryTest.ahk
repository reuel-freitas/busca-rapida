class HistoryTest {
    static Conta_e_lembra_quantas_vezes_o_app_foi_aberto(ws) {
        UseHistoryFile(ws)
        History.Add("Hunger"), History.Add("Hunger"), History.Add("A=B")
        UseHistoryFile(ws)
        AssertEqual(History.CountOf("Hunger"), 2)
        AssertEqual(History.CountOf("A=B"), 1)
        AssertEqual(History.CountOf("Nunca aberto"), 0)
    }

    static Lê_o_arquivo_da_versão_anterior(ws) {
        UseHistoryFile(ws, "[count]`r`nHunger=7`r`nAlacritty=3`r`n")
        AssertEqual(History.CountOf("Hunger"), 7)
        AssertEqual(History.CountOf("Alacritty"), 3)
    }

    static Linha_estragada_não_impede_o_app_de_abrir(ws) {
        UseHistoryFile(ws, "[count]`r`nHunger=muitas`r`nsem valor`r`nFoo=`r`nBar=2`r`n")
        AssertEqual(History.CountOf("Hunger"), 0)
        AssertEqual(History.CountOf("Bar"), 2)
    }
}

UseHistoryFile(ws, content := "") {
    global HISTORY_FILE := ws.appFolder "\history.ini"
    if (content != "")
        FileOpen(HISTORY_FILE, "w", "UTF-16").Write(content)
    History.counts := Map()
    History.Load()
}
