module snake;

import std::io;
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

// Not sure if is nicer?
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
    self.frames_counter = 0;
    self.game_over = false;
    self.pause = false;
    
    self.counter_tail = 1;
    self.allow_move = false;
    
    self.offset.x = SCREEN_WIDTH%SQUARE_SIZE;
    self.offset.y = SCREEN_HEIGHT%SQUARE_SIZE;

    for (int i = 0; i < SNAKE_LENGTH; i++)
    {
        self.snake[i].position = { self.offset.x/2, self.offset.y/2 };
        self.snake[i].size = { SQUARE_SIZE, SQUARE_SIZE };
        self.snake[i].speed = { SQUARE_SIZE, 0 };

        if (i == 0) { self.snake[i].color = rl::DARKBLUE; }
        else { self.snake[i].color = rl::BLUE; }
    }

    for (int i = 0; i < SNAKE_LENGTH; i++)
    {
        self.snake_position[i] = { 0.0, 0.0 };
    }
    
    self.fruit.size = {SQUARE_SIZE, SQUARE_SIZE};
    self.fruit.color = rl::SKYBLUE;
    self.fruit.active = false;
}

fn void Game.draw(Game* self)
{
    rl::begin_drawing();
    rl::clear_background(rl::RAYWHITE);

    if(!self.game_over)
    {
        // Draw grid
        for(int i = 0; i < SCREEN_WIDTH/SQUARE_SIZE + 1; i++)
        {

            rl::RLVector2 start_pos = {(float)(SQUARE_SIZE*i) + self.offset.x/2, self.offset.y/2};
            rl::RLVector2 end_pos = {(float)(SQUARE_SIZE*i) + self.offset.x/2, SCREEN_HEIGHT - self.offset.y/2};
            rl::draw_line_v(start_pos, end_pos, rl::LIGHTGRAY);
        }
        for(int i = 0; i < SCREEN_HEIGHT/SQUARE_SIZE + 1; i++)
        {

            rl::RLVector2 start_pos = { self.offset.x/2, (float)(SQUARE_SIZE*i) + self.offset.y/2};
            rl::RLVector2 end_pos = {SCREEN_WIDTH - self.offset.x/2, (float)(SQUARE_SIZE*i) +  self.offset.y/2};
            rl::draw_line_v(start_pos, end_pos, rl::LIGHTGRAY);
        }
        // Draw snake
        for(int i = 0; i < self.counter_tail; i++) rl::draw_rectangle_v(self.snake[i].position, self.snake[i].size, self.snake[i].color);

        // Draw fruit to pick
        rl::draw_rectangle_v(self.fruit.position, self.fruit.size, self.fruit.color);
           
        if(self.pause) rl::draw_text("GAME PAUSED", SCREEN_WIDTH/2 - rl::measure_text("GAME PAUSED", 40)/2, SCREEN_HEIGHT/2 - 40, 40, rl::GRAY);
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
fn void Game.update(Game* self)
{
    if(!self.game_over)
    {
        if(rl::is_key_pressed((rl::RLKeyboardKey)'P')) self.pause = !self.pause;
        
        if(!self.pause)
        {
            // Player control
            if(rl::is_key_pressed(rl::RLKeyboardKey.RIGHT) && (self.snake[0].speed.x == 0) && self.allow_move)
            {
                self.snake[0].speed = {SQUARE_SIZE, 0};
                self.allow_move = false;
            }
            if(rl::is_key_pressed(RLKeyboardKey.LEFT) && (self.snake[0].speed.x == 0) && self.allow_move)
            {
                self.snake[0].speed = {-SQUARE_SIZE, 0};
                self.allow_move = false;
            }
            if(rl::is_key_pressed(RLKeyboardKey.UP) && (self.snake[0].speed.y == 0) && self.allow_move)
            {
                self.snake[0].speed = {0, -SQUARE_SIZE};
                self.allow_move = false;
            }
            if(rl::is_key_pressed(RLKeyboardKey.DOWN) && (self.snake[0].speed.y == 0) && self.allow_move)
            {
                self.snake[0].speed = {0, SQUARE_SIZE};
                self.allow_move = false;
            }

            // Snake movement
            for(int i = 0; i < self.counter_tail; i++) self.snake_position[i] = self.snake[i].position;

            if((self.frames_counter%5) == 0)
            {
                for(int i = 0; i < self.counter_tail; i++)
                {
                    if(i==0)
                    {
                        self.snake[0].position.x += self.snake[0].speed.x;
                        self.snake[0].position.y += self.snake[0].speed.y;
                        self.allow_move = true;
                    }
                    else { self.snake[i].position = self.snake_position[i-1]; }
                }
            }

            // Wall behaviour
            if(((self.snake[0].position.x) > (SCREEN_WIDTH - self.offset.x)) ||
               ((self.snake[0].position.y) > (SCREEN_HEIGHT - self.offset.y)) ||
               (self.snake[0].position.x < 0 || self.snake[0].position.y < 0))
            {
                self.game_over = true;
            }

            // Collision with yourself
            for(int i = 1; i < self.counter_tail; i++)
            {
                if((self.snake[0].position.x == self.snake[i].position.x) && (self.snake[0].position.y == self.snake[i].position.y))
                {
                    self.game_over = true;
                }
            }

            // Fruit position calculation
            if(!self.fruit.active)
            {
                self.fruit.active = true;
                self.fruit.random(self.offset);
                
                for(int i = 0; i < self.counter_tail; i++)
                {
                    while((self.fruit.position.x == self.snake[i].position.x) && (self.fruit.position.y == self.snake[i].position.y))
                    {
                        self.fruit.random(self.offset);
                        i = 0;
                    }
                }
            }

            // Collision
            if ((self.snake[0].position.x < (self.fruit.position.x + self.fruit.size.x) && (self.snake[0].position.x + self.snake[0].size.x) > self.fruit.position.x) &&
                (self.snake[0].position.y < (self.fruit.position.y + self.fruit.size.y) && (self.snake[0].position.y + self.snake[0].size.y) > self.fruit.position.y))
            {
                self.snake[self.counter_tail].position = self.snake_position[self.counter_tail - 1];
                self.counter_tail += 1;
                self.fruit.active = false;
            }


            self.frames_counter++;
        }
    }
    else 
    {
        if(rl::is_key_pressed(RLKeyboardKey.ENTER))
        {
            self.init();
            self.game_over = false;
        }
    }
}

fn int main(String[] args)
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
	return 0;
}

fn void update_draw_frame(Game* game)
{
    game.update();
    game.draw();
}
