class HistoryManager {
    __New(root, settings, log) {
        this.root := root
        this.settings := settings
        this.log := log

        this.storage := StorageManager(root)
        this.recovery := RecoveryManager(this.storage, log)
        this.recovery.Recover()

        this.search := SearchEngine()
        this.entries := this.LoadEntries()

        this.SortEntries()
        this.CleanupExpired()
        this.EnforceLimit()
    }

    AddText(content, type := "Text") {
        if content = ""
            return false
        if StrLen(content) > this.settings.Get("MaxTextLength") {
            this.log.Call("WARN", "Skipped a clipboard item over the text size limit")
            return false
        }
        if this.entries.Length && this.entries[1]["content"] = content
            return false

        entry := Map(
            "id", "clip_" FormatTime(, "yyyyMMddHHmmss") "_" A_TickCount,
            "type", type,
            "title", this.MakeTitle(content),
            "created", FormatTime(, "yyyyMMddHHmmss"),
            "pinned", 0,
            "contentLength", StrLen(content),
            "content", content
        )

        this.SaveEntry(entry)
        this.entries.InsertAt(1, entry)
        this.EnforceLimit()
        this.log.Call("INFO", "Captured clipboard item " entry["id"])
        return true
    }

    MakeTitle(content) {
        title := Trim(RegExReplace(content, "[\r\n\t]+", " "))
        if StrLen(title) > 72
            title := SubStr(title, 1, 69) "..."
        return title = "" ? "Empty item" : title
    }

    GetEntries(query := "", filter := "All") {
        return this.search.Search(this.entries, query, filter)
    }

    Find(id) {
        for entry in this.entries {
            if entry["id"] = id
                return entry
        }
        return false
    }

    TogglePin(id) {
        entry := this.Find(id)
        if !IsObject(entry)
            return false

        oldValue := entry["pinned"]
        entry["pinned"] := !oldValue

        try {
            this.SaveEntry(entry)
        } catch Error as err {
            entry["pinned"] := oldValue
            throw err
        }

        return true
    }

    Delete(id) {
        for index, entry in this.entries {
            if entry["id"] != id
                continue
            if entry["pinned"]
                return false
            this.DeleteEntry(id)
            this.entries.RemoveAt(index)
            return true
        }
        return false
    }

    ClearUnpinned() {
        index := this.entries.Length

        while index >= 1 {
            entry := this.entries[index]

            if !entry["pinned"] {
                this.DeleteEntry(entry["id"])
                this.entries.RemoveAt(index)
            }
            index--
        }
    }

    EnforceLimit() {
        limit := this.settings.Get("MaxEntries")
        count := 0
        for entry in this.entries {
            if !entry["pinned"]
                count++
        }

        index := this.entries.Length
        while count > limit && index >= 1 {
            entry := this.entries[index]
            if !entry["pinned"] {
                this.DeleteEntry(entry["id"])
                this.entries.RemoveAt(index)
                count--
            }
            index--
        }
    }

    CleanupExpired() {
        days := this.settings.Get("RetentionDays")
        if days <= 0
            return

        index := this.entries.Length

        while index >= 1 {
            entry := this.entries[index]

            if entry["pinned"] {
                index--
                continue
            }

            try {
                age := DateDiff(A_Now, entry["created"], "Days")
            } catch {
                index--
                continue
            }

            if age > days {
                this.DeleteEntry(entry["id"])
                this.entries.RemoveAt(index)
            }

            index--
        }
    }

    SortEntries() {
        index := 2
        while index <= this.entries.Length {
            entry := this.entries[index]
            position := index - 1
            while position >= 1 && this.entries[position]["created"] < entry["created"] {
                this.entries[position + 1] := this.entries[position]
                position--
            }
            this.entries[position + 1] := entry
            index++
        }
    }

    SaveEntry(entry) {
        this.storage.SaveEntry(entry)
    }

    LoadEntries() {
        return this.storage.LoadEntries()
    }

    DeleteEntry(id) {
        this.storage.DeleteEntry(id)
    }

    SaveBackup() {
        return this.storage.CreateBackup()
    }
}