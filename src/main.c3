module snake;

import std::io;
import raylib6::rl;

fn int main(String[] args)
{
    rl::init_window(1600, 1200, "Snake");
    defer rl::close_window();


    rl::set_target_fps(60);
    while(!rl::window_should_close()) {
        rl::begin_drawing();
        rl::clear_background(rl::DARKBLUE);
        rl::end_drawing();
    }
	return 0;
}
