class HistoryManager {
    __New(root, settings, log) {
        this.root := root
        this.historyDir := root "\history"
        this.settings := settings
        this.log := log
        DirCreate(this.historyDir)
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
        matches := []
        query := StrLower(Trim(query))

        for entry in this.entries {
            if filter = "Pinned" && !entry["pinned"]
                continue
            if filter != "All" && filter != "Pinned" && entry["type"] != filter
                continue
            if query != "" && !InStr(StrLower(entry["content"]), query) && !InStr(StrLower(entry["title"]), query)
                continue

            matches.Push(entry)
        }
        return matches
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

        entry["pinned"] := !entry["pinned"]
        this.SaveEntry(entry)
        return true
    }

    Delete(id) {
        for index, entry in this.entries {
            if entry["id"] != id
                continue
            if entry["pinned"]
                return false

            this.entries.RemoveAt(index)
            this.DeleteEntry(id)
            return true
        }
        return false
    }

    ClearUnpinned() {
        kept := []
        for entry in this.entries {
            if entry["pinned"]
                kept.Push(entry)
            else
                this.DeleteEntry(entry["id"])
        }
        this.entries := kept
    }

    EnforceLimit() {
        limit := this.settings.Get("MaxEntries")
        count := 0
        for entry in this.entries {
            if !entry["pinned"]
                count++
        }

        ; Remove the oldest unpinned items first.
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

        kept := []
        for entry in this.entries {
            if entry["pinned"] {
                kept.Push(entry)
                continue
            }

            try {
                age := DateDiff(A_Now, entry["created"], "Days")
            } catch {
                kept.Push(entry)
                continue
            }

            if age > days
                this.DeleteEntry(entry["id"])
            else
                kept.Push(entry)
        }
        this.entries := kept
    }

    SortEntries() {
        ; The files can be loaded in any order.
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
        id := entry["id"]
        metadata := this.MetaPath(id)
        content := this.ContentPath(id)
        temporary := content ".tmp"

        if FileExist(temporary)
            FileDelete(temporary)
        FileAppend(entry["content"], temporary, "UTF-8")
        if FileExist(content)
            FileDelete(content)
        FileMove(temporary, content, 1)

        IniWrite(entry["type"], metadata, "Entry", "Type")
        IniWrite(entry["title"], metadata, "Entry", "Title")
        IniWrite(entry["created"], metadata, "Entry", "Created")
        IniWrite(entry["pinned"] ? 1 : 0, metadata, "Entry", "Pinned")
        IniWrite(entry["contentLength"], metadata, "Entry", "ContentLength")
    }

    LoadEntries() {
        entries := []
        Loop Files, this.historyDir "\*.ini", "F" {
            metadata := A_LoopFileFullPath
            id := RegExReplace(A_LoopFileName, "\.ini$")
            contentPath := this.ContentPath(id)

            if !FileExist(contentPath) {
                this.log.Call("WARN", "Missing content file for " id)
                continue
            }

            try {
                content := FileRead(contentPath, "UTF-8")
                entries.Push(Map(
                    "id", id,
                    "type", IniRead(metadata, "Entry", "Type", "Text"),
                    "title", IniRead(metadata, "Entry", "Title", "Clipboard item"),
                    "created", IniRead(metadata, "Entry", "Created", ""),
                    "pinned", Integer(IniRead(metadata, "Entry", "Pinned", "0")),
                    "contentLength", StrLen(content),
                    "content", content
                ))
            } catch Error as err {
                this.log.Call("WARN", "Could not load " id ": " err.Message)
            }
        }
        return entries
    }

    DeleteEntry(id) {
        for path in [this.MetaPath(id), this.ContentPath(id)] {
            if FileExist(path)
                try FileDelete(path)
        }
    }

    MetaPath(id) => this.historyDir "\" id ".ini"
    ContentPath(id) => this.historyDir "\" id ".txt"

    SaveBackup() {
        backupDir := this.root "\backups"
        target := backupDir "\ClipVault-" FormatTime(, "yyyyMMdd-HHmmss")
        DirCreate(target)

        Loop Files, this.historyDir "\*.*", "F" {
            try FileCopy(A_LoopFileFullPath, target "\" A_LoopFileName, 1)
        }
        return target
    }
}