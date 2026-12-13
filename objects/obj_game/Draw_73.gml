/// Draw End: particles on top of everything in the world.
for (var _i = 0; _i < array_length(particles); _i++) {
    var _pt = particles[_i];
    draw_set_alpha(clamp(_pt.life / 12, 0, 1) * 0.9);
    draw_set_colour(_pt.col);
    draw_circle(_pt.px, _pt.py, 2.5, false);
}
draw_set_alpha(1);
draw_set_colour(c_white);
