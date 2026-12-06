#!/usr/bin/env python3
"""Сборка мода Magic Storage для Tinkerlands без Mod Tool.

Мод Tinkerlands — это обычный zip, внутри которого лежат папки по типам базы
(`scripts/`, `items/`, `interactables/`, ...) и по одному json на запись.
Формат снят с опубликованных модов (cap_increaser, Better_Drops): CRLF, табы,
`"ключ" : значение`, висячая запятая перед закрывающей скобкой, пути в архиве
через обратный слэш.

Скрипты мода хранятся в `src/gml/*.gml` (обычный GML, читается в git-диффе),
а этот скрипт превращает их в `release/magic_storage.zip`.

    python3 tools/build_mod.py            # собрать архив
    python3 tools/build_mod.py --source   # ещё и CSV-исходники для Mod Tool
"""
from __future__ import annotations

import csv
import json
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MOD_KEY = "magic_storage"
MOD_AUTHOR = "izvex"
ZIP_NAME = "magic_storage.zip"

# ключ записи в базе, файл с GML, событие, числовой id
SCRIPTS = [
    ("magic_storage@boot", "boot.gml", "E_CS_EVENT.None", 910001),
]


def gml_files() -> list[tuple[str, Path, str, int]]:
    out = []
    for key, name, event, sid in SCRIPTS:
        path = ROOT / "src" / "gml" / name
        if not path.is_file():
            raise SystemExit(f"нет файла {path}")
        out.append((key, path, event, sid))
    return out


def gm_string(text: str) -> str:
    """Строка так, как её пишет Mod Tool в json: \\n, \\t, экранированные кавычки."""
    body = text.replace("\\", "\\\\").replace('"', '\\"')
    body = body.replace("\r\n", "\n").replace("\r", "\n")
    body = body.replace("\t", "\\t").replace("\n", "\\n")
    return f'"{body}"'


def script_json(key: str, event: str, sid: int, code: str) -> str:
    """Тот же вид, что у Mod Tool: CRLF, табы, висячая запятая."""
    fields = [
        ("id", str(sid)),
        ("key", gm_string(key)),
        ("event", gm_string(event) if not event.startswith("E_") else f'"{event}"'),
        ("code", gm_string(code)),
    ]
    body = "".join(f'\t"{name}" : {value},\r\n' for name, value in fields)
    return "{\r\n" + body + "}"


def write_source(entries) -> None:
    """CSV-исходник мода для «Load Mod» в Mod Tool."""
    src = ROOT / "src"
    (src / f"{MOD_KEY}.meta").write_bytes(f"{MOD_KEY}\r\n{MOD_AUTHOR}\r\n".encode())
    scripts_dir = src / "scripts"
    scripts_dir.mkdir(parents=True, exist_ok=True)

    for key, path, event, sid in entries:
        code = path.read_text(encoding="utf-8")
        target = scripts_dir / key
        with target.open("w", encoding="utf-8", newline="") as handle:
            writer = csv.writer(handle, lineterminator="\r\n")
            writer.writerow(["ID", "Key", "(!)Folder", "Event", "(=)Code"])
            writer.writerow([sid, key, "root", event, code])


def build() -> Path:
    entries = gml_files()
    dist = ROOT / "release"
    dist.mkdir(exist_ok=True)
    archive = dist / ZIP_NAME

    files: list[tuple[str, str]] = []
    for key, path, event, sid in entries:
        files.append((f"scripts\\{key}.json", script_json(key, event, sid, path.read_text(encoding="utf-8"))))

    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as zf:
        for name, data in files:
            info = zipfile.ZipInfo(name, date_time=(2026, 11, 28, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 0
            zf.writestr(info, data.encode("utf-8"))

    for name, data in files:
        plain = dist / name.replace("\\", "/")
        plain.parent.mkdir(parents=True, exist_ok=True)
        plain.write_bytes(data.encode("utf-8"))

    print(f"собрано: {archive.relative_to(ROOT)} ({archive.stat().st_size} байт)")
    for name, data in files:
        print(f"  {name} — {len(data)} символов")
    return archive


def main() -> None:
    entries = gml_files()
    if "--source" in sys.argv:
        write_source(entries)
        print(f"исходники Mod Tool: src/{MOD_KEY}.meta, src/scripts/")
    build()


if __name__ == "__main__":
    main()
