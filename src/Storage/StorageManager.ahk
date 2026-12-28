class StorageManager {
    __New(root) {
        this.root := root
        this.historyDir := root "\history"
        this.backupDir := root "\backups"
        this.files := FileStore()
        this.ini := IniStore()
        DirCreate(this.historyDir)
        DirCreate(this.backupDir)
    }

    SaveEntry(entry) {
        id := entry["id"]
        if !RegExMatch(id, "^[a-zA-Z0-9_-]+$")
            throw Error("Invalid entry ID.")
        contentPath := this.historyDir "\" id ".txt"
        metadataPath := this.historyDir "\" id ".ini"
        this.files.Write(contentPath, entry["content"])
        this.ini.Write(metadataPath, "Entry", "Type", entry["type"])
        this.ini.Write(metadataPath, "Entry", "Title", entry["title"])
        this.ini.Write(metadataPath, "Entry", "Created", entry["created"])
        this.ini.Write(metadataPath, "Entry", "Pinned", entry["pinned"] ? 1 : 0)
        this.ini.Write(metadataPath, "Entry", "ContentLength", entry["contentLength"])
    }

    LoadEntry(id) {
        if !RegExMatch(id, "^[a-zA-Z0-9_-]+$")
            return false
        metadataPath := this.historyDir "\" id ".ini"
        contentPath := this.historyDir "\" id ".txt"
        if !this.files.Exists(metadataPath) || !this.files.Exists(contentPath)
            return false

        try {
            content := this.files.Read(contentPath)
            return Map(
                "id", id,
                "type", this.ini.Read(metadataPath, "Entry", "Type", "Text"),
                "title", this.ini.Read(metadataPath, "Entry", "Title", "Clipboard item"),
                "created", this.ini.Read(metadataPath, "Entry", "Created", ""),
                "pinned", Integer(this.ini.Read(metadataPath, "Entry", "Pinned", "0")),
                "contentLength", StrLen(content),
                "content", content
            )
        } catch Error as err {
            return false
        }
    }

    LoadEntries() {
        entries := []
        Loop Files, this.historyDir "\*.ini", "F" {
            id := RegExReplace(A_LoopFileName, "\.ini$")
            entry := this.LoadEntry(id)
            if IsObject(entry)
                entries.Push(entry)
        }

        return entries
    }

    DeleteEntry(id) {
        if !RegExMatch(id, "^[a-zA-Z0-9_-]+$")
            return false
        metadata := this.historyDir "\" id ".ini"
        content := this.historyDir "\" id ".txt"
        this.files.Delete(metadata)
        this.files.Delete(content)
        return true
    }

    CreateBackup() {
        target := this.backupDir "\ClipVault-" FormatTime(, "yyyyMMdd-HHmmss") "-" A_TickCount
        DirCreate(target)
        Loop Files, this.historyDir "\*.*", "F" {
            if !this.files.Copy(A_LoopFileFullPath, target "\" A_LoopFileName)
                throw Error("Could not copy file: " A_LoopFileName)
        }

        return target
    }
}