/// probes/probe.gml — вставить целиком в Custom Script «OnItemUse» предмета probe_ward.
/// Три проверки: P1 обмен контейнерами, P2 persistentData, P3 слоты в своём окне.
/// Все имена функций — только из официальной документации (см. ../API_NOTES.md).
/// Если игра ругается на имя — это НЕ повод придумывать замену: запишите ошибку в отчёт.

// ---------- состояние пробы (живёт в глобальной структуре мода) ----------
if (!variable_global_exists("ms_probe"))
{
    global.ms_probe =
    {
        log:        [],        // строки отчёта для OnModDrawGUI
        boxA:       undefined, // первый контейнер P1
        boxB:       undefined, // второй контейнер P1
        step:       0,         // шаг P1: 0 — заполнить A, 1 — перенести в B
        exported:   "",        // что вернул Container.Export
        exportKind: "",        // "string" / "struct" / "undefined"
        gridOpen:   false,     // окно P3 открыто
        gui:        undefined  // ModInstance для отрисовки
    };
}

// ---------- вспомогательное ----------
function ms_log(_line)
{
    array_push(global.ms_probe.log, _line);
    if (array_length(global.ms_probe.log) > 8)
    {
        array_delete(global.ms_probe.log, 0, 1);
    }
}

function ms_draw_gui()
{
    var _gui = global.ms_probe.gui;
    if (_gui == undefined) return;

    var _x = 16 * GUI_SCALE;
    var _y = 96 * GUI_SCALE;

    GUI.DrawContainer(_x - 8, _y - 8, 520, 24 + array_length(global.ms_probe.log) * 22);

    for (var _i = 0; _i < array_length(global.ms_probe.log); _i++)
    {
        GUI.DrawText(_x, _y + _i * 22, global.ms_probe.log[_i], 7, c_white, 1, 1);
    }

    // P3: сетка слотов поверх второго контейнера
    if (global.ms_probe.gridOpen && global.ms_probe.boxB != undefined)
    {
        var _gx = 40 * GUI_SCALE;
        var _gy = 220 * GUI_SCALE;
        GUI.DrawContainer(_gx - 10, _gy - 10, 4 * 56 + 20, 3 * 56 + 20);

        for (var _j = 0; _j < 3; _j++)
        {
            for (var _i = 0; _i < 4; _i++)
            {
                GUI.DrawItemSlot(_gx + _i * 56, _gy + _j * 56, global.ms_probe.boxB, _i, _j);
            }
        }

        GUI.DrawText(_gx, _gy - 28, "P3: сетка 4x3 — можно ли таскать предметы?", 7, c_white, 1, 1);
    }
}

// ---------- P1: обмен между контейнерами ----------
function ms_p1()
{
    if (global.ms_probe.boxA == undefined)
    {
        global.ms_probe.boxA = Container.Create(3, 2);
        global.ms_probe.boxB = Container.Create(3, 2);
        global.ms_probe.step = 0;

        ms_log("P1: созданы два контейнера 3x2.");
        ms_log("P1: положите предмет в открытое окно, закройте его,");
        ms_log("P1: затем снова примените предмет.");
        Container.Open(global.ms_probe.boxA);
        return;
    }

    if (global.ms_probe.step == 0)
    {
        var _json = Container.Export(global.ms_probe.boxA);
        global.ms_probe.exported = _json;

        if (is_string(_json))
        {
            global.ms_probe.exportKind = "string";
        }
        else if (is_struct(_json))
        {
            global.ms_probe.exportKind = "struct";
        }
        else
        {
            global.ms_probe.exportKind = "undefined";
        }

        ms_log("P1: Export вернул тип: " + global.ms_probe.exportKind);

        if (global.ms_probe.exportKind != "undefined")
        {
            Container.Import(global.ms_probe.boxB, _json);
            var _moved = Container.GetItem(global.ms_probe.boxB, 0, 0);
            ms_log("P1: Import → слот 0,0 второго контейнера: " + (_moved == undefined ? "ПУСТО" : "предмет есть"));

            var _left = Container.GetItem(global.ms_probe.boxA, 0, 0);
            ms_log("P1: копия осталась в первом? " + (_left == undefined ? "нет" : "ДА (дюп!)"));

            Container.Open(global.ms_probe.boxB);
        }
        else
        {
            ms_log("P1: Export не вернул данные — план Б (сеть-индекс).");
        }

        global.ms_probe.step = 1;
        return;
    }

    ms_log("P1: первый контейнер " + (Container.Exists(global.ms_probe.boxA) ? "жив" : "уже нет"));
    ms_log("P1: второй контейнер " + (Container.Exists(global.ms_probe.boxB) ? "жив" : "уже нет"));
}

// ---------- P2: persistentData ----------
function ms_p2()
{
    var _i = floor(MY_PLAYER.x / TILE_SIZE);
    var _j = floor(MY_PLAYER.y / TILE_SIZE);
    var _was = Interactable.GetPersistentDataIJ(_i, _j, REGION);

    var _step = 1;
    if (is_struct(_was) && variable_struct_exists(_was, "probe") && _was.probe == "p2")
    {
        _step = _was.step + 1;
    }

    Interactable.SetPersistentDataIJ(_i, _j,
    {
        schema: 1,
        probe:  "p2",
        step:   _step,
        nested: { list: [1, 2, 3], text: "проверка" }
    }, REGION);

    var _now = Interactable.GetPersistentDataIJ(_i, _j, REGION);

    ms_log("P2: тайл " + string(_i) + "," + string(_j) + " — записал step " + string(_step));
    ms_log("P2: прочитал обратно: " + (is_struct(_now) && variable_struct_exists(_now, "step") ? string(_now.step) : "нет данных"));
    ms_log("P2: теперь выйти из игры, зайти и нажать ПКМ ещё раз.");
}

// ---------- тело OnItemUse ----------
// Параметры приходят от движка (parentEntity, itemMap) — по документации custom_scripts.
// GUI создаётся один раз: ModInstance рисует отчёт и сетку слотов.
if (global.ms_probe.gui == undefined)
{
    global.ms_probe.gui = ModInstance.Create("MS_PROBE_GUI", undefined, undefined, undefined, ms_draw_gui, undefined);
}

if (keyboard_check(vk_shift) && mouse_check_button_pressed(mb_left))
{
    // P3
    global.ms_probe.gridOpen = !global.ms_probe.gridOpen;
    ms_log("P3: сетка слотов " + (global.ms_probe.gridOpen ? "открыта" : "закрыта"));
}
else if (mouse_check_button_pressed(mb_right))
{
    ms_p2();
}
else
{
    ms_p1();
}
