class SearchEngine {
    Search(entries, query := "", filter := "All") {
        results := []
        query := StrLower(Trim(query))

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
        if filter = "All"
            return true
        if filter = "Pinned"
            return entry["pinned"]
        return entry["type"] = filter
    }

    MatchesQuery(entry, query) {
        content := StrLower(entry["content"])
        title := StrLower(entry["title"])
        return InStr(content, query) || InStr(title, query)
    }
}