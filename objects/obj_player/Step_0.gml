if (obj_game.state != "play") exit;

// ---- Dead: wait, then respawn at the last checkpoint ----
if (dead) {
    dead_t++;
    if (dead_t > 40) {
        x = obj_game.respawn_x;
        y = obj_game.respawn_y;
        hsp = 0;
        vsp = 0;
        state  = "normal";
        box_h  = PLAYER_H;
        dead   = false;
        safe_t = 45;
        coyote = 0; jump_buf = 0; wall_coyote = 0; lock_t = 0; slide_cd = 0; grab_cd = 0;
        wall_sliding = false;
        trail = [];
    }
    exit;
}

age++;
if (safe_t > 0)   safe_t--;
if (slide_cd > 0) slide_cd--;
if (grab_cd > 0)  grab_cd--;
if (jump_buf > 0) jump_buf--;

// ---- Input ----
var _left  = keyboard_check(vk_left)  || keyboard_check(ord("A"));
var _right = keyboard_check(vk_right) || keyboard_check(ord("D"));
var _up    = keyboard_check(vk_up)    || keyboard_check(ord("W"));
var _down  = keyboard_check(vk_down)  || keyboard_check(ord("S"));
var _move  = _right - _left;

var _up_p      = keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"));
var _space_p   = keyboard_check_pressed(vk_space);
var _jump_held = keyboard_check(vk_space) || _up;
var _interact  = keyboard_check(ord("E"));
var _slide_p   = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || keyboard_check_pressed(vk_shift);

// =====================================================================
if (state == "mantle") {
    // Short eased hop from the top of a ladder onto the ledge.
    mantle_t++;
    var _k = clamp(mantle_t / 9, 0, 1);
    _k = _k * _k * (3 - 2 * _k);
    x = lerp(mx0, mx1, _k);
    y = lerp(my0, my1, 1 - (1 - _k) * (1 - _k));
    if (mantle_t >= 9) {
        state = "normal";
        hsp = 0;
        vsp = 0;
        on_ground = true;
        coyote = 6;
    }
}
// =====================================================================
else if (state == "climb") {
    var _lad = ladder;
    var _cv  = (_down - _up) * 3.8;
    x = lerp(x, _lad.x, 0.3);
    y += _cv;
    anim_t += abs(_cv) * 0.07;
    facing = _lad.side;
    wall_sliding = false;

    if (_space_p) {
        // Leap off the ladder.
        state   = "normal";
        vsp     = -10.5;
        hsp     = _move * run_speed;
        if (_move != 0) facing = _move;
        grab_cd = 16;
        jump_buf = 0;
    } else if (y <= _lad.y1 + 2) {
        // Reached the top: step onto the ledge.
        state    = "mantle";
        mantle_t = 0;
        mx0 = x;                    my0 = y;
        mx1 = _lad.x + _lad.side * 38;  my1 = _lad.y1;
    } else if (y >= _lad.y2) {
        // Reached the bottom.
        y = _lad.y2;
        if (_down || _move != 0) {
            state   = "normal";
            grab_cd = 10;
        }
    }
}
// =====================================================================
else {
    var _was_ground = on_ground;
    var _started_climb = false;

    // ---- Grab a ladder ----
    var _lad = ladder_at(x, y, box_h);
    if (is_struct(_lad)) {
        if (state == "normal" && grab_cd <= 0 && (_up || _interact) && y > _lad.y1 + 10) {
            state  = "climb";
            ladder = _lad;
            hsp = 0;
            vsp = 0;
            _started_climb = true;
        }
    } else if (_up_p) {
        jump_buf = 8;               // W / Up doubles as jump away from ladders
    }
    if (_space_p) jump_buf = 8;

    if (!_started_climb) {
        // Is there headroom to stand up?
        var _can_stand = (state != "slide") || !is_struct(solid_at(x - PLAYER_HW, y - PLAYER_H, x + PLAYER_HW, y - SLIDE_H));

        // ---- Start a slide ----
        if (state == "normal" && _slide_p && on_ground && slide_cd <= 0) {
            state   = "slide";
            slide_t = 28;
            box_h   = SLIDE_H;
            if (_move != 0) facing = _move;
            hsp = facing * max(abs(hsp) + 2.5, 9);
            fx_dust(x, y, -facing, 6);
        }

        // ---- Horizontal control ----
        if (state == "slide") {
            slide_t--;
            if (_can_stand) {
                hsp = approach(hsp, 0, 0.13);
                if (slide_t <= 0 || abs(hsp) < 2.2 || !on_ground) {
                    state    = "normal";
                    box_h    = PLAYER_H;
                    slide_cd = 10;
                }
            } else {
                // Stuck under something low: keep scooting until clear.
                if (_move != 0) facing = _move;
                if (abs(hsp) < 3.4 || sign(hsp) != facing) hsp = approach(hsp, facing * 3.4, 0.6);
                else                                       hsp = approach(hsp, 0, 0.13);
            }
            if (on_ground && (age mod 4) == 0) fx_dust(x - facing * 10, y, -facing, 1);
        } else {
            var _acc = on_ground ? ground_accel : air_accel;
            if (lock_t > 0) {
                lock_t--;
                _acc = 0.1;
            } else if (_move != 0) {
                facing = _move;
            }
            if (_move != 0) {
                if (hsp != 0 && sign(hsp) != _move) _acc *= ground_turn;
                hsp = approach(hsp, _move * run_speed, _acc);
            } else {
                hsp = approach(hsp, 0, on_ground ? ground_stop : air_stop);
            }
        }

        // ---- Walls ----
        wall_dir = 0;
        wall_sliding = false;
        if (state == "normal" && !on_ground) {
            if (is_struct(solid_at(x + PLAYER_HW, y - box_h + 8, x + PLAYER_HW + 2, y - 8)))      wall_dir = 1;
            else if (is_struct(solid_at(x - PLAYER_HW - 2, y - box_h + 8, x - PLAYER_HW, y - 8))) wall_dir = -1;
        }
        if (wall_dir != 0) {
            wall_coyote = 7;
            wall_last   = wall_dir;
        } else if (wall_coyote > 0) {
            wall_coyote--;
        }

        // ---- Gravity (variable jump height + apex hang) ----
        var _g = grav_fall;
        if (vsp < 0) _g = _jump_held ? grav_rise : grav_cut;
        if (_jump_held && abs(vsp) < 1.5) _g = grav_apex;
        vsp = min(vsp + _g, max_fall);

        if (wall_dir != 0 && _move == wall_dir && vsp > 0) {
            wall_sliding = true;
            vsp = min(vsp, wall_slide_speed);
            facing = wall_dir;
            if ((age mod 5) == 0) fx_dust(x + wall_dir * PLAYER_HW, y - 20, 0, 1);
        }

        // ---- Jump / wall jump (buffered, with coyote time) ----
        if (jump_buf > 0 && _can_stand) {
            if (coyote > 0) {
                if (state == "slide") {
                    state = "normal";
                    box_h = PLAYER_H;
                    slide_cd = 10;
                }
                vsp = -jump_speed;
                coyote   = 0;
                jump_buf = 0;
                fx_dust(x, y, 0, 5);
            } else if (wall_coyote > 0 && state == "normal") {
                vsp = -wall_jump_y;
                hsp = -wall_last * wall_jump_x;
                facing = -wall_last;
                lock_t = 9;
                wall_coyote = 0;
                jump_buf = 0;
                wall_sliding = false;
                fx_dust(x + wall_last * PLAYER_HW, y - 24, -wall_last, 5);
            }
        }

        // ---- Move and collide: X then Y ----
        var _dirx = sign(hsp);
        x += hsp;
        var _s = solid_at(x - PLAYER_HW, y - box_h, x + PLAYER_HW, y);
        var _guard = 0;
        while (is_struct(_s) && _dirx != 0 && _guard < 4) {
            x = (_dirx > 0) ? _s.x1 - PLAYER_HW : _s.x2 + PLAYER_HW;
            hsp = 0;
            _s = solid_at(x - PLAYER_HW, y - box_h, x + PLAYER_HW, y);
            _guard++;
        }

        var _fall_speed = vsp;
        on_ground = false;
        y += vsp;
        _s = solid_at(x - PLAYER_HW, y - box_h, x + PLAYER_HW, y);
        if (is_struct(_s)) {
            if (vsp >= 0) {
                y = _s.y1;
                on_ground = true;
            } else {
                y = _s.y2 + box_h;      // bumped head
            }
            vsp = 0;
        }

        x = clamp(x, PLAYER_HW, global.level_w - PLAYER_HW);

        // ---- Ground bookkeeping ----
        if (on_ground) {
            coyote = 7;
            wall_coyote = 0;
            if (!_was_ground && _fall_speed > 4) fx_dust(x, y, 0, 3 + floor(_fall_speed * 0.4));
            anim_t += abs(hsp) * 0.062;
        } else if (coyote > 0) {
            coyote--;
        }

        // Fell out of the world.
        if (y > 860) {
            safe_t = 0;
            player_kill();
        }
    }
}

// ---- Motion trail ----
array_push(trail, { tx : x, ty : y - box_h * 0.55 });
if (array_length(trail) > 10) array_delete(trail, 0, 1);
