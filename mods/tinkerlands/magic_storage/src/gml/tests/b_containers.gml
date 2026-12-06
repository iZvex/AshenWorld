// MS TEST B - A + container created from a GUI button callback.
// Tests GUI.DrawButton callback and Container.Create/Open/GetItem.
if (!variable_global_exists("ms_test_b")) { global.ms_test_b = { box: undefined, slots: 0 }; }

function ms_test_b_scan()
{
    var _w = Container.GetWidth(global.ms_test_b.box);
    var _h = Container.GetHeight(global.ms_test_b.box);
    var _n = 0;
    for (var _j = 0; _j < _h; _j++)
    {
        for (var _i = 0; _i < _w; _i++)
        {
            if (Container.GetItem(global.ms_test_b.box, _i, _j) != undefined) { _n += 1; }
        }
    }
    global.ms_test_b.slots = _n;
}

function ms_test_b_button()
{
    if (global.ms_test_b.box == undefined) { global.ms_test_b.box = Container.Create(5, 2); }
    ms_test_b_scan();
    Container.Open(global.ms_test_b.box);
}

function ms_test_b_draw()
{
    GUI.DrawContainer(40, 40, 420, 130);
    GUI.DrawText(52, 50, "MS TEST B", 7, c_white, 1, 1);
    GUI.DrawText(52, 72, "slots: " + string(global.ms_test_b.slots), 7, c_white, 1, 1);
    GUI.DrawButton(52, 100, "Open box", undefined, ms_test_b_button, 160, 34);
}

ModInstance.Create("MS_TEST_B", undefined, undefined, undefined, ms_test_b_draw, undefined);
