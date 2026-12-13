/// Level data. Levels are built from code with the lv_* helpers below, so adding
/// a level means adding a case to level_load() and bumping LEVEL_COUNT.
///
/// Coordinates: y grows downward, the view is 1280 x 720, and a platform's
/// "top" is the y its walkable surface sits at. Jump reach is roughly 150 px
/// up and 250 px across; anything taller needs a ladder or a wall jump.

#macro LEVEL_COUNT 3

/// Solid block. kind: 0 = steel structure, 1 = wooden crate, 2 = hazard-striped block.
function lv_solid(_x1, _y1, _x2, _y2, _kind = 0) {
    array_push(global.solids, { x1 : _x1, y1 : _y1, x2 : _x2, y2 : _y2, kind : _kind, post_to : 0 });
}

/// Crate standing on posts that reach down to y = post_to (0 = no posts).
function lv_crate(_x1, _y1, _x2, _y2, _post_to = 0) {
    array_push(global.solids, { x1 : _x1, y1 : _y1, x2 : _x2, y2 : _y2, kind : 1, post_to : _post_to });
}

/// Ladder centred on x. side = 1 if the ledge it leads to is on the right, -1 if on the left.
function lv_ladder(_x, _y_top, _y_bottom, _side) {
    array_push(global.ladders, { x : _x, y1 : _y_top, y2 : _y_bottom, side : _side });
}

/// Row of floor spikes whose base sits at y.
function lv_spikes(_x1, _x2, _y) {
    array_push(global.spikes, { x1 : _x1, x2 : _x2, y : _y });
}

/// Wrecking ball swinging from a pivot. amp = swing in degrees, spd = radians per frame.
function lv_ball(_px, _py, _len, _amp, _spd, _phase) {
    array_push(global.balls, { px : _px, py : _py, len : _len, amp : _amp, spd : _spd, phase : _phase, bx : _px, by : _py + _len, r : 44 });
}

/// Spiked crusher. y_up / y_down are where the spike tips rest and where they slam to.
function lv_crusher(_x1, _x2, _y_up, _y_down, _period, _phase) {
    array_push(global.crushers, { x1 : _x1, x2 : _x2, y_up : _y_up, y_down : _y_down, period : _period, phase : _phase, cy : _y_up, warn : false, was_down : false });
}

/// Hatch that releases rolling barrels. (x, y) is the barrel centre; dir = -1 rolls left.
function lv_spawner(_x, _y, _dir, _interval) {
    array_push(global.spawners, { x : _x, y : _y, dir : _dir, interval : _interval, timer : 30 });
}

function lv_checkpoint(_x, _y) {
    array_push(global.checkpoints, { x : _x, y : _y, active : false });
}

function lv_hint(_x, _y, _text) {
    array_push(global.hints, { x : _x, y : _y, text : _text });
}

/// @func level_load(index)
/// @desc Fills the global level arrays for level 1..LEVEL_COUNT.
function level_load(_n) {
    global.solids      = [];
    global.ladders     = [];
    global.spikes      = [];
    global.balls       = [];
    global.crushers    = [];
    global.spawners    = [];
    global.barrels     = [];
    global.checkpoints = [];
    global.hints       = [];

    switch (_n) {
        // ------------------------------------------------------------------
        case 1:
            global.level_name = "The Scrapyard";
            global.level_w    = 3700;
            global.spawn      = { x : 120,  y : 560 };
            global.goal       = { x : 3550, y : 380 };

            // Start, first spike pit.
            lv_solid(0, 560, 700, 900);
            lv_hint(300, 400, "A / D  to run      SPACE  to jump");
            lv_solid(700, 640, 860, 900);
            lv_spikes(700, 860, 640);

            // Crate hop, then a beam to slide under.
            lv_solid(860, 560, 1500, 900);
            lv_crate(1080, 480, 1160, 560);
            lv_solid(1300, 380, 1420, 524, 2);
            lv_hint(1360, 340, "S / SHIFT  to slide");

            // Step up and a ladder to the high deck.
            lv_solid(1500, 470, 2000, 900);
            lv_solid(2000, 300, 2500, 900);
            lv_ladder(1975, 300, 470, 1);
            lv_hint(1840, 250, "E / W  to climb");

            // Drop past a second pit.
            lv_solid(2500, 640, 2650, 900);
            lv_spikes(2500, 2650, 640);
            lv_solid(2650, 560, 3000, 900);
            lv_checkpoint(2720, 560);

            // Wall-jump shaft up to the finish.
            lv_solid(2800, 60, 2860, 470);
            lv_solid(3000, 200, 3100, 900);
            lv_hint(2930, 520, "Jump wall to wall");
            lv_solid(3100, 380, 3700, 900);
            break;

        // ------------------------------------------------------------------
        case 2:
            global.level_name = "The Docks";
            global.level_w    = 4000;
            global.spawn      = { x : 100,  y : 560 };
            global.goal       = { x : 3850, y : 380 };

            // A low wrecking ball: time it or slide beneath it.
            lv_solid(0, 560, 1100, 900);
            lv_ball(700, 60, 420, 45, 0.035, 0);
            lv_hint(230, 400, "Slide under the swing");

            // Wide spike pit with a crate as a stepping stone.
            lv_solid(1100, 640, 1460, 900);
            lv_spikes(1100, 1460, 640);
            lv_crate(1240, 470, 1330, 540, 640);

            // Barrel run: hop them or bounce off their tops.
            lv_solid(1460, 560, 2300, 900);
            lv_spawner(2200, 538, -1, 150);
            lv_hint(1700, 400, "Barrels: land on top to bounce");
            lv_solid(2300, 380, 3000, 900);
            lv_ladder(2275, 380, 560, 1);
            lv_checkpoint(2440, 380);

            // Twin crushers.
            lv_crusher(2600, 2720, 200, 380, 150, 0);
            lv_crusher(2820, 2940, 200, 380, 150, 75);

            // Island hop under a high wrecking ball.
            lv_solid(3200, 380, 3300, 900);
            lv_ball(3250, -40, 300, 50, 0.04, 1.5);
            lv_solid(3480, 380, 4000, 900);
            break;

        // ------------------------------------------------------------------
        default:
            global.level_name = "The Construction Site";
            global.level_w    = 4400;
            global.spawn      = { x : 100,  y : 520 };
            global.goal       = { x : 4300, y : 250 };

            // Wrecking ball over a spike pit, crate in the middle.
            lv_solid(0, 520, 420, 900);
            lv_ball(520, -60, 400, 50, 0.036, 0);
            lv_solid(420, 640, 860, 900);
            lv_spikes(420, 860, 640);
            lv_crate(560, 450, 700, 540, 640);

            // Ladder up to a block guarded by a crusher.
            lv_solid(860, 560, 980, 900);
            lv_solid(980, 360, 1120, 900, 2);
            lv_ladder(955, 360, 560, 1);
            lv_crusher(1030, 1110, 150, 360, 160, 0);

            // Barrels rolling in from the right.
            lv_solid(1120, 460, 1480, 900);
            lv_spawner(1420, 438, -1, 140);
            lv_solid(1480, 400, 1600, 900);
            lv_checkpoint(1540, 400);

            // Pillar hop under another ball.
            lv_solid(1780, 400, 1840, 900);
            lv_ball(1810, -100, 380, 50, 0.04, 0);
            lv_solid(2020, 400, 2560, 900);

            // Slide under the beam, then wall-jump the shaft.
            lv_solid(2200, 220, 2340, 364, 2);
            lv_solid(2360, -40, 2420, 310);
            lv_solid(2560, 120, 2660, 900);

            // Crusher corridor.
            lv_solid(2660, 300, 3300, 900);
            lv_checkpoint(2700, 300);
            lv_crusher(2780, 2880, 120, 300, 150, 0);
            lv_crusher(2980, 3080, 120, 300, 150, 50);
            lv_crusher(3160, 3260, 120, 300, 150, 100);

            // Barrel gauntlet and the final ladder.
            lv_solid(3300, 420, 3900, 900);
            lv_spawner(3800, 398, -1, 120);
            lv_solid(3900, 250, 4400, 900);
            lv_ladder(3875, 250, 420, 1);

            // One last swing in front of the flag.
            lv_ball(4050, -150, 350, 30, 0.04, 0);
            break;
    }
}
