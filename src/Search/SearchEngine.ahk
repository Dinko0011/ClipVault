class SearchEngine {
    Search(entries, query := "", filter := "All") {
        results := []
        query := StrLower(Trim(query))
        filter := StrLower(filter)

        for entry in entries {
            if !this.MatchesFilter(entry, filter)
                continue
            if query != "" && !this.MatchesQuery(entry, query)
                continue
            results.Push(entry)
        }
        return results
    }

    MatchesFilter(entry, filter) {
        if filter = "all"
            return true
        if filter = "pinned"
            return entry["pinned"]
        return StrLower(entry["type"]) = filter
    }

    MatchesQuery(entry, query) {
        content := StrLower(entry["content"])
        title := StrLower(entry["title"])
        id := StrLower(entry["id"])

        return InStr(content, query) || InStr(title, query) || InStr(id, query)
    }
}