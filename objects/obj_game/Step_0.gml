age++;

if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());

var _enter = keyboard_check_pressed(vk_enter);
var _esc   = keyboard_check_pressed(vk_escape);

// ---- Particles ----
if (state != "pause") {
    for (var _i = array_length(particles) - 1; _i >= 0; _i--) {
        var _pt = particles[_i];
        _pt.pv += 0.25;
        _pt.px += _pt.ph;
        _pt.py += _pt.pv;
        _pt.life--;
        if (_pt.life <= 0) array_delete(particles, _i, 1);
    }
}

switch (state) {
    // -----------------------------------------------------------------
    case "title":
        if (_esc) game_end();
        if (_enter) start_run(1);
        for (var _i = 1; _i <= LEVEL_COUNT; _i++) {
            if (keyboard_check_pressed(ord(string(_i)))) start_run(_i);
        }
        cam_x = (global.level_w - 1280) * (0.5 + 0.5 * sin(age * 0.002 - pi / 2));
        break;

    // -----------------------------------------------------------------
    case "pause":
        if (_esc || _enter || keyboard_check_pressed(ord("P"))) state = "play";
        else if (keyboard_check_pressed(ord("Q"))) {
            instance_destroy(obj_player);
            state = "title";
        }
        break;

    // -----------------------------------------------------------------
    case "clear":
        clear_t++;
        if (clear_t > 30) {
            if (keyboard_check_pressed(ord("R"))) {
                total_time   -= level_time;
                total_deaths -= deaths;
                start_level(level);
            } else if (_enter) {
                if (level < LEVEL_COUNT) start_level(level + 1);
                else                     state = "win";
            }
        }
        break;

    // -----------------------------------------------------------------
    case "win":
        if (_enter || _esc) {
            instance_destroy(obj_player);
            state = "title";
        }
        break;

    // -----------------------------------------------------------------
    case "play":
        if (_esc || keyboard_check_pressed(ord("P"))) {
            state = "pause";
            break;
        }
        if (keyboard_check_pressed(ord("R"))) {
            start_level(level);
            break;
        }
        if (!instance_exists(obj_player)) break;

        level_time++;
        var _pl    = instance_find(obj_player, 0);
        var _alive = !_pl.dead;

        // Player hit box (slightly forgiving).
        var _l = _pl.x - PLAYER_HW + 2;
        var _r = _pl.x + PLAYER_HW - 2;
        var _t = _pl.y - _pl.box_h + 4;
        var _b = _pl.y - 2;
        var _kill = false;

        // ---- Spikes ----
        for (var _i = 0; _i < array_length(global.spikes); _i++) {
            var _sp = global.spikes[_i];
            if (_r > _sp.x1 + 4 && _l < _sp.x2 - 4 && _b > _sp.y - 16 && _t < _sp.y) _kill = true;
        }

        // ---- Wrecking balls ----
        for (var _i = 0; _i < array_length(global.balls); _i++) {
            var _ball = global.balls[_i];
            var _ang  = 270 + _ball.amp * sin(level_time * _ball.spd + _ball.phase);
            _ball.bx = _ball.px + lengthdir_x(_ball.len, _ang);
            _ball.by = _ball.py + lengthdir_y(_ball.len, _ang);
            if (box_hits_circle(_l, _t, _r, _b, _ball.bx, _ball.by, _ball.r - 4)) _kill = true;
        }

        // ---- Crushers: wait, shudder, slam, hold, rise ----
        for (var _i = 0; _i < array_length(global.crushers); _i++) {
            var _cr = global.crushers[_i];
            var _fr = ((level_time + _cr.phase) mod _cr.period) / _cr.period;
            var _k;
            if (_fr < 0.5)       _k = 0;
            else if (_fr < 0.57) _k = power((_fr - 0.5) / 0.07, 2);
            else if (_fr < 0.72) _k = 1;
            else                 _k = 1 - (_fr - 0.72) / 0.28;
            _cr.cy   = lerp(_cr.y_up, _cr.y_down, _k);
            _cr.warn = (_fr > 0.34 && _fr < 0.5);

            var _down_now = (_k >= 1);
            if (_down_now && !_cr.was_down) {
                fx_dust(_cr.x1 + 10, _cr.y_down, -1, 5);
                fx_dust(_cr.x2 - 10, _cr.y_down, 1, 5);
                if (abs((_cr.x1 + _cr.x2) * 0.5 - _pl.x) < 700) shake = max(shake, 5);
            }
            _cr.was_down = _down_now;

            if (_r > _cr.x1 + 3 && _l < _cr.x2 - 3 && _b > _cr.cy - 70 && _t < _cr.cy) _kill = true;
        }

        // ---- Barrel hatches ----
        for (var _i = 0; _i < array_length(global.spawners); _i++) {
            var _spw = global.spawners[_i];
            _spw.timer--;
            if (_spw.timer <= 0) {
                _spw.timer = _spw.interval;
                if (abs(_spw.x - _pl.x) < 1300) {
                    array_push(global.barrels, { x : _spw.x, y : _spw.y, vsp : 0, dir : _spw.dir, rot : 0 });
                }
            }
        }

        // ---- Barrels ----
        for (var _i = array_length(global.barrels) - 1; _i >= 0; _i--) {
            var _ba = global.barrels[_i];
            var _gone = false;

            _ba.x   += _ba.dir * 3.8;
            _ba.rot -= _ba.dir * 9;
            _ba.vsp  = min(_ba.vsp + 0.6, 14);
            _ba.y   += _ba.vsp;

            var _floor = solid_at(_ba.x - 10, _ba.y - BARREL_R, _ba.x + 10, _ba.y + BARREL_R);
            if (is_struct(_floor) && _ba.vsp >= 0 && _floor.y1 > _ba.y - 6) {
                _ba.y   = _floor.y1 - BARREL_R;
                _ba.vsp = 0;
            }
            // Smashes against walls.
            if (is_struct(solid_at(_ba.x - BARREL_R, _ba.y - BARREL_R + 4, _ba.x + BARREL_R, _ba.y + BARREL_R - 8))) _gone = true;
            if (_ba.y > 900) {
                array_delete(global.barrels, _i, 1);
                continue;
            }

            if (!_gone && _alive && box_hits_circle(_l, _t, _r, _b, _ba.x, _ba.y, BARREL_R)) {
                if (_pl.vsp > 0 && _pl.y < _ba.y - 2 && _pl.state != "climb") {
                    // Landed on top: bounce off it.
                    _pl.vsp    = -11.5;
                    _pl.coyote = 0;
                    _pl.on_ground = false;
                    if (_pl.state == "slide") {
                        _pl.state = "normal";
                        _pl.box_h = PLAYER_H;
                    }
                    shake = max(shake, 3);
                    _gone = true;
                } else {
                    _kill = true;
                }
            }

            if (_gone) {
                fx_burst(_ba.x, _ba.y, make_colour_rgb(170, 50, 60), 12, 6);
                array_delete(global.barrels, _i, 1);
            }
        }

        if (_kill && _alive) player_kill();

        if (!_pl.dead) {
            // ---- Checkpoints ----
            for (var _i = 0; _i < array_length(global.checkpoints); _i++) {
                var _cp = global.checkpoints[_i];
                if (!_cp.active && abs(_pl.x - _cp.x) < 34 && abs(_pl.y - _cp.y) < 90) {
                    _cp.active = true;
                    respawn_x  = _cp.x;
                    respawn_y  = _cp.y;
                    fx_burst(_cp.x, _cp.y - 70, make_colour_rgb(120, 230, 160), 14, 5);
                }
            }

            // ---- Goal ----
            if (abs(_pl.x - global.goal.x) < 34 && abs(_pl.y - global.goal.y) < 80) {
                finish_level();
            }
        }

        // ---- Camera: smooth follow with look-ahead ----
        var _target = _pl.x - 640 + _pl.facing * 110 + _pl.hsp * 12;
        _target = clamp(_target, 0, global.level_w - 1280);
        cam_x = lerp(cam_x, _target, _pl.dead ? 0.03 : 0.085);
        break;
}

// ---- Apply camera + shake ----
var _sx = 0;
var _sy = 0;
if (shake > 0.3) {
    _sx = random_range(-shake, shake);
    _sy = random_range(-shake, shake);
    if (state != "pause") shake *= 0.86;
} else {
    shake = 0;
}
camera_set_view_pos(view_camera[0], cam_x + _sx, _sy);
