CREATE TABLE fault_info (
    fault_info_id INTEGER PRIMARY KEY AUTOINCREMENT,
    place_id INTEGER,
    reason_id INTEGER,
    reason_comment TEXT,
    time INTEGER, 
    downtime INTEGER
);

CREATE TABLE reason (
    reson_id INTEGER PRIMARY KEY AUTOINCREMENT,
    description TEXT
);

CREATE TABLE place (
    place_id INTEGER PRIMARY KEY AUTOINCREMENT,
    description TEXT
);

