/// World rendering: sky, parallax skyline, level geometry and hazards.
var _vl = cam_x - 60;               // visible range (with margin for screen shake)
var _vr = cam_x + 1340;

var _ink     = make_colour_rgb(14, 16, 24);
var _red     = make_colour_rgb(235, 60, 75);
var _yellow  = make_colour_rgb(245, 185, 40);

// ---- Sky ----
var _sky_top = make_colour_rgb(72, 80, 112);
var _sky_bot = make_colour_rgb(150, 156, 188);
draw_rectangle_colour(_vl, -60, _vr, 780, _sky_top, _sky_top, _sky_bot, _sky_bot, false);

// ---- Far skyline + cranes (slow parallax) ----
var _off = cam_x * 0.8;
draw_set_colour(make_colour_rgb(108, 115, 150));
for (var _i = 0; _i < array_length(far_layer); _i++) {
    var _bd = far_layer[_i];
    draw_rectangle(_bd.bx + _off, 720 - _bd.bh, _bd.bx + _bd.bw + _off, 780, false);
}
draw_set_colour(make_colour_rgb(92, 99, 134));
for (var _i = 0; _i < array_length(cranes); _i++) {
    var _cn = cranes[_i];
    var _cx = _cn.bx + _off;
    var _ty = 720 - _cn.bh;
    draw_line_width(_cx - 9, 780, _cx - 9, _ty, 4);
    draw_line_width(_cx + 9, 780, _cx + 9, _ty, 4);
    for (var _yy = _ty; _yy < 720; _yy += 36) {
        draw_line_width(_cx - 9, _yy, _cx + 9, _yy + 36, 2);
        draw_line_width(_cx + 9, _yy, _cx - 9, _yy + 36, 2);
    }
    draw_line_width(_cx - _cn.jib * 0.3, _ty, _cx + _cn.jib, _ty, 6);
    draw_line_width(_cx, _ty - 40, _cx + _cn.jib, _ty, 2);
    draw_line_width(_cx, _ty - 40, _cx, _ty, 4);
    draw_line_width(_cx + _cn.jib * 0.8, _ty, _cx + _cn.jib * 0.8, _ty + 90, 2);
}

// ---- Near skyline ----
_off = cam_x * 0.55;
draw_set_colour(make_colour_rgb(70, 76, 108));
for (var _i = 0; _i < array_length(near_layer); _i++) {
    var _bd = near_layer[_i];
    draw_rectangle(_bd.bx + _off, 720 - _bd.bh, _bd.bx + _bd.bw + _off, 780, false);
}

// ---- Tutorial hints ----
draw_set_halign(fa_center);
draw_set_colour(c_white);
draw_set_alpha(0.8);
for (var _i = 0; _i < array_length(global.hints); _i++) {
    var _hn = global.hints[_i];
    if (_hn.x > _vl - 300 && _hn.x < _vr + 300) draw_text_transformed(_hn.x, _hn.y, _hn.text, 1.6, 1.6, 0);
}
draw_set_alpha(1);
draw_set_halign(fa_left);

// ---- Wrecking balls ----
for (var _i = 0; _i < array_length(global.balls); _i++) {
    var _ball = global.balls[_i];
    if (_ball.px < _vl - 500 || _ball.px > _vr + 500) continue;
    draw_set_colour(_ink);
    draw_line_width(_ball.px, _ball.py, _ball.bx, _ball.by, 6);
    var _links = floor(_ball.len / 26);
    for (var _j = 1; _j < _links; _j++) {
        draw_circle(lerp(_ball.px, _ball.bx, _j / _links), lerp(_ball.py, _ball.by, _j / _links), 6, false);
    }
    draw_circle(_ball.bx, _ball.by, _ball.r, false);
    draw_set_colour(c_white);
    draw_set_alpha(0.55);
    draw_circle(_ball.bx, _ball.by, _ball.r, true);
    draw_set_alpha(1);
}

// ---- Ladders ----
for (var _i = 0; _i < array_length(global.ladders); _i++) {
    var _lad = global.ladders[_i];
    if (_lad.x < _vl || _lad.x > _vr) continue;
    draw_set_colour(make_colour_rgb(225, 228, 240));
    draw_line_width(_lad.x - 11, _lad.y1 - 6, _lad.x - 11, _lad.y2, 3);
    draw_line_width(_lad.x + 11, _lad.y1 - 6, _lad.x + 11, _lad.y2, 3);
    for (var _yy = _lad.y1 + 8; _yy < _lad.y2; _yy += 18) {
        draw_line_width(_lad.x - 11, _yy, _lad.x + 11, _yy, 3);
    }
}

// ---- Crushers ----
for (var _i = 0; _i < array_length(global.crushers); _i++) {
    var _cr = global.crushers[_i];
    if (_cr.x2 < _vl || _cr.x1 > _vr) continue;
    var _jx = _cr.warn ? random_range(-2, 2) : 0;
    var _block_b = _cr.cy - 18;
    var _block_t = _block_b - 52;

    // Danger lane markers.
    draw_set_colour(_red);
    draw_set_alpha(_cr.warn ? 0.7 : 0.22);
    draw_line_width(_cr.x1, _cr.cy, _cr.x1, _cr.y_down, 2);
    draw_line_width(_cr.x2, _cr.cy, _cr.x2, _cr.y_down, 2);
    draw_set_alpha(1);

    // Pistons and block.
    draw_set_colour(_ink);
    draw_line_width(_cr.x1 + 22 + _jx, -80, _cr.x1 + 22 + _jx, _block_t, 10);
    draw_line_width(_cr.x2 - 22 + _jx, -80, _cr.x2 - 22 + _jx, _block_t, 10);
    draw_rectangle(_cr.x1 + _jx, _block_t, _cr.x2 + _jx, _block_b, false);
    draw_set_colour(_yellow);
    draw_rectangle(_cr.x1 + _jx, _block_b - 18, _cr.x2 + _jx, _block_b - 4, false);
    draw_set_colour(_ink);
    for (var _xx = _cr.x1 + 6; _xx < _cr.x2 - 8; _xx += 20) {
        draw_line_width(_xx + _jx, _block_b - 4, _xx + 12 + _jx, _block_b - 18, 5);
    }
    // Spikes.
    draw_set_colour(c_white);
    var _count = max(1, floor((_cr.x2 - _cr.x1) / 26));
    var _sw    = (_cr.x2 - _cr.x1) / _count;
    for (var _j = 0; _j < _count; _j++) {
        var _x0 = _cr.x1 + _j * _sw + _jx;
        draw_triangle(_x0 + 2, _block_b, _x0 + _sw - 2, _block_b, _x0 + _sw * 0.5, _cr.cy, false);
    }
}

// ---- Floor spikes ----
for (var _i = 0; _i < array_length(global.spikes); _i++) {
    var _sp = global.spikes[_i];
    if (_sp.x2 < _vl || _sp.x1 > _vr) continue;
    draw_set_colour(_red);
    draw_set_alpha(0.16 + 0.05 * sin(age * 0.08));
    draw_rectangle(_sp.x1, _sp.y - 46, _sp.x2, _sp.y, false);
    draw_set_alpha(1);
    var _count = max(1, round((_sp.x2 - _sp.x1) / 22));
    var _sw    = (_sp.x2 - _sp.x1) / _count;
    for (var _j = 0; _j < _count; _j++) {
        var _x0 = _sp.x1 + _j * _sw;
        draw_triangle(_x0, _sp.y, _x0 + _sw, _sp.y, _x0 + _sw * 0.5, _sp.y - 22, false);
    }
}

// ---- Solids ----
for (var _i = 0; _i < array_length(global.solids); _i++) {
    var _s = global.solids[_i];
    if (_s.x2 < _vl || _s.x1 > _vr) continue;

    if (_s.kind == 1) {
        // Wooden crate (optionally on posts).
        if (_s.post_to > 0) {
            draw_set_colour(_ink);
            draw_line_width(_s.x1 + 14, _s.y2, _s.x1 + 14, _s.post_to, 8);
            draw_line_width(_s.x2 - 14, _s.y2, _s.x2 - 14, _s.post_to, 8);
        }
        draw_set_colour(make_colour_rgb(96, 78, 66));
        draw_rectangle(_s.x1, _s.y1, _s.x2, _s.y2, false);
        draw_set_colour(make_colour_rgb(56, 44, 38));
        draw_line_width(_s.x1 + 6, _s.y1 + 6, _s.x2 - 6, _s.y2 - 6, 5);
        draw_line_width(_s.x2 - 6, _s.y1 + 6, _s.x1 + 6, _s.y2 - 6, 5);
        draw_line_width(_s.x1 + 3, _s.y1 + 3, _s.x2 - 3, _s.y1 + 3, 6);
        draw_line_width(_s.x1 + 3, _s.y2 - 3, _s.x2 - 3, _s.y2 - 3, 6);
        draw_line_width(_s.x1 + 3, _s.y1, _s.x1 + 3, _s.y2, 6);
        draw_line_width(_s.x2 - 3, _s.y1, _s.x2 - 3, _s.y2, 6);
        draw_set_colour(c_white);
        draw_line_width(_s.x1, _s.y1, _s.x2, _s.y1, 2);
        continue;
    }

    draw_set_colour(_ink);
    draw_rectangle(_s.x1, _s.y1, _s.x2, _s.y2, false);

    // Cross-bracing on tall structures.
    if (_s.y2 - _s.y1 > 200) {
        draw_set_colour(make_colour_rgb(30, 33, 46));
        for (var _xx = _s.x1 + 20; _xx + 120 <= _s.x2 - 20; _xx += 160) {
            draw_line_width(_xx, _s.y1 + 40, _xx + 120, _s.y1 + 160, 6);
            draw_line_width(_xx + 120, _s.y1 + 40, _xx, _s.y1 + 160, 6);
        }
    }

    if (_s.kind == 2) {
        // Hazard-striped cap.
        draw_set_colour(_yellow);
        draw_rectangle(_s.x1, _s.y1, _s.x2, _s.y1 + 14, false);
        draw_set_colour(_ink);
        for (var _xx = _s.x1 + 4; _xx < _s.x2 - 10; _xx += 22) {
            draw_line_width(_xx, _s.y1 + 14, _xx + 12, _s.y1, 6);
        }
    }

    // White rim light on the edges.
    draw_set_colour(c_white);
    draw_line_width(_s.x1, _s.y1, _s.x2, _s.y1, 3);
    draw_set_alpha(0.5);
    draw_line_width(_s.x1, _s.y1, _s.x1, min(_s.y2, 780), 1);
    draw_line_width(_s.x2, _s.y1, _s.x2, min(_s.y2, 780), 1);
    if (_s.y2 < 780) draw_line_width(_s.x1, _s.y2, _s.x2, _s.y2, 1);
    draw_set_alpha(1);
}

// ---- Barrel hatches ----
for (var _i = 0; _i < array_length(global.spawners); _i++) {
    var _spw = global.spawners[_i];
    draw_set_colour(_ink);
    draw_rectangle(_spw.x - 8, _spw.y - 40, _spw.x + 46, _spw.y + BARREL_R, false);
    draw_set_colour(_yellow);
    draw_rectangle(_spw.x - 8, _spw.y - 40, _spw.x + 46, _spw.y - 30, false);
}

// ---- Barrels ----
for (var _i = 0; _i < array_length(global.barrels); _i++) {
    var _ba = global.barrels[_i];
    draw_set_colour(make_colour_rgb(150, 40, 52));
    draw_circle(_ba.x, _ba.y, BARREL_R, false);
    draw_set_colour(make_colour_rgb(95, 22, 32));
    draw_circle(_ba.x, _ba.y, BARREL_R - 7, true);
    draw_line_width(_ba.x - lengthdir_x(BARREL_R - 3, _ba.rot), _ba.y - lengthdir_y(BARREL_R - 3, _ba.rot),
                    _ba.x + lengthdir_x(BARREL_R - 3, _ba.rot), _ba.y + lengthdir_y(BARREL_R - 3, _ba.rot), 4);
    draw_line_width(_ba.x - lengthdir_x(BARREL_R - 3, _ba.rot + 90), _ba.y - lengthdir_y(BARREL_R - 3, _ba.rot + 90),
                    _ba.x + lengthdir_x(BARREL_R - 3, _ba.rot + 90), _ba.y + lengthdir_y(BARREL_R - 3, _ba.rot + 90), 4);
    draw_set_colour(c_white);
    draw_set_alpha(0.6);
    draw_circle(_ba.x, _ba.y, BARREL_R, true);
    draw_set_alpha(1);
}

// ---- Checkpoints ----
for (var _i = 0; _i < array_length(global.checkpoints); _i++) {
    var _cp = global.checkpoints[_i];
    var _cc = _cp.active ? make_colour_rgb(120, 230, 160) : make_colour_rgb(200, 204, 220);
    draw_set_colour(_cc);
    draw_line_width(_cp.x, _cp.y, _cp.x, _cp.y - 80, 4);
    draw_triangle(_cp.x, _cp.y - 80, _cp.x, _cp.y - 52, _cp.x + 30, _cp.y - 66, false);
}

// ---- Goal: glowing doorway and checkered flag ----
var _gx = global.goal.x;
var _gy = global.goal.y;
var _gold = make_colour_rgb(255, 196, 70);
var _pulse = 0.5 + 0.5 * sin(age * 0.07);
draw_set_colour(_gold);
for (var _j = 3; _j >= 1; _j--) {
    draw_set_alpha(0.07 + 0.04 * _pulse);
    draw_roundrect(_gx - 40 - _j * 9, _gy - 96 - _j * 9, _gx + 40 + _j * 9, _gy, false);
}
draw_set_alpha(1);
draw_set_colour(_ink);
draw_roundrect(_gx - 34, _gy - 90, _gx + 34, _gy, false);
draw_set_colour(_gold);
draw_line_width(_gx - 34, _gy, _gx - 34, _gy - 84, 5);
draw_line_width(_gx + 34, _gy, _gx + 34, _gy - 84, 5);
draw_line_width(_gx - 30, _gy - 90, _gx + 30, _gy - 90, 5);
// Flag.
draw_set_colour(c_white);
draw_line_width(_gx - 20, _gy - 90, _gx - 20, _gy - 190, 4);
for (var _fy = 0; _fy < 4; _fy++) {
    for (var _fx = 0; _fx < 5; _fx++) {
        draw_set_colour(((_fx + _fy) mod 2 == 0) ? c_white : _ink);
        var _wave = sin(age * 0.1 + _fx * 0.8) * 3;
        draw_rectangle(_gx - 18 + _fx * 13, _gy - 188 + _fy * 12 + _wave, _gx - 5 + _fx * 13, _gy - 176 + _fy * 12 + _wave, false);
    }
}

draw_set_colour(c_white);
