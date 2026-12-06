// MS TEST C - registers OnWorldGenerationEnd and creates the GUI inside it.
if (!variable_global_exists("ms_test_c")) { global.ms_test_c = { gui: undefined }; }

function ms_test_c_draw()
{
    GUI.DrawText(40, 40, "MS TEST C OK", 7, c_white, 1, 1);
}

function ms_test_c_boot()
{
    if (global.ms_test_c.gui == undefined || !ModInstance.Exists(global.ms_test_c.gui))
    {
        global.ms_test_c.gui = ModInstance.Create("MS_TEST_C", undefined, undefined, undefined, ms_test_c_draw, undefined);
    }
}

OnWorldGenerationEnd(function()
{
    ms_test_c_boot();
});
