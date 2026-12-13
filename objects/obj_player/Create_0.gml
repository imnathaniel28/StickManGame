/// Player state. (x, y) is the point between the feet.
state = "normal";       // normal | slide | climb | mantle
dead   = false;
dead_t = 0;
safe_t = 30;            // brief protection after (re)spawning
age    = 0;

hsp = 0;
vsp = 0;
facing    = 1;
box_h     = PLAYER_H;
on_ground = false;

// ---- Feel tuning ----
run_speed    = 6.6;
ground_accel = 0.9;     // per frame towards run speed
ground_turn  = 1.7;     // extra authority when reversing
ground_stop  = 0.7;
air_accel    = 0.5;
air_stop     = 0.22;
jump_speed   = 12.4;
grav_rise    = 0.5;     // while holding jump
grav_cut     = 1.4;     // jump released early -> short hop
grav_apex    = 0.3;     // brief hang time at the top
grav_fall    = 0.8;
max_fall     = 16;
wall_slide_speed = 2.6;
wall_jump_x  = 7.2;
wall_jump_y  = 11.6;

// ---- Forgiveness timers (frames) ----
coyote      = 0;        // can still jump shortly after leaving a ledge
jump_buf    = 0;        // jump pressed slightly before landing still counts
wall_coyote = 0;        // can still wall-jump shortly after leaving a wall
wall_last   = 0;        // side of the last wall touched
wall_dir    = 0;
wall_sliding = false;
lock_t      = 0;        // reduced air control right after a wall jump

slide_t  = 0;
slide_cd = 0;

ladder  = undefined;
grab_cd = 0;
mantle_t = 0;
mx0 = 0; my0 = 0; mx1 = 0; my1 = 0;

anim_t = 0;
trail  = [];
