module snake;

import game;
import raylib6::rl;


fn void main()
{
    rl::init_window(game::SCREEN_WIDTH, game::SCREEN_HEIGHT, "Snake");
    defer rl::close_window();


    Game state;
    state.init();

    rl::set_target_fps(60);
    while(!rl::window_should_close())
    {
        update_draw_frame(&state);
    }
}

fn void update_draw_frame(Game* state)
{
    game::update_game(state);
    game::draw_game(state);
}


