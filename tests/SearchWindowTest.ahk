; A janela é criada, mas nunca aparece na tela
class SearchWindowTest {
    static Reinicia_o_app_se_a_janela_foi_destruída(ws) {
        AssertEqual(CountRestarts(() => DllCall("DestroyWindow", "ptr", SearchWindow.Hwnd)), 1)
    }

    static Reinicia_o_app_se_o_vidro_foi_destruído(ws) {
        AssertEqual(CountRestarts(() => DllCall("DestroyWindow", "ptr", SearchWindow.glassHwnd)), 1)
    }

    static Perder_o_foco_ao_abrir_não_dá_erro(ws) {
        SearchWindow.Create()
        AssertThrows(() => WinActivate("ahk_id " SearchWindow.Hwnd))        ; escondida, o AutoHotkey não a encontra
        SearchWindow.Activate()
    }

    static Mostra_o_que_a_busca_acha_e_avisa_quando_não_acha(ws) {
        SearchWindow.Create()
        Catalog.apps := [{name: "Hunger", target: "steam://rungameid/1752080", kind: "uri", icon: 0}]
        SearchWindow.input.Value := "hung"
        SearchWindow.Refresh()
        AssertEqual(ResultList.Selected.target, "steam://rungameid/1752080")
        SearchWindow.input.Value := "xyz"
        SearchWindow.Refresh()
        AssertEqual(ResultList.Selected, "")
        AssertEqual(SearchWindow.footer.Text, "Nenhum app encontrado")
    }
}

; Quantas vezes o app se reiniciaria ao abrir a busca (atalho de teclado ou menu) depois do acidente
CountRestarts(accident) {
    restarts := 0
    SearchWindow.Create()
    SearchWindow.DefineProp("Restart", {call: (*) => restarts += 1})
    accident()
    SearchWindow.Toggle()
    return restarts
}
