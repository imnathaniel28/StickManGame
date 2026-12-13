/// HUD and menus (GUI layer is 1280 x 720).
var _cx   = 640;
var _ink  = make_colour_rgb(14, 16, 24);
var _gold = make_colour_rgb(255, 196, 70);
draw_set_valign(fa_top);
draw_set_halign(fa_left);

if (state == "title") {
    draw_set_alpha(0.55);
    draw_set_colour(_ink);
    draw_rectangle(0, 0, 1280, 720, false);
    draw_set_alpha(1);

    draw_set_halign(fa_center);
    draw_set_colour(c_white);
    draw_text_transformed(_cx, 90, "GIRDER RUSH", 7, 7, 0);
    draw_set_colour(make_colour_rgb(200, 205, 228));
    draw_text_transformed(_cx, 205, "Run, jump, slide and climb to the flag. Beat the clock.", 2, 2, 0);

    draw_stickman(_cx, 365, 1, 2, c_white, "run", age * 0.2, 3);
    draw_stickman(_cx, 365, 1, 2, _ink, "run", age * 0.2, 0);

    draw_set_colour(c_white);
    draw_text_transformed(_cx, 400, "A / D  or  Arrows  -  Run            SPACE  -  Jump  (hold for height)", 1.6, 1.6, 0);
    draw_text_transformed(_cx, 432, "S / Down / SHIFT  -  Slide            E / W  -  Climb ladders", 1.6, 1.6, 0);
    draw_text_transformed(_cx, 464, "Jump while against a wall to wall-jump.   Land on a barrel to bounce off it.", 1.6, 1.6, 0);
    draw_text_transformed(_cx, 496, "R  -  Restart level        P / Esc  -  Pause        F11  -  Fullscreen", 1.6, 1.6, 0);

    if ((age div 30) mod 2 == 0) {
        draw_set_colour(_gold);
        draw_text_transformed(_cx, 560, "PRESS ENTER TO START", 3, 3, 0);
    }
    draw_set_colour(make_colour_rgb(200, 205, 228));
    var _line = "";
    for (var _i = 1; _i <= LEVEL_COUNT; _i++) {
        _line += "[" + string(_i) + "] Level " + string(_i) + "  " + ((best[_i] > 0) ? time_str(best[_i]) : "--:--.--") + "      ";
    }
    draw_text_transformed(_cx, 640, _line, 1.6, 1.6, 0);
} else {
    // ---- Level name, timer, deaths ----
    draw_set_colour(_ink);
    draw_text_transformed(26, 20, "Level " + string(level) + " - " + global.level_name, 2.2, 2.2, 0);
    draw_set_colour(c_white);
    draw_text_transformed(24, 18, "Level " + string(level) + " - " + global.level_name, 2.2, 2.2, 0);

    draw_circle(38, 76, 12, true);
    draw_circle(38, 76, 11, true);
    draw_line_width(38, 76, 38, 68, 2);
    draw_line_width(38, 76, 44, 76, 2);
    draw_line_width(34, 61, 42, 61, 3);
    draw_text_transformed(62, 62, time_str(level_time), 2.2, 2.2, 0);

    draw_set_colour(make_colour_rgb(220, 224, 240));
    var _info = "Falls " + string(deaths);
    if (best[level] > 0) _info += "     Best " + time_str(best[level]);
    draw_text_transformed(24, 102, _info, 1.5, 1.5, 0);

    // Pause button glyph.
    draw_set_colour(c_white);
    draw_roundrect(1206, 16, 1258, 68, true);
    draw_rectangle(1222, 30, 1229, 54, false);
    draw_rectangle(1236, 30, 1243, 54, false);

    draw_set_halign(fa_center);

    if (state == "pause") {
        draw_set_alpha(0.6);
        draw_set_colour(_ink);
        draw_rectangle(0, 0, 1280, 720, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_text_transformed(_cx, 240, "PAUSED", 6, 6, 0);
        draw_text_transformed(_cx, 360, "P / Esc / Enter  -  Resume", 2, 2, 0);
        draw_text_transformed(_cx, 400, "Q  -  Quit to title", 2, 2, 0);
    } else if (state == "clear") {
        var _a = clamp(clear_t / 20, 0, 1);
        draw_set_alpha(0.6 * _a);
        draw_set_colour(_ink);
        draw_rectangle(0, 0, 1280, 720, false);
        draw_set_alpha(_a);
        draw_set_colour(_gold);
        draw_text_transformed(_cx, 170, "LEVEL CLEAR", 6, 6, 0);
        draw_set_colour(c_white);
        draw_text_transformed(_cx, 290, time_str(level_time), 5, 5, 0);
        draw_text_transformed(_cx, 380, "Falls " + string(deaths) + "        Best " + time_str(best[level]), 2, 2, 0);
        if (new_best) {
            draw_set_colour(_gold);
            draw_text_transformed(_cx, 425, "NEW BEST TIME!", 2.4, 2.4, 0);
        }
        if (clear_t > 30) {
            draw_set_colour(c_white);
            draw_text_transformed(_cx, 520, (level < LEVEL_COUNT) ? "ENTER  -  Next level" : "ENTER  -  Finish", 2.4, 2.4, 0);
            draw_text_transformed(_cx, 565, "R  -  Retry for a better time", 1.8, 1.8, 0);
        }
        draw_set_alpha(1);
    } else if (state == "win") {
        draw_set_alpha(0.7);
        draw_set_colour(_ink);
        draw_rectangle(0, 0, 1280, 720, false);
        draw_set_alpha(1);
        draw_set_colour(_gold);
        draw_text_transformed(_cx, 170, "SITE CLEARED!", 6, 6, 0);
        draw_set_colour(c_white);
        draw_text_transformed(_cx, 300, "Total time  " + time_str(total_time), 3, 3, 0);
        draw_text_transformed(_cx, 360, "Total falls  " + string(total_deaths), 2.4, 2.4, 0);
        draw_text_transformed(_cx, 520, "ENTER  -  Back to title", 2.2, 2.2, 0);
    }
}

draw_set_halign(fa_left);
draw_set_alpha(1);
draw_set_colour(c_white);
