// MS TEST E - draws through a global event instead of ModInstance.
// If the text appears, we have a working UI route without objModInstance.
// If the game crashes here, custom GUI drawing is broken in this build and we
// fall back to vanilla container windows.

function ms_e_draw()
{
    GUI.DrawText(40, 40, "MS TEST E OK", 7, c_white, 1, 1);
}

try
{
    OnModDrawGUI(function()
    {
        ms_e_draw();
    });
}
catch (_e2)
{
    // no registration - no text, no crash
}
