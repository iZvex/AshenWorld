// MS TEST A - minimum: mod loads, GUI object exists, text draws.
// ASCII only. No world events, no containers, no player access.
function ms_test_a_draw()
{
    GUI.DrawText(40, 40, "MS TEST A OK", 7, c_white, 1, 1);
}

ModInstance.Create("MS_TEST_A", undefined, undefined, undefined, ms_test_a_draw, undefined);
