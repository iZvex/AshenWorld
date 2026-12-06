// MS TEST D - no ModInstance at all.
// Signal instead of text: drop wood logs next to the player.
// 1 log  = the world event fired (OnWorldGenerationEnd works, world access works).
// Nothing = registration failed silently (we wrapped it in try/catch) or the event never fires.
if (!variable_global_exists("ms_d")) { global.ms_d = { boot: 1 }; }

function ms_d_drop(_n)
{
    for (var _k = 0; _k < _n; _k++)
    {
        Item.Create(MY_PLAYER.x + 12 + _k * 8, MY_PLAYER.y + 12, E_ITEMS.wood);
    }
}

try
{
    OnWorldGenerationEnd(function()
    {
        ms_d_drop(1);
    });
}
catch (_e)
{
    // registration not available - then no log will appear
}
