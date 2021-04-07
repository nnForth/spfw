DROP TABLE IF EXISTS files;
CREATE TABLE files (
    files_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL PRIMARY KEY,
    ctime INTEGER(8),
    wtime INTEGER(8),
    md5sum TEXT(32),
    crc INTEGER(4),
    attribs INTEGER(4)
);
