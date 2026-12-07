// MS TEST H - global GUI draw, with an unmistakable on-screen indicator.
// Unlike test E, registration errors are NOT swallowed by an empty catch.
// Run only after F and G have succeeded.

if (!variable_global_exists("ms_h_draw_count"))
{
    global.ms_h_draw_count = 0;
}

function ms_h_draw()
{
    global.ms_h_draw_count += 1;

    GUI.DrawContainer(24, 24, 680, 112);
    GUI.DrawText(40, 40, "MAGIC STORAGE: GLOBAL DRAW ACTIVE", 7, c_white, 1, 2);
    GUI.DrawText(40, 82, "OnModDrawGUI calls: " + string(global.ms_h_draw_count), 7, c_white, 1, 1);
}

// Register the GUI callback directly. If registration fails, let the game's
// mod error output report it instead of silently hiding it as test E did.
OnModDrawGUI(function()
{
    ms_h_draw();
});
