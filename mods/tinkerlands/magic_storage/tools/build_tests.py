#!/usr/bin/env python3
"""Сборка маленьких проверочных модов (лестница диагностики краша).

Каждый файл `src/gml/tests/*.gml` превращается в отдельный мод-архив
`release/tests/<имя>.zip` с одной скриптовой записью. Моды независимы: у каждого
свой ключ и свой числовой id, поэтому их можно ставить по одному, а не все сразу.

    python3 tools/build_tests.py
"""
from __future__ import annotations

import zipfile
from pathlib import Path

from build_mod import gm_string, script_json

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "release" / "tests"

# файл GML -> (ключ записи, числовой id)
TESTS = {
    "a_minimal.gml": ("magic_storage_test_a", 7301),
    "b_containers.gml": ("magic_storage_test_b", 7302),
    "c_world_event.gml": ("magic_storage_test_c", 7303),
    "d_drops.gml": ("magic_storage_test_d", 7304),
    "e_global_draw.gml": ("magic_storage_test_e", 7305),
    "f_safe.gml": ("magic_storage_test_f", 7306),
    "g_world_callback.gml": ("magic_storage_test_g", 7307),
    "h_global_draw_signal.gml": ("magic_storage_test_h", 7308),
    "i_global_draw_text_only.gml": ("magic_storage_test_i", 7309),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    for name, (key, sid) in TESTS.items():
        path = ROOT / "src" / "gml" / "tests" / name
        if not path.is_file():
            raise SystemExit(f"нет файла {path}")

        body = script_json(key, "E_CS_EVENT.None", sid, path.read_text(encoding="utf-8"))
        archive = OUT / (path.stem + ".zip")

        with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as zf:
            info = zipfile.ZipInfo(f"scripts\\{key}.json", date_time=(2026, 11, 28, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 0
            zf.writestr(info, body.encode("utf-8"))

        print(f"{archive.relative_to(ROOT)} — scripts\\{key}.json, id {sid}, {archive.stat().st_size} байт")


if __name__ == "__main__":
    main()
