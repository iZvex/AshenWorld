/// Magic Storage 0.1 — загрузочный скрипт мода (E_CS_EVENT.None, выполняется при загрузке мода).
/// Только функции из официальной документации (см. ../../API_NOTES.md).
///
/// Задача версии 0.1: на живом клиенте выяснить три вещи, без которых неизвестна
/// архитектура хранения, и заодно дать работающий прототип накопителя с индексом:
///   P1 — работает ли обмен контейнерами (Container.Export -> Container.Import);
///   P2 — переживают ли данные тайла (Interactable.Set/GetPersistentDataIJ) перезапуск;
///   P3 — рисуются и работают ли слоты (GUI.DrawItemSlot) в своём окне.
///
/// Текст на экране — только латиницей: неизвестно, есть ли в шрифте игры кириллица,
/// а отчёт должен читаться при любом исходе.

if (!variable_global_exists("ms_state"))
{
    global.ms_state =
    {
        schema: 1,          // версия схемы данных мода
        log:    [],         // строки отчёта на экране
        drive:  undefined,  // контейнер-накопитель
        boxA:   undefined,  // контейнер P1 (источник)
        boxB:   undefined,  // контейнер P1 (приёмник)
        grid:   false,      // показывать сетку слотов P3
        shown:  true,       // показывать панель
        slots:  0,          // занятых слотов в накопителе (индекс)
        step:   0,          // шаг P1
        gui:    undefined
    };
}

// ------------------------------------------------------------------ отчёт

function ms_log(_text)
{
    array_push(global.ms_state.log, _text);

    while (array_length(global.ms_state.log) > 9)
    {
        array_delete(global.ms_state.log, 0, 1);
    }
}

// ------------------------------------------------------------------ накопитель и индекс

function ms_open_drive()
{
    if (global.ms_state.drive == undefined || !Container.Exists(global.ms_state.drive))
    {
        global.ms_state.drive = Container.Create(9, 5);
        ms_log("Drive 9x5 created. Put some items inside.");
    }
    else
    {
        ms_log("Drive exists, opening.");
    }

    Container.Open(global.ms_state.drive);
}

function ms_scan_drive()
{
    if (global.ms_state.drive == undefined || !Container.Exists(global.ms_state.drive))
    {
        ms_log("No drive. Press Drive first.");
        return;
    }

    var _slots = 0;
    var _w = Container.GetWidth(global.ms_state.drive);
    var _h = Container.GetHeight(global.ms_state.drive);

    for (var _yj = 0; _yj < _h; _yj++)
    {
        for (var _xi = 0; _xi < _w; _xi++)
        {
            if (Container.GetItem(global.ms_state.drive, _xi, _yj) != undefined)
            {
                _slots += 1;
            }
        }
    }

    global.ms_state.slots = _slots;

    ms_log("Index: " + string(_slots) + " of " + string(_w * _h) + " slots used.");
    ms_log("Now save, restart the game and press Index again.");
}

// ------------------------------------------------------------------ P1: обмен контейнерами

function ms_p1()
{
    if (global.ms_state.boxA == undefined || !Container.Exists(global.ms_state.boxA))
    {
        global.ms_state.boxA = Container.Create(3, 2);
        global.ms_state.boxB = Container.Create(3, 2);
        global.ms_state.step = 0;

        ms_log("P1: two 3x2 boxes created. Put an item in the opened box.");
        Container.Open(global.ms_state.boxA);
        return;
    }

    if (global.ms_state.step == 0)
    {
        var _json = Container.Export(global.ms_state.boxA);

        if (is_string(_json))
        {
            ms_log("P1: Export -> string, length " + string(string_length(_json)) + ".");
        }
        else if (is_struct(_json))
        {
            ms_log("P1: Export -> struct.");
        }
        else
        {
            ms_log("P1: Export -> undefined. No transfer possible (plan B).");
            global.ms_state.step = 1;
            return;
        }

        Container.Import(global.ms_state.boxB, _json);

        var _moved = Container.GetItem(global.ms_state.boxB, 0, 0);
        var _left = Container.GetItem(global.ms_state.boxA, 0, 0);

        ms_log("P1: box2 slot0 " + (_moved == undefined ? "EMPTY (import failed)" : "has item (ok)") + ".");
        ms_log("P1: box1 slot0 " + (_left == undefined ? "empty (good)" : "STILL THERE (dupe!)") + ".");

        Container.Open(global.ms_state.boxB);
        global.ms_state.step = 1;
        return;
    }

    ms_log("P1: box1 " + (Container.Exists(global.ms_state.boxA) ? "alive" : "gone") +
           ", box2 " + (Container.Exists(global.ms_state.boxB) ? "alive" : "gone") + ".");
}

// ------------------------------------------------------------------ P2: данные на тайле

function ms_p2()
{
    var _ti = floor(MY_PLAYER.x / TILE_SIZE);
    var _tj = floor(MY_PLAYER.y / TILE_SIZE);
    var _was = Interactable.GetPersistentDataIJ(_ti, _tj, REGION);
    var _step = 1;

    if (is_struct(_was) && variable_struct_exists(_was, "ms_probe") && _was.ms_probe == "p2")
    {
        _step = _was.step + 1;
    }

    Interactable.SetPersistentDataIJ(_ti, _tj,
    {
        schema:   1,
        ms_probe: "p2",
        step:     _step,
        nested:   { list: [1, 2, 3], text: "probe" }
    }, REGION);

    var _now = Interactable.GetPersistentDataIJ(_ti, _tj, REGION);
    var _read = "nothing";

    if (is_struct(_now) && variable_struct_exists(_now, "step"))
    {
        _read = string(_now.step);
    }

    ms_log("P2: tile " + string(_ti) + "," + string(_tj) + " -> step " + string(_step) + ".");
    ms_log("P2: read back " + _read + ". Restart the game and press P2 again.");
}

// ------------------------------------------------------------------ панель

function ms_button(_x, _y, _text, _width, _callback)
{
    GUI.DrawButton(_x, _y, _text, undefined, _callback, _width, 34);
}

function ms_panel()
{
    var _s = global.ms_state;

    if (!_s.shown)
    {
        return;
    }

    var _x = 16 * GUI_SCALE;
    var _y = 16 * GUI_SCALE;
    var _w = 588;
    var _lines = array_length(_s.log);
    var _h = 104 + _lines * 20 + (_s.grid ? 124 : 0);

    GUI.DrawContainer(_x, _y, _w, _h);

    var _drive_state = "none";

    if (_s.drive != undefined)
    {
        _drive_state = Container.Exists(_s.drive) ? "alive" : "lost";
    }

    GUI.DrawText(_x + 12, _y + 10, "MAGIC STORAGE 0.1 - storage network probe", 7, c_white, 1, 1);
    GUI.DrawText(_x + 12, _y + 30, "slots: " + string(_s.slots) + " / 45    drive: " + _drive_state, 7, c_white, 1, 1);

    var _bx = _x + 12;
    var _by = _y + 54;

    ms_button(_bx, _by, "Drive", 130, function() { ms_open_drive(); });
    ms_button(_bx + 138, _by, "Index", 100, function() { ms_scan_drive(); });
    ms_button(_bx + 246, _by, "P1 swap", 120, function() { ms_p1(); });
    ms_button(_bx + 374, _by, "P2 tile", 110, function() { ms_p2(); });
    ms_button(_bx + 492, _by, _s.grid ? "Hide grid" : "Grid", 84, function() { global.ms_state.grid = !global.ms_state.grid; });

    if (_s.grid && _s.drive != undefined && Container.Exists(_s.drive))
    {
        var _gy = _y + 96;

        for (var _gj = 0; _gj < 2; _gj++)
        {
            for (var _gi = 0; _gi < 9; _gi++)
            {
                GUI.DrawItemSlot(_bx + _gi * 56, _gy + _gj * 56, _s.drive, _gi, _gj);
            }
        }
    }

    var _ly = _y + 96 + (_s.grid ? 124 : 0);

    for (var _li = 0; _li < _lines; _li++)
    {
        GUI.DrawText(_x + 12, _ly + _li * 20, _s.log[_li], 7, c_white, 1, 1);
    }
}

// ------------------------------------------------------------------ запуск

function ms_ensure_gui()
{
    var _s = global.ms_state;

    if (_s.gui != undefined && ModInstance.Exists(_s.gui))
    {
        return;
    }

    _s.gui = ModInstance.Create("MAGIC_STORAGE_GUI", undefined, undefined, undefined, ms_panel, undefined);

    ms_log("Magic Storage 0.1 loaded. Panel: top left.");
    ms_log("Order: Drive -> put items -> Index -> restart -> Index.");
}

// Окно мода создаётся, когда мир готов: на экране меню MY_PLAYER ещё нет.
OnWorldGenerationEnd(function()
{
    ms_ensure_gui();
});

ms_log("Magic Storage boot script executed.");
