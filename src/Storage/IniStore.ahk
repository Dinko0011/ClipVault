class IniStore {
    Read(path, section, key, default := "") {
        return IniRead(path, section, key, default)
    }

    Write(path, section, key, value) {
        SplitPath(path, , &directory)
        DirCreate(directory)
        IniWrite(value, path, section, key)
    }

    Delete(path) {
        if !FileExist(path)
            return false
        FileDelete(path)
        return true
    }

    Exists(path) {
        return FileExist(path) != ""
    }

    ReadSection(path, section) {
        if !FileExist(path)
            return Map()
        values := Map()
        content := IniRead(path, section)

        for line in StrSplit(content, "`n", "`r") {
            if !InStr(line, "=")
                continue
            parts := StrSplit(line, "=", , 2)
            values[Trim(parts[1])] := Trim(parts[2])
        }
        return values
    }
}
