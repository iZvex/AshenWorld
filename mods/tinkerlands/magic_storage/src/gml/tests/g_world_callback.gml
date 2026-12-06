// MS TEST G - only question: is calling OnWorldGenerationEnd(...) from a load script safe?
// No drawing, no ModInstance, no containers. The callback drops 2 wood logs next to player.
function ms_g_drop()
{
    Item.Create(MY_PLAYER.x + 12, MY_PLAYER.y + 12, E_ITEMS.wood);
    Item.Create(MY_PLAYER.x + 22, MY_PLAYER.y + 12, E_ITEMS.wood);
}

OnWorldGenerationEnd(function()
{
    ms_g_drop();
});
