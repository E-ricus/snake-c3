module snake;

import raylib6::rl;

const SNAKE_LENGTH = 256;
const SQUARE_SIZE = 31;

const int SCREEN_WIDTH = 1600;
const int SCREEN_HEIGHT = 900;

struct Snake 
{
    rl::RLVector2 position;
    rl::RLVector2 size;
    rl::RLVector2 speed;
    rl::RLColor color;
}

struct Food 
{
    rl::RLVector2 position;
    rl::RLVector2 size;
    bool active;
    rl::RLColor color;
}

fn void Food.random(Food* self, rl::RLVector2 offset)
{
    float pos_x = (float)rl::get_random_value(0, (SCREEN_WIDTH/SQUARE_SIZE) - 1) * SQUARE_SIZE + offset.x/2;
    float pos_y = (float)rl::get_random_value(0, (SCREEN_HEIGHT/SQUARE_SIZE) - 1) * SQUARE_SIZE + offset.y/2;
    self.position = {pos_x, pos_y};
}

struct Game 
{
    int frames_counter;
    bool game_over;
    bool pause;

    Food fruit;
    Snake[SNAKE_LENGTH] snake;
    rl::RLVector2[SNAKE_LENGTH] snake_position;
    bool allow_move;
    rl::RLVector2 offset;
    int counter_tail;
    
}
fn void Game.init(Game* self)
{
    // Set all to zeros
    *self = {};

    self.counter_tail = 1;
    
    self.offset.x = SCREEN_WIDTH%SQUARE_SIZE;
    self.offset.y = SCREEN_HEIGHT%SQUARE_SIZE;

    for (int i = 0; i < SNAKE_LENGTH; i++)
    {
        self.snake[i].position = { self.offset.x/2, self.offset.y/2 };
        self.snake[i].size = { SQUARE_SIZE, SQUARE_SIZE };
        self.snake[i].speed = { SQUARE_SIZE, 0 };

        self.snake[i].color = i == 0 ? rl::DARKBLUE: rl::BLUE;
    }
    
    self.fruit.size = {SQUARE_SIZE, SQUARE_SIZE};
    self.fruit.color = rl::SKYBLUE;
}

fn void main(String[] args)
{
    rl::init_window(SCREEN_WIDTH, SCREEN_HEIGHT, "Snake");
    defer rl::close_window();


    Game game;
    game.init();

    rl::set_target_fps(60);
    while(!rl::window_should_close())
    {
        update_draw_frame(&game);
    }
}

fn void update_draw_frame(Game* game)
{
    update_game(game);
    draw_game(game);
}

fn void draw_game(Game* game)
{
    rl::begin_drawing();
    rl::clear_background(rl::RAYWHITE);

    if(!game.game_over)
    {
        // Draw grid
        for(int i = 0; i < SCREEN_WIDTH/SQUARE_SIZE + 1; i++)
        {
            rl::RLVector2 start_pos = {(float)(SQUARE_SIZE*i) + game.offset.x/2, game.offset.y/2};
            rl::RLVector2 end_pos = {(float)(SQUARE_SIZE*i) + game.offset.x/2, SCREEN_HEIGHT - game.offset.y/2};
            rl::draw_line_v(start_pos, end_pos, rl::LIGHTGRAY);
        }
        for(int i = 0; i < SCREEN_HEIGHT/SQUARE_SIZE + 1; i++)
        {
            rl::RLVector2 start_pos = { game.offset.x/2, (float)(SQUARE_SIZE*i) + game.offset.y/2};
            rl::RLVector2 end_pos = {SCREEN_WIDTH - game.offset.x/2, (float)(SQUARE_SIZE*i) +  game.offset.y/2};
            rl::draw_line_v(start_pos, end_pos, rl::LIGHTGRAY);
        }
        // Draw snake
        for(int i = 0; i < game.counter_tail; i++) rl::draw_rectangle_v(game.snake[i].position, game.snake[i].size, game.snake[i].color);

        // Draw fruit to pick
        rl::draw_rectangle_v(game.fruit.position, game.fruit.size, game.fruit.color);
           
        if(game.pause) rl::draw_text("GAME PAUSED", SCREEN_WIDTH/2 - rl::measure_text("GAME PAUSED", 40)/2, SCREEN_HEIGHT/2 - 40, 40, rl::GRAY);
    }
    else
    {
        ZString text = "PRESS [ENTER] TO PLAY AGAIN";
        int font_size = 20;
        rl::draw_text(text, rl::get_screen_width()/2 - rl::measure_text(text, font_size)/2, rl::get_screen_height()/2 - 50, font_size, rl::GRAY);
    } 

    rl::end_drawing();
}

// Update one frame
fn void update_game(Game* game)
{
    if(!game.game_over)
    {
        if(rl::is_key_pressed(rl::RLKeyboardKey.P)) game.pause = !game.pause;
        
        if(!game.pause)
        {
            // Player control
            if(rl::is_key_pressed(rl::RLKeyboardKey.RIGHT) && (game.snake[0].speed.x == 0) && game.allow_move)
            {
                game.snake[0].speed = {SQUARE_SIZE, 0};
                game.allow_move = false;
            }
            if(rl::is_key_pressed(rl::RLKeyboardKey.LEFT) && (game.snake[0].speed.x == 0) && game.allow_move)
            {
                game.snake[0].speed = {-SQUARE_SIZE, 0};
                game.allow_move = false;
            }
            if(rl::is_key_pressed(rl::RLKeyboardKey.UP) && (game.snake[0].speed.y == 0) && game.allow_move)
            {
                game.snake[0].speed = {0, -SQUARE_SIZE};
                game.allow_move = false;
            }
            if(rl::is_key_pressed(rl::RLKeyboardKey.DOWN) && (game.snake[0].speed.y == 0) && game.allow_move)
            {
                game.snake[0].speed = {0, SQUARE_SIZE};
                game.allow_move = false;
            }

            // Snake movement
            for(int i = 0; i < game.counter_tail; i++) game.snake_position[i] = game.snake[i].position;

            if((game.frames_counter%5) == 0)
            {
                for(int i = 0; i < game.counter_tail; i++)
                {
                    if(i==0)
                    {
                        game.snake[0].position.x += game.snake[0].speed.x;
                        game.snake[0].position.y += game.snake[0].speed.y;
                        game.allow_move = true;
                    }
                    else { game.snake[i].position = game.snake_position[i-1]; }
                }
            }

            // Wall behaviour
            if(((game.snake[0].position.x) > (SCREEN_WIDTH - game.offset.x)) ||
               ((game.snake[0].position.y) > (SCREEN_HEIGHT - game.offset.y)) ||
               (game.snake[0].position.x < 0 || game.snake[0].position.y < 0))
            {
                game.game_over = true;
            }

            // Collision with yourself
            for(int i = 1; i < game.counter_tail; i++)
            {
                if((game.snake[0].position.x == game.snake[i].position.x) && (game.snake[0].position.y == game.snake[i].position.y))
                {
                    game.game_over = true;
                }
            }

            // Fruit position calculation
            if(!game.fruit.active)
            {
                game.fruit.active = true;
                game.fruit.random(game.offset);
                
                for(int i = 0; i < game.counter_tail; i++)
                {
                    while((game.fruit.position.x == game.snake[i].position.x) && (game.fruit.position.y == game.snake[i].position.y))
                    {
                        game.fruit.random(game.offset);
                        i = 0;
                    }
                }
            }

            // Collision
            if ((game.snake[0].position.x < (game.fruit.position.x + game.fruit.size.x) && (game.snake[0].position.x + game.snake[0].size.x) > game.fruit.position.x) &&
                (game.snake[0].position.y < (game.fruit.position.y + game.fruit.size.y) && (game.snake[0].position.y + game.snake[0].size.y) > game.fruit.position.y))
            {
                game.snake[game.counter_tail].position = game.snake_position[game.counter_tail - 1];
                game.counter_tail += 1;
                game.fruit.active = false;
            }


            game.frames_counter++;
        }
    }
    else 
    {
        if(rl::is_key_pressed(rl::RLKeyboardKey.ENTER))
        {
            game.init();
        }
    }
}

