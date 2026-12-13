/// Shared helpers: collision queries, effects and small utilities.

#macro PLAYER_HW   10       // half width of the player's collision box
#macro PLAYER_H    58       // standing height
#macro SLIDE_H     28       // height while sliding
#macro BARREL_R    22

/// @func approach(value, target, amount)
/// @desc Moves value towards target by amount without overshooting.
function approach(_value, _target, _amount) {
    if (_value < _target) return min(_value + _amount, _target);
    return max(_value - _amount, _target);
}

/// @func solid_at(left, top, right, bottom)
/// @desc Returns the first solid block overlapping the rectangle, or undefined.
function solid_at(_l, _t, _r, _b) {
    var _n = array_length(global.solids);
    for (var _i = 0; _i < _n; _i++) {
        var _s = global.solids[_i];
        if (_r > _s.x1 && _l < _s.x2 && _b > _s.y1 && _t < _s.y2) return _s;
    }
    return undefined;
}

/// @func ladder_at(x, y, height)
/// @desc Returns the ladder a body with feet at (x, y) is touching, or undefined.
function ladder_at(_x, _y, _h) {
    var _n = array_length(global.ladders);
    for (var _i = 0; _i < _n; _i++) {
        var _lad = global.ladders[_i];
        if (abs(_x - _lad.x) < 24 && _y > _lad.y1 && _y - _h < _lad.y2) return _lad;
    }
    return undefined;
}

/// @func box_hits_circle(left, top, right, bottom, cx, cy, radius)
function box_hits_circle(_l, _t, _r, _b, _cx, _cy, _cr) {
    return point_distance(clamp(_cx, _l, _r), clamp(_cy, _t, _b), _cx, _cy) < _cr;
}

/// @func fx_burst(x, y, colour, count, speed)
/// @desc Spawns a spray of short-lived particles handled by obj_game.
function fx_burst(_x, _y, _col, _count, _speed) {
    if (!instance_exists(obj_game)) return;
    repeat (_count) {
        var _dir = random(360);
        var _spd = random_range(_speed * 0.25, _speed);
        array_push(obj_game.particles, {
            px   : _x,
            py   : _y,
            ph   : lengthdir_x(_spd, _dir),
            pv   : lengthdir_y(_spd, _dir) - 1,
            life : irandom_range(14, 30),
            col  : _col
        });
    }
}

/// @func fx_dust(x, y, direction, count)
/// @desc Low puff of dust kicked along the ground (direction: -1, 0 or 1).
function fx_dust(_x, _y, _dir, _count) {
    if (!instance_exists(obj_game)) return;
    repeat (_count) {
        array_push(obj_game.particles, {
            px   : _x + random_range(-6, 6),
            py   : _y - random(4),
            ph   : _dir * random_range(0.5, 2.5) + random_range(-1, 1),
            pv   : -random_range(0.3, 1.6),
            life : irandom_range(10, 20),
            col  : c_white
        });
    }
}

/// @func player_kill()
/// @desc Kills the player (if alive); obj_player respawns itself at the last checkpoint.
function player_kill() {
    with (obj_player) {
        if (dead || safe_t > 0) continue;
        dead   = true;
        dead_t = 0;
        fx_burst(x, y - 30, c_white, 14, 7);
        fx_burst(x, y - 30, make_colour_rgb(20, 20, 28), 18, 8);
        obj_game.shake = 10;
        obj_game.deaths++;
    }
}

/// @func time_str(frames)
/// @desc Formats a frame count (60 fps) as MM:SS.CC
function time_str(_frames) {
    var _cs = floor(_frames * 100 / 60);
    var _m  = string_replace_all(string_format(_cs div 6000, 2, 0), " ", "0");
    var _s  = string_replace_all(string_format((_cs div 100) mod 60, 2, 0), " ", "0");
    var _c  = string_replace_all(string_format(_cs mod 100, 2, 0), " ", "0");
    return _m + ":" + _s + "." + _c;
}
