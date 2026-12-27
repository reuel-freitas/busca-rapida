; Quantas vezes cada app foi aberto (history.ini), para os mais usados subirem na lista

class History {
    static counts := Map()

    static Load() {
        if !FileExist(HISTORY_FILE)
            return
        loop parse IniRead(HISTORY_FILE, "count", , ""), "`n", "`r" {
            separator := InStr(A_LoopField, "=", , -1)
            count := SubStr(A_LoopField, separator + 1)
            if (separator && IsInteger(count))
                this.counts[SubStr(A_LoopField, 1, separator - 1)] := Integer(count)
        }
    }

    static CountOf(name) => this.counts.Get(this.KeyOf(name), 0)

    static Add(name) {
        key := this.KeyOf(name)
        this.counts[key] := this.counts.Get(key, 0) + 1
        try IniWrite(this.counts[key], HISTORY_FILE, "count", key)
    }

    ; "=" separa nome e valor no .ini
    static KeyOf(name) => StrReplace(name, "=", " ")
}
