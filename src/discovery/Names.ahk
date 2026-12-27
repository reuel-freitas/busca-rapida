; Limpeza e comparação de nomes de aplicativos

; Nome para mostrar, sem versão nem arquitetura: "Unity Hub 3.20.0" → "Unity Hub"
CleanName(name) {
    static VERSION := "i)[\s_\-]+(version\s+|versão\s+|v)?\d+(\.\d+)+.*$"
        , ARCHITECTURE := "i)[\s_\-]*(\((user|x64|x86|(64|32)[\s\-]?bits?)\)|(?<![a-z\d])(x64|x86|amd64|win64|win32|(64|32)[\s\-]?bits?))$"
    clean := CollapseSpaces(name)
    short := RegExReplace(RegExReplace(clean, VERSION), ARCHITECTURE)
    return HasLetters(short) ? short : clean
}

; "Unity 6000.5.6f1" → "6000.5.6f1"; "Borderlands 2" → ""
VersionIn(name) => RegExMatch(name, "\d+(\.\d+)+\S*", &version) ? version[] : ""

; Chave de comparação: "Street Fighter™ 6" e "street-fighter 6" são o mesmo app
NameKey(name) {
    key := StrLower(CleanName(name))
    key := RegExReplace(key, "[\-_ ]win(64|32)[\-_ ]shipping$")    ; jogos feitos na Unreal Engine
    key := RegExReplace(key, "(?<=\p{L})(64|32)$")                 ; obs64, studio64
    key := RegExReplace(key, "[^\p{L}\p{N}]")
    return key != "" ? key : StrLower(CollapseSpaces(name))
}

; De 0 (nada a ver) a 1 (mesmo nome). Só conta quando um nome contém o outro
NameSimilarity(a, b) {
    a := NameKey(a), b := NameKey(b)
    if (StrLen(a) > StrLen(b))
        swap := a, a := b, b := swap
    return StrLen(a) >= 3 && InStr(b, a) ? StrLen(a) / StrLen(b) : 0
}

; Escolhe entre os textos do executável o que mais se parece com o arquivo ou a pasta.
; O campo de descrição às vezes é um slogan ("Freedom to Stream"), por isso a comparação
ChooseAppName(stem, folders, info) {
    best := "", bestScore := 0
    for text in [info.product, info.description] {
        if !IsUsableTitle(text)
            continue
        for reference in [stem, folders*] {
            score := NameSimilarity(text, reference)
            if (score > bestScore)
                best := text, bestScore := score
        }
    }
    if (best = "" && IsUsableTitle(info.product))
        best := info.product
    return CleanName(best != "" ? best : stem)
}

; Descarta textos que não identificam o programa
IsUsableTitle(text) {
    static GENERIC := "i)^(app|application|electron|java|python|node\.js|unreal engine|bootstrappackagedgame|todo\b.*|<.*|product name|.*operating system|.*\.(exe|dll))$"
    return StrLen(text) <= 60 && HasLetters(text) && !(text ~= GENERIC)
}

HasLetters(text) => text ~= "\p{L}|\p{N}"

CollapseSpaces(text) => Trim(RegExReplace(text, "[\s\x00-\x1F]+", " "))
