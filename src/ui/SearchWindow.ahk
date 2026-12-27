; A janela de busca. São duas: a de vidro, atrás, e a de conteúdo, com fundo transparente, na frente

class SearchWindow {
    static glass := "", window := "", input := "", footer := ""

    ; Guardados à parte: depois que uma janela morre, window.Hwnd dá erro em vez de responder
    static Hwnd := 0, glassHwnd := 0

    ; ================= Criação =================
    static Create() {
        this.CreateGlass()
        this.window := Gui("+AlwaysOnTop -Caption +ToolWindow -DPIScale +Owner" this.glassHwnd, APP_NAME)
        this.Hwnd := this.window.Hwnd
        this.window.BackColor := C_KEY
        this.window.MarginX := 0, this.window.MarginY := Px(10)
        this.CreateControls()
        WinSetTransColor(C_KEY, this.window)

        this.input.OnEvent("Change", (*) => SetTimer(this.refreshLater, -80))
        ResultList.control.OnEvent("Click", (control, row) => row && this.LaunchSelected())
        this.window.OnEvent("Escape", (*) => this.Hide())
        OnMessage(0x0006, ObjBindMethod(this, "OnActivate"))        ; esconde ao perder o foco
        OnMessage(0x0021, ObjBindMethod(this, "OnMouseActivate"))   ; o vidro nunca rouba o foco
        OnMessage(0x0201, ObjBindMethod(this, "OnLeftClick"))       ; cliques nas áreas transparentes
    }

    static refreshLater := ObjBindMethod(this, "Refresh")

    static CreateGlass() {
        this.glass := Gui("+AlwaysOnTop -Caption +ToolWindow -DPIScale +E0x08000000")   ; WS_EX_NOACTIVATE
        this.glassHwnd := this.glass.Hwnd
        this.glass.BackColor := "000000"
        SetAcrylic(this.glassHwnd, GLASS_TINT)
        SetDwmAttribute(this.glassHwnd, 20, 1)          ; modo escuro
        SetDwmAttribute(this.glassHwnd, 33, 2)          ; cantos arredondados
        SetDwmAttribute(this.glassHwnd, 34, C_BORDER)   ; cor da borda
    }

    static CreateControls() {
        window := this.window
        ; Lupa
        window.SetFont("s15 q4 c" C_SUB, "Segoe MDL2 Assets")
        window.SetFont(, "Segoe Fluent Icons")
        window.AddText("x" Px(22) " y" Px(22) " w" Px(26) " h" Px(28) " BackgroundTrans", Chr(0xE721))

        ; Campo de busca
        window.SetFont("s16 q4 c" C_TEXT, "Segoe UI")
        this.input := window.AddEdit("x" Px(56) " y" Px(19) " w" Px(WIDTH - 76) " h" Px(34) " -E0x200 Background" C_KEY)
        SendMessage(0x1501, 1, StrPtr("Buscar apps..."), this.input)       ; EM_SETCUEBANNER

        ; Linha divisória
        window.AddText("x" Px(16) " y" Px(68) " w" Px(WIDTH - 32) " h1 Background" C_LINE)

        window.SetFont("s12 q4 c" C_TEXT, "Segoe UI")
        ResultList.Create(window)

        ; Rodapé com dicas
        window.SetFont("s9 q4 c" C_SUB, "Segoe UI")
        this.footer := window.AddText("x" Px(22) " y" Px(124) " w" Px(WIDTH - 44) " h" Px(18) " BackgroundTrans", "")
    }

    ; ================= Abrir e fechar =================
    static Toggle() {
        if WinActive("ahk_id " this.Hwnd)
            this.Hide()
        else
            this.Show()
    }

    static Show(activate := true) {
        ; Se a janela principal morreu por algum motivo externo (reset do driver de vídeo/DWM,
        ; troca de monitor, etc.), o app se reinicia sozinho e já reabre a busca em seguida.
        if (activate && !DllCall("IsWindow", "ptr", this.Hwnd)) {
            this.Restart()
            return
        }

        this.input.Value := ""
        this.Refresh()
        this.window.Show("xCenter y" Round(A_ScreenHeight * 0.22) " AutoSize Hide")
        this.SyncGlass()
        this.window.Show(activate ? "" : "NA")
        if activate
            this.Activate()
    }

    ; Se outro programa retomar o foco neste instante (um jogo em tela cheia, por exemplo), OnActivate já
    ; escondeu a janela, e o WinActivate daria o erro "Target window not found"
    static Activate() {
        try WinActivate("ahk_id " this.Hwnd)
        this.input.Focus()
    }

    static Restart() {
        Run('"' A_ScriptFullPath '" /show')
        ExitApp()
    }

    static Hide() {
        this.window.Hide()
        this.glass.Hide()
    }

    ; O vidro acompanha a janela de conteúdo
    static SyncGlass() {
        this.window.GetPos(&x, &y, &width, &height)
        this.glass.Show("x" x " y" y " w" width " h" height " NA")
    }

    ; ================= Resultados =================
    static Refresh() {
        ResultList.SetApps(RankApps(Catalog.apps, this.input.Value, MAX_RESULTS
            , (name) => History.CountOf(name), (app) => Catalog.IsAvailable(app)))
        this.Layout()
    }

    static Layout() {
        hasResults := ResultList.apps.Length > 0
        this.footer.Move(, ResultList.FitHeight() + (hasResults ? Px(10) : 0))
        this.footer.Text := hasResults ? "↑↓  navegar      Enter  abrir      Ctrl+Enter  admin      Esc  fechar"
                                       : "Nenhum app encontrado"
        if DllCall("IsWindowVisible", "ptr", this.Hwnd) {
            this.window.Show("AutoSize NA")
            this.SyncGlass()
        }
    }

    static LaunchSelected(admin := false) {
        app := ResultList.Selected
        if !app
            return
        this.Hide()
        History.Add(app.name)
        LaunchApp(app, admin)
    }

    ; ================= Mensagens do Windows =================
    static OnActivate(wParam, lParam, msg, hwnd) {
        if (hwnd = this.Hwnd && (wParam & 0xFFFF) = 0)
            this.Hide()
    }

    static OnMouseActivate(wParam, lParam, msg, hwnd) {
        if (hwnd = this.glassHwnd)
            return 3                    ; MA_NOACTIVATE
    }

    ; Pixels transparentes deixam o clique passar para o vidro: traduz para a lista
    static OnLeftClick(wParam, lParam, msg, hwnd) {
        if (hwnd != this.glassHwnd)
            return
        if ResultList.SelectAt(lParam << 48 >> 48, lParam << 32 >> 48)
            this.LaunchSelected()
        else
            this.input.Focus()
        return 0
    }
}
