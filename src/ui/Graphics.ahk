; Funções de desenho e efeitos de janela

Px(size) => Round(size * A_ScreenDPI / 96)          ; ajusta à escala do monitor

; RRGGBB (texto) → 0xBBGGRR (número), o formato do Windows
BGR(rgb) => (n := Integer("0x" rgb), ((n & 0xFF) << 16) | (n & 0xFF00) | ((n >> 16) & 0xFF))

FillRect(hdc, left, top, right, bottom, color) {
    rect := Buffer(16)
    NumPut("int", left, "int", top, "int", right, "int", bottom, rect)
    brush := DllCall("CreateSolidBrush", "uint", color, "ptr")
    DllCall("FillRect", "ptr", hdc, "ptr", rect, "ptr", brush)
    DllCall("DeleteObject", "ptr", brush)
}

FillRoundRect(hdc, left, top, right, bottom, radius, color) {
    static NULL_PEN := 8
    brush := DllCall("CreateSolidBrush", "uint", color, "ptr")
    oldBrush := DllCall("SelectObject", "ptr", hdc, "ptr", brush, "ptr")
    oldPen := DllCall("SelectObject", "ptr", hdc, "ptr", DllCall("GetStockObject", "int", NULL_PEN, "ptr"), "ptr")
    DllCall("RoundRect", "ptr", hdc, "int", left, "int", top, "int", right, "int", bottom, "int", radius, "int", radius)
    DllCall("SelectObject", "ptr", hdc, "ptr", oldBrush)
    DllCall("SelectObject", "ptr", hdc, "ptr", oldPen)
    DllCall("DeleteObject", "ptr", brush)
}

DrawLine(hdc, text, font, color, left, top, right, bottom) {
    static SINGLE_LINE_WITH_ELLIPSIS := 0x8824      ; END_ELLIPSIS | NOPREFIX | SINGLELINE | VCENTER
    DllCall("SetBkMode", "ptr", hdc, "int", 1)
    DllCall("SetTextColor", "ptr", hdc, "uint", color)
    oldFont := DllCall("SelectObject", "ptr", hdc, "ptr", font, "ptr")
    rect := Buffer(16)
    NumPut("int", left, "int", top, "int", right, "int", bottom, rect)
    DllCall("DrawTextW", "ptr", hdc, "wstr", text, "int", -1, "ptr", rect, "uint", SINGLE_LINE_WITH_ELLIPSIS)
    DllCall("SelectObject", "ptr", hdc, "ptr", oldFont)
}

SetDwmAttribute(hwnd, attribute, value) => DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", attribute, "int*", value, "int", 4)

SetAcrylic(hwnd, abgr) {
    accent := Buffer(16, 0)
    NumPut("int", 4, "int", 2, "uint", abgr, "int", 0, accent)   ; ACCENT_ENABLE_ACRYLICBLURBEHIND
    data := Buffer(A_PtrSize * 3, 0)
    NumPut("int", 19, data, 0)                                    ; WCA_ACCENT_POLICY
    NumPut("ptr", accent.Ptr, data, A_PtrSize)
    NumPut("uptr", accent.Size, data, A_PtrSize * 2)
    DllCall("user32\SetWindowCompositionAttribute", "ptr", hwnd, "ptr", data)
}
