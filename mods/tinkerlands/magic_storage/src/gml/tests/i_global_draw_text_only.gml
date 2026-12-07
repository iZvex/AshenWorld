// MS TEST I - isolated OnModDrawGUI probe.
// Text only: no GUI.DrawContainer, no buttons, no ModInstance, no player/world access.
// Intended to verify whether global GUI text drawing works without intercepting menu input.

if (!variable_global_exists("ms_i_draw_count"))
{
    global.ms_i_draw_count = 0;
}

function ms_i_draw()
{
    global.ms_i_draw_count += 1;

    GUI.DrawText(24, 24, "MAGIC STORAGE TEST I: DRAW TEXT ACTIVE", 7, c_white, 1, 2);
    GUI.DrawText(24, 56, "Callback count: " + string(global.ms_i_draw_count), 7, c_white, 1, 1);
}

// Do not wrap registration in a silent catch: failures should be visible in the game log.
OnModDrawGUI(function()
{
    ms_i_draw();
});
