if (dead) exit;

var _speed = point_distance(0, 0, hsp, vsp);

// ---- Motion trail (white swoosh behind fast movement) ----
var _n = array_length(trail);
if (_n > 1 && (_speed > 6 || !on_ground) && state != "climb") {
    draw_set_colour(c_white);
    for (var _i = 1; _i < _n; _i++) {
        var _a = trail[_i - 1];
        var _b = trail[_i];
        draw_set_alpha(0.45 * (_i / _n));
        draw_line_width(_a.tx, _a.ty, _b.tx, _b.ty, 1 + 5 * (_i / _n));
    }
    draw_set_alpha(1);
}

// ---- Speed lines while sprinting or sliding ----
if (on_ground && abs(hsp) > 5.8) {
    draw_set_colour(c_white);
    draw_set_alpha(0.5);
    for (var _i = 0; _i < 3; _i++) {
        var _ly  = y - 10 - _i * 14 - ((age * 7 + _i * 5) mod 6);
        var _lx  = x - facing * (26 + ((age * 9 + _i * 17) mod 22));
        draw_line_width(_lx, _ly, _lx - facing * (18 + _i * 6), _ly, 2);
    }
    draw_set_alpha(1);
}

// ---- Pick a pose ----
var _pose = "idle";
var _t = age;
var _f = facing;

if (state == "climb" || state == "mantle") {
    _pose = "climb";
    _t = anim_t * 3;
} else if (state == "slide") {
    _pose = "slide";
} else if (wall_sliding) {
    _pose = "wall";
    _f = wall_dir;
} else if (!on_ground) {
    _pose = (vsp < 1) ? "jump" : "fall";
} else if (abs(hsp) > 0.5) {
    _pose = "run";
    _t = anim_t;
}

// White rim first, then the black figure on top, so it reads against any backdrop.
if (safe_t > 0 && (safe_t div 4) mod 2 == 0) draw_set_alpha(0.5);
draw_stickman(x, y, _f, 1, c_white, _pose, _t, 3);
draw_stickman(x, y, _f, 1, make_colour_rgb(12, 12, 18), _pose, _t, 0);
draw_set_alpha(1);
draw_set_colour(c_white);
