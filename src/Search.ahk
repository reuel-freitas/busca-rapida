; Ordena os apps pelo que foi digitado

; usesOf(nome) → quantas vezes o app já foi aberto. isAvailable(app) → false tira da lista
RankApps(apps, query, limit, usesOf := (name) => 0, isAvailable := (app) => true) {
    query := StrLower(Trim(query))
    scored := []
    for app in apps {
        points := ScoreApp(app, query)
        if (points > 0)
            scored.Push({points: points + Min(usesOf(app.name), 25) * 40, app: app})     ; apps mais usados sobem
    }

    lines := ""
    for index, item in scored
        lines .= item.points "`t" index "`n"
    lines := Sort(RTrim(lines, "`n"), "N R")

    ranked := []
    loop parse lines, "`n" {
        if (ranked.Length >= limit || A_LoopField = "")
            break
        app := scored[Integer(StrSplit(A_LoopField, "`t")[2])].app
        if isAvailable(app)
            ranked.Push(app)
    }
    return ranked
}

; O nome do arquivo também vale ("procexp" acha Process Explorer), mas atrás de qualquer trecho do nome
ScoreApp(app, query) {
    points := ScoreName(app.name, query)
    if (points < 1000 && query != "" && app.HasOwnProp("alias") && InStr(app.alias, query))
        return 1000
    return points
}

; Pontuação: prefixo > início de palavra > substring > letras em sequência (fuzzy)
ScoreName(name, query) {
    name := StrLower(name)
    if (query = "")
        return 1
    length := Min(StrLen(name), 999)
    if (SubStr(name, 1, StrLen(query)) = query)
        return 4000 - length
    if RegExMatch(name, "(^|[\s\-_.])\Q" StrReplace(query, "\E", "") "\E")
        return 3000 - length
    if (position := InStr(name, query))
        return 2000 - Min(999, position + length)
    position := 0, gaps := 0
    loop parse query {
        if (A_LoopField = " ")
            continue
        next := InStr(name, A_LoopField, , position + 1)
        if !next
            return 0
        gaps += next - position - 1
        position := next
    }
    return 1000 - Min(999, gaps * 5 + length)
}
