/// Game controller: level flow, hazards, camera, particles and HUD.
randomize();
game_set_speed(60, gamespeed_fps);
display_set_gui_size(1280, 720);
depth = 100;                        // draw the world behind the player

state  = "title";                   // title | play | pause | clear | win
age    = 0;
shake  = 0;
cam_x  = 0;
particles = [];

level      = 1;
level_time = 0;                     // frames
deaths     = 0;
total_time = 0;
total_deaths = 0;
clear_t    = 0;
new_best   = false;
respawn_x  = 0;
respawn_y  = 0;

// Best time per level (frames, 0 = not set yet).
best = array_create(LEVEL_COUNT + 1, 0);
ini_open("girder_rush.ini");
for (var _i = 1; _i <= LEVEL_COUNT; _i++) best[_i] = ini_read_real("best", "level" + string(_i), 0);
ini_close();

level_load(1);                      // so the title screen has a backdrop

// Parallax skyline.
far_layer  = [];
near_layer = [];
cranes     = [];
var _bx = -40;
while (_bx < 3200) {
    var _bw = irandom_range(70, 150);
    array_push(far_layer, { bx : _bx, bw : _bw, bh : irandom_range(140, 420) });
    _bx += _bw + irandom_range(10, 60);
}
_bx = -40;
while (_bx < 3600) {
    var _bw = irandom_range(90, 190);
    array_push(near_layer, { bx : _bx, bw : _bw, bh : irandom_range(80, 300) });
    _bx += _bw + irandom_range(30, 140);
}
for (var _i = 0; _i < 6; _i++) {
    array_push(cranes, { bx : 250 + _i * 520 + irandom_range(-80, 80), bh : irandom_range(430, 560), jib : choose(-1, 1) * irandom_range(180, 280) });
}

/// Loads level _n and drops the player at its start.
start_level = function(_n) {
    level = _n;
    level_load(_n);
    instance_destroy(obj_player);
    instance_create_depth(global.spawn.x, global.spawn.y, -10, obj_player);
    respawn_x  = global.spawn.x;
    respawn_y  = global.spawn.y;
    level_time = 0;
    deaths     = 0;
    particles  = [];
    shake      = 0;
    cam_x      = clamp(global.spawn.x - 500, 0, global.level_w - 1280);
    state      = "play";
};

/// Starts a full run from level _n.
start_run = function(_n) {
    total_time   = 0;
    total_deaths = 0;
    start_level(_n);
};

/// Called when the player touches the goal.
finish_level = function() {
    state   = "clear";
    clear_t = 0;
    total_time   += level_time;
    total_deaths += deaths;
    new_best = (best[level] == 0 || level_time < best[level]);
    if (new_best) {
        best[level] = level_time;
        ini_open("girder_rush.ini");
        ini_write_real("best", "level" + string(level), level_time);
        ini_close();
    }
    fx_burst(global.goal.x, global.goal.y - 50, make_colour_rgb(255, 200, 80), 40, 9);
};
