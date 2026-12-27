; Lista de resultados, desenhada à mão (ListView com LVS_OWNERDRAWFIXED)

class ResultList {
    static ODT_LISTVIEW := 102
    static control := "", apps := []

    static Create(window) {
        OnMessage(0x002C, ObjBindMethod(this, "OnMeasureItem"))     ; precisa vir antes de criar a ListView
        OnMessage(0x002B, ObjBindMethod(this, "OnDrawItem"))
        this.control := window.AddListView("x" Px(8) " y" Px(76) " w" Px(WIDTH - 16) " h" Px(40)
            . " -Hdr -Multi +0x8 +0x400 +LV0x10000 -E0x200 Background" C_KEY, ["App"])
        this.control.ModifyCol(1, Px(WIDTH - 16))
    }

    static SetApps(apps) {
        for app in apps
            if (app.icon = "")
                app.icon := Icons.IndexOf(app.iconPath, "file")
        this.apps := apps
        this.control.Opt("-Redraw")
        this.control.Delete()
        for app in apps
            this.control.Add(, app.name)
        if apps.Length
            this.control.Modify(1, "Select Focus")
        this.control.Opt("+Redraw")
    }

    ; O app selecionado, ou "" se não houver
    static Selected {
        get {
            row := this.control.GetNext()
            return row && row <= this.apps.Length ? this.apps[row] : ""
        }
    }

    ; Anda na lista e dá a volta nas pontas
    static MoveSelection(step) {
        count := this.apps.Length
        if !count
            return
        row := this.control.GetNext() + step
        this.Select(row < 1 ? count : row > count ? 1 : row, "Vis")
    }

    static Select(row, options := "") {
        this.control.Modify(0, "-Select")
        this.control.Modify(row, "Select Focus " options)
    }

    ; Seleciona a linha sob o ponto (coordenadas da janela). Devolve false se não houver app ali
    static SelectAt(x, y) {
        this.control.GetPos(&left, &top, &width, &height)
        if !(this.control.Visible && x >= left && x < left + width && y >= top && y < top + height)
            return false
        row := (y - top) // Px(ROW_H) + 1
        if (row > this.apps.Length)
            return false
        this.Select(row)
        return true
    }

    ; Ajusta a altura ao número de resultados. Devolve onde a lista termina, ou onde começaria se está vazia
    static FitHeight() {
        height := this.apps.Length * Px(ROW_H)
        this.control.Visible := height > 0
        this.control.Move(, , , height)
        this.control.GetPos(, &top)
        return top + height
    }

    static OnMeasureItem(wParam, lParam, msg, hwnd) {
        if (NumGet(lParam, 0, "uint") = this.ODT_LISTVIEW) {
            NumPut("uint", Px(ROW_H), lParam, 16)
            return true
        }
    }

    static OnDrawItem(wParam, lParam, msg, hwnd) {
        if (NumGet(lParam, 0, "uint") != this.ODT_LISTVIEW)
            return
        offset := A_PtrSize = 8 ? 24 : 20
        hdc    := NumGet(lParam, offset + A_PtrSize, "ptr")
        rect   := lParam + offset + 2 * A_PtrSize
        left   := NumGet(rect, 0, "int"), top := NumGet(rect, 4, "int")
        right  := NumGet(rect, 8, "int"), bottom := NumGet(rect, 12, "int")
        row    := NumGet(lParam, 8, "uint") + 1

        FillRect(hdc, left, top, right, bottom, BGR(C_KEY))
        if (row > this.apps.Length)
            return true
        app := this.apps[row]
        if (row = this.control.GetNext())
            FillRoundRect(hdc, left + Px(6), top + Px(3), right - Px(6), bottom - Px(2), Px(10), BGR(C_SEL))

        size := Px(ICON)
        DllCall("DrawIconEx", "ptr", hdc, "int", left + Px(18), "int", top + (bottom - top - size) // 2, "ptr", Icons.HandleOf(app.icon)
            , "int", size, "int", size, "uint", 0, "ptr", 0, "uint", 3)
        font := SendMessage(0x31, 0, 0, this.control)               ; WM_GETFONT
        DrawLine(hdc, app.name, font, BGR(C_TEXT), left + Px(18) + size + Px(14), top, right - Px(16), bottom)
        return true
    }
}
