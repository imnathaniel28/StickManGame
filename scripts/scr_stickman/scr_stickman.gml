/// Procedural stick figure rendering. No sprites: every pose is built from joint angles.
/// Angles are in degrees for a figure facing right (0 = forward, 90 = up, 270 = down)
/// and are mirrored automatically when the figure faces left.

/// @func stick_limb(x, y, angle1, len1, angle2, len2, facing, width)
/// @desc Draws a two-segment limb (thigh + shin, or upper arm + forearm) from a joint.
function stick_limb(_x, _y, _a1, _l1, _a2, _l2, _f, _w) {
    if (_f < 0) {
        _a1 = 180 - _a1;
        _a2 = 180 - _a2;
    }
    var _mx = _x + lengthdir_x(_l1, _a1);
    var _my = _y + lengthdir_y(_l1, _a1);
    var _ex = _mx + lengthdir_x(_l2, _a2);
    var _ey = _my + lengthdir_y(_l2, _a2);
    draw_line_width(_x, _y, _mx, _my, _w);
    draw_line_width(_mx, _my, _ex, _ey, _w);
    draw_circle(_mx, _my, _w * 0.5, false);
    draw_circle(_ex, _ey, _w * 0.5, false);
}

/// @func draw_stickman(x, y, facing, size, colour, pose, t, grow)
/// @desc Draws a stick figure whose feet stand at (x, y).
/// @param {Real}   x
/// @param {Real}   y
/// @param {Real}   facing    1 = right, -1 = left
/// @param {Real}   size      scale multiplier
/// @param {Constant.Color} colour
/// @param {String} pose      idle | run | jump | fall | slide | climb | wall
/// @param {Real}   t         animation clock (run / climb cycle phase, idle frame counter)
/// @param {Real}   grow      extra line thickness; draw once with grow > 0 for an outline
function draw_stickman(_x, _y, _f, _s, _col, _pose, _t, _grow) {
    var _w     = max(2, 5 * _s) + _grow;
    var _leg   = 15 * _s;
    var _arm   = 12 * _s;
    var _torso = 22 * _s;
    var _head  = 9 * _s + _grow * 0.5;

    draw_set_colour(_col);

    // Sliding: low to the ground, feet first.
    if (_pose == "slide") {
        var _hx = _x - 4 * _s * _f;
        var _hy = _y - 8 * _s;
        var _nx = _x - 22 * _s * _f;
        var _ny = _y - 19 * _s;
        draw_line_width(_hx, _hy, _x + 20 * _s * _f, _y - 3 * _s, _w);                  // leading leg
        draw_circle(_x + 20 * _s * _f, _y - 3 * _s, _w * 0.5, false);
        draw_line_width(_hx, _hy, _x + 6 * _s * _f, _y - 17 * _s, _w);                  // bent leg
        draw_line_width(_x + 6 * _s * _f, _y - 17 * _s, _x + 13 * _s * _f, _y - 5 * _s, _w);
        draw_line_width(_hx, _hy, _nx, _ny, _w);                                        // torso
        draw_line_width(_nx, _ny, _x - 12 * _s * _f, _y - 5 * _s, _w);                  // bracing arm
        draw_line_width(_nx, _ny, _x - 34 * _s * _f, _y - 12 * _s, _w);                 // trailing arm
        draw_circle(_x - 28 * _s * _f, _y - 26 * _s, _head, false);
        return;
    }

    // Default (idle) joint angles. 1 = rear limb, 2 = front limb.
    var _lean = 0;      // torso tilt towards the facing direction
    var _drop = 0;      // how far the hips sink
    var _t1 = 262, _s1 = 268;   // rear thigh / shin
    var _t2 = 278, _s2 = 272;   // front thigh / shin
    var _u1 = 252, _f1 = 280;   // rear upper arm / forearm
    var _u2 = 288, _f2 = 305;   // front upper arm / forearm
    var _sw, _cw;

    switch (_pose) {
        case "idle":
            _drop = 1 + sin(_t * 0.08) * 1.2;
            _u1 += sin(_t * 0.08) * 3;
            _u2 -= sin(_t * 0.08) * 3;
            break;

        case "run":
            _sw = sin(_t);
            _cw = cos(_t);
            _lean = 16;
            _drop = 2 + abs(_cw) * 2;
            _t1 = 270 + _sw * 50;
            _s1 = _t1 - (36 + 30 * _cw);
            _t2 = 270 - _sw * 50;
            _s2 = _t2 - (36 - 30 * _cw);
            _u1 = 270 - _sw * 58;
            _f1 = _u1 + 75;
            _u2 = 270 + _sw * 58;
            _f2 = _u2 + 75;
            break;

        case "jump":        // rising: stretched out
            _lean = 14;
            _t1 = 240; _s1 = 205;
            _t2 = 318; _s2 = 262;
            _u1 = 200; _f1 = 165;
            _u2 = 30;  _f2 = 55;
            break;

        case "fall":        // dropping: legs trail, arms up
            _lean = 4;
            _t1 = 252; _s1 = 232;
            _t2 = 296; _s2 = 262;
            _u1 = 150; _f1 = 110;
            _u2 = 35;  _f2 = 75;
            break;

        case "climb":
            _sw = sin(_t);
            _t1 = 300 - _sw * 26; _s1 = _t1 - 72;
            _t2 = 300 + _sw * 26; _s2 = _t2 - 72;
            _u1 = 52 + _sw * 22;  _f1 = 84;
            _u2 = 52 - _sw * 22;  _f2 = 84;
            break;

        case "wall":        // clinging to a wall in front
            _lean = -6;
            _t1 = 284; _s1 = 244;
            _t2 = 316; _s2 = 250;
            _u1 = 318; _f1 = 350;
            _u2 = 58;  _f2 = 88;
            break;
    }

    // Skeleton anchor points.
    var _hx = _x;
    var _hy = _y - _leg * 2 + (1 + _drop) * _s;
    var _ta = 90 - _lean;
    if (_f < 0) _ta = 180 - _ta;
    var _nx = _hx + lengthdir_x(_torso, _ta);
    var _ny = _hy + lengthdir_y(_torso, _ta);

    // Rear limbs, torso, front limbs, head.
    stick_limb(_hx, _hy, _t1, _leg, _s1, _leg, _f, _w);
    stick_limb(_nx, _ny, _u1, _arm, _f1, _arm, _f, _w);
    draw_line_width(_hx, _hy, _nx, _ny, _w);
    stick_limb(_hx, _hy, _t2, _leg, _s2, _leg, _f, _w);
    stick_limb(_nx, _ny, _u2, _arm, _f2, _arm, _f, _w);
    draw_circle(_nx + lengthdir_x(_head + 1, _ta), _ny + lengthdir_y(_head + 1, _ta), _head, false);
}
