// ##########################################################
// ##########################################################
//-----------------------------------------------------------
// main.c
//-----------------------------------------------------------

#include "system.h"

#define _BTNU_MODE  GPIOC.MODEbits.P0
#define BTNU        GPIOC.IDRbits.P0

#define _BTNL_MODE  GPIOC.MODEbits.P1
#define BTNL        GPIOC.IDRbits.P1

#define _BTNR_MODE  GPIOC.MODEbits.P2
#define BTNR        GPIOC.IDRbits.P2

#define _BTND_MODE  GPIOC.MODEbits.P3
#define BTND        GPIOC.IDRbits.P3

#define PERSO_W   112
#define PERSO_H   100

#define ENEMY_W   75
#define ENEMY_H   105

#define SOL_W     133
#define SOL_H     40

#define CASS_W    129
#define CASS_H    38

#define SCREEN_W   640
#define SCREEN_H   480

#define HIDE_POS   700

#define FOND_X_POS   0
#define FOND_Y_POS   0

#define DEBUT_X_POS  245
#define DEBUT_Y_POS  200

#define FIN_X_POS    245
#define FIN_Y_POS    200

#define SOL_OFFSET 12

#define GRAVITY               1
#define JUMP_SPEED          -20
#define MOVE_SPEED            8
#define PLATFORM_SPEED        2
#define BROKEN_PLATFORM_SPEED 10

#define TOP_LIMIT_Y          -20
#define SPAWN_MARGIN_MIN     80
#define SPAWN_MARGIN_EXTRA  120
#define BOTTOM_RESPAWN_MARGIN 20

#define STATE_WAIT_START      0
#define STATE_PLAYING         1
#define STATE_DEAD            2

#define HIT_DURATION_MS      2000
#define HIT_BLINK_PERIOD_MS   25

static unsigned int rng_state = 0x12345678;

static unsigned int next_rand(void)
{
	rng_state = rng_state * 1664525u + 1013904223u;
	return rng_state;
}

static int collide_rect(int16_t x1, int16_t y1, int16_t w1, int16_t h1,
                        int16_t x2, int16_t y2, int16_t w2, int16_t h2)
{
	return (x1 < x2 + w2) &&
	       (x1 + w1 > x2) &&
	       (y1 < y2 + h2) &&
	       (y1 + h1 > y2);
}

static int land_on_platform_w(int16_t px, int16_t py_prev, int16_t py_now,
                              int16_t plat_x, int16_t plat_y, int16_t plat_w)
{
	int16_t feet_prev = py_prev + PERSO_H - SOL_OFFSET;
	int16_t feet_now  = py_now  + PERSO_H - SOL_OFFSET;
	int16_t plat_top  = plat_y;

	int overlap_x = (px + PERSO_W > plat_x) && (px < plat_x + plat_w);

	return overlap_x &&
	       (feet_prev <= plat_top) &&
	       (feet_now  >= plat_top);
}


static int16_t highest_sol_y(int16_t sol_y[5])
{
    int16_t min_y = sol_y[0];
    int i;
    for (i = 1; i < 5; i++) {
        if (sol_y[i] < min_y) min_y = sol_y[i];
    }
    return min_y;
}

static void display_number(unsigned int value)
{
	unsigned int d0 = value % 10;
	unsigned int d1 = (value / 10) % 10;
	unsigned int d2 = (value / 100) % 10;
	unsigned int d3 = (value / 1000) % 10;

	MY_PERIPH.REG1 = d3;
	MY_PERIPH.REG2 = d2;
	MY_PERIPH.REG3 = d1;
	MY_PERIPH.REG4 = d0;
}

static void reset_game(
	int16_t *perso_x, int16_t *perso_y, int16_t *perso_vy,
	int16_t *enemy_x, int16_t *enemy_y,
	int16_t sol_x[5], int16_t sol_y[5],
	int16_t cass_x[3], int16_t cass_y[3],
	int8_t cass_breaking[3],
	int *started
)
{
	/* 5 sols normaux, répartis sur 480px de haut, gap ~80-100px entre chaque */
	sol_x[0] = (SCREEN_W - SOL_W) / 2;  sol_y[0] = 440;
	sol_x[1] = 60;                        sol_y[1] = 350;
	sol_x[2] = 360;                       sol_y[2] = 260;
	sol_x[3] = 140;                       sol_y[3] = 170;
	sol_x[4] = 430;                       sol_y[4] = 80;

	/* 3 cassées intercalées */
	cass_x[0] = 260;  cass_y[0] = 400;
	cass_x[1] = 30;   cass_y[1] = 310;
	cass_x[2] = 300;  cass_y[2] = 220;

	cass_breaking[0] = 0;
	cass_breaking[1] = 0;
	cass_breaking[2] = 0;

	*perso_x = sol_x[0] + (SOL_W - PERSO_W) / 2;
	*perso_y = sol_y[0] - PERSO_H + SOL_OFFSET;
	*perso_vy = 0;

	*enemy_x = sol_x[2] + 20+ (SOL_W - ENEMY_W) / 2;
	*enemy_y = sol_y[2] - ENEMY_H + SOL_OFFSET;

		/* fond toujours visible */
	VGA.Fond_X = FOND_X_POS;
	VGA.Fond_Y = FOND_Y_POS;

	/* avant start : écran début visible */
	VGA.Debut_X = DEBUT_X_POS;
	VGA.Debut_Y = DEBUT_Y_POS;

	/* game over caché */
	VGA.Fin_X = HIDE_POS;
	VGA.Fin_Y = HIDE_POS;

	*started = 0;
}

int TIMER_FLAG = 0;

static void timer_clock_cb(int code)
{
	TIMER_FLAG = 1;
	((void)code);
}

int main(void)
{
	RSTCLK.GPIOAEN = 1;
	RSTCLK.GPIOBEN = 1;
	RSTCLK.GPIOCEN = 1;

	GPIOB.ODR = 0x0000;
	GPIOB.MODER = 0xFFFF;

	_BTNU_MODE = GPIO_MODE_INPUT;
	_BTNL_MODE = GPIO_MODE_INPUT;
	_BTNR_MODE = GPIO_MODE_INPUT;
	_BTND_MODE = GPIO_MODE_INPUT;

	MY_PERIPH.REG1 = 0x0;
	MY_PERIPH.REG2 = 0x0;
	MY_PERIPH.REG3 = 0x0;
	MY_PERIPH.REG4 = 0x0;

	UART1_Init(115200);
	UART1_Enable();
	IBEX_SET_INTERRUPT(IBEX_INT_UART1);
	IBEX_ENABLE_INTERRUPTS;

	myprintf("\n#####################\nDOODLE TEST\n#####################\n");

	set_timer_ms(8, timer_clock_cb, 0);

	int16_t perso_x, perso_y, perso_vy;
	int16_t enemy_x, enemy_y;
	int16_t sol_x[5], sol_y[5];
	int16_t cass_x[3], cass_y[3];
	int8_t  cass_breaking[3];

	int started = 0;
	int game_state = STATE_WAIT_START;
	int last_up = 0;
	unsigned int score = 0;
	unsigned int high_score = 0;

	int hit_mode = 0;
	unsigned int hit_time_ms = 0;
	unsigned int blink_time_ms = 0;
	int perso_visible = 1;

	reset_game(&perso_x, &perso_y, &perso_vy,
	           &enemy_x, &enemy_y,
	           sol_x, sol_y,
	           cass_x, cass_y,
	           cass_breaking,
	           &started);

	while (1) {
		int i;
		int speed_mode = GPIOA.IDR & 0x3;
		int frame_delay;
		int frame_time_ms;
		int platform_speed;
		int broken_speed;
		int perso_y_prev;

		/* vitesse via SW1..SW0 */
		if (speed_mode == 0) {
			frame_delay = 10;
			frame_time_ms = 10;
			platform_speed = PLATFORM_SPEED;
			broken_speed = BROKEN_PLATFORM_SPEED;
		} else if (speed_mode == 1) {
			frame_delay = 7;
			frame_time_ms = 7;
			platform_speed = PLATFORM_SPEED + 1;
			broken_speed = BROKEN_PLATFORM_SPEED + 2;
		} else {
			frame_delay = 4;
			frame_time_ms = 4;
			platform_speed = PLATFORM_SPEED + 3;
			broken_speed = BROKEN_PLATFORM_SPEED + 5;
		}

		//VGA.Background = GPIOA.IDR & 0xFFF; 
		VGA.Background = 0xFEC; //fond beige

		VGA.Fond_X = FOND_X_POS;
		VGA.Fond_Y = FOND_Y_POS;

		VGA.Debut_X = HIDE_POS;
		VGA.Debut_Y = HIDE_POS;
		VGA.Fin_X = HIDE_POS;
		VGA.Fin_Y = HIDE_POS;

		if (BTND) {
			display_number(high_score);
		} else {
			display_number(score);
		}

		/* attente start / restart sur BTNU */
		if (game_state != STATE_PLAYING) {
			
			/* fond toujours présent */
			VGA.Fond_X = FOND_X_POS;
			VGA.Fond_Y = FOND_Y_POS;

			if (game_state == STATE_WAIT_START) {
				VGA.Debut_X = DEBUT_X_POS;
				VGA.Debut_Y = DEBUT_Y_POS;
				VGA.Fin_X = HIDE_POS;
				VGA.Fin_Y = HIDE_POS;
			} else { /* STATE_DEAD */
				VGA.Debut_X = HIDE_POS;
				VGA.Debut_Y = HIDE_POS;
				VGA.Fin_X = FIN_X_POS;
				VGA.Fin_Y = FIN_Y_POS;
			}

			if (BTNU && !last_up) {
				reset_game(&perso_x, &perso_y, &perso_vy,
						&enemy_x, &enemy_y,
						sol_x, sol_y,
						cass_x, cass_y,
						cass_breaking,
						&started);
				score = 0;
				perso_vy = JUMP_SPEED;

				hit_mode = 0;
				hit_time_ms = 0;
				blink_time_ms = 0;
				perso_visible = 1;

				VGA.Debut_X = HIDE_POS;
				VGA.Debut_Y = HIDE_POS;
				VGA.Fin_X = HIDE_POS;
				VGA.Fin_Y = HIDE_POS;

				game_state = STATE_PLAYING;
			}

			last_up = BTNU;

			/* affichage figé */
			VGA.Perso_X = perso_x;
			VGA.Perso_Y = perso_y;

			VGA.Enemy_X = enemy_x;
			VGA.Enemy_Y = enemy_y;

			VGA.Sol0_X = sol_x[0];  VGA.Sol0_Y = sol_y[0];
			VGA.Sol1_X = sol_x[1];  VGA.Sol1_Y = sol_y[1];
			VGA.Sol2_X = sol_x[2];  VGA.Sol2_Y = sol_y[2];
			VGA.Sol3_X = sol_x[3];  VGA.Sol3_Y = sol_y[3];
			VGA.Sol4_X = sol_x[4];  VGA.Sol4_Y = sol_y[4];

			VGA.Cass0_X = cass_x[0]; VGA.Cass0_Y = cass_y[0];
			VGA.Cass1_X = cass_x[1]; VGA.Cass1_Y = cass_y[1];
			VGA.Cass2_X = cass_x[2]; VGA.Cass2_Y = cass_y[2];

			delay_ms(frame_delay);
			continue;
		}

		last_up = BTNU;
		perso_y_prev = perso_y;

		/* déplacement horizontal et à l'envers si touche un ennemi */
		if (!hit_mode) {
			if (BTNL) perso_x -= MOVE_SPEED;
			if (BTNR) perso_x += MOVE_SPEED;
		} else {
			if (BTNL) perso_x += MOVE_SPEED;
			if (BTNR) perso_x -= MOVE_SPEED;
		}

		/* wrap gauche/droite */
		if (perso_x > SCREEN_W) {
			perso_x = -PERSO_W;
		}
		if (perso_x + PERSO_W < 0) {
			perso_x = SCREEN_W;
		}

		/* gravité */
		perso_vy += GRAVITY;
		perso_y += perso_vy;

		/* plafond */
		if (perso_y < TOP_LIMIT_Y) {
			perso_y = TOP_LIMIT_Y;
			if (perso_vy < 0) {
				perso_vy = 0;
			}
		}

		/* état touché : durée + clignotement */
		if (hit_mode) {
			hit_time_ms += frame_time_ms;
			blink_time_ms += frame_time_ms;

			if (blink_time_ms >= HIT_BLINK_PERIOD_MS) {
				blink_time_ms = 0;
				perso_visible = !perso_visible;
			}

			if (hit_time_ms >= HIT_DURATION_MS) {
				hit_mode = 0;
				hit_time_ms = 0;
				blink_time_ms = 0;
				perso_visible = 1;
			}
		}

		/* début réel après premier départ */
		if (!started && perso_y < sol_y[0] - PERSO_H - 10) {
			started = 1;
		}

		/* scroll des plateformes */
		if (started) {
			/* sol0 reste fixe tant que started=0, puis il descend comme les autres */
			for (i = 0; i < 5; i++) {
				sol_y[i] += platform_speed;
			}

			for (i = 0; i < 3; i++) {
				if (cass_breaking[i]) {
					cass_y[i] += broken_speed;
				} else {
					cass_y[i] += platform_speed;
				}
			}

			for (i = 0; i < 5; i++) {
				if (sol_y[i] > SCREEN_H + BOTTOM_RESPAWN_MARGIN) {
					int16_t top = highest_sol_y(sol_y);
					int16_t gap = 60 + (next_rand() % 70);
					sol_y[i] = top - gap;
					sol_x[i] = next_rand() % (SCREEN_W - SOL_W);
				}
			}

			for (i = 0; i < 3; i++) {
				if (cass_y[i] > SCREEN_H + BOTTOM_RESPAWN_MARGIN) {
					int16_t top = highest_sol_y(sol_y);  /* ancré sur sols fiables */
					int16_t gap = 60 + (next_rand() % 70);
					cass_y[i] = top - gap;
					cass_x[i] = next_rand() % (SCREEN_W - CASS_W);
					cass_breaking[i] = 0;
				}
			}
		}

		/* l'ennemi reste posé sur Sol2 */
		enemy_x = sol_x[2] +20+ (SOL_W - ENEMY_W) / 2;
		enemy_y = sol_y[2] - ENEMY_H + SOL_OFFSET;

		/* rebond seulement si le perso descend */
		if (perso_vy > 0) {
			/* sols normaux */
			for (i = 0; i < 5; i++) {
				if (land_on_platform_w(perso_x, perso_y_prev, perso_y, sol_x[i], sol_y[i], SOL_W)) {
					perso_y = sol_y[i] - PERSO_H + SOL_OFFSET;
					perso_vy = JUMP_SPEED;
					score++;
					if (score > high_score) {
						high_score = score;
					}
					break;
				}
			}

			/* sols cassés : ils cassent et tombent vite, pas de rebond */
			for (i = 0; i < 3; i++) {
				if (!cass_breaking[i] &&
				    land_on_platform_w(perso_x, perso_y_prev, perso_y, cass_x[i], cass_y[i], CASS_W)) {
					cass_breaking[i] = 1;
				}
			}
		}

		/* mort si chute */
		if (perso_y > SCREEN_H) {
			game_state = STATE_DEAD;
		}
		/* collision ennemi : état touché temporaire */
		if (!hit_mode &&
			collide_rect(perso_x, perso_y, PERSO_W, PERSO_H,
						enemy_x, enemy_y, ENEMY_W, ENEMY_H)) {
			hit_mode = 1;
			hit_time_ms = 0;
			blink_time_ms = 0;
			perso_visible = 0;
		}

		/* affichage VGA */

		if (perso_visible) {
			VGA.Perso_X = perso_x;
			VGA.Perso_Y = perso_y;
		} else {
			VGA.Perso_X = -200;
			VGA.Perso_Y = -200;
		}

		VGA.Enemy_X = enemy_x;
		VGA.Enemy_Y = enemy_y;

		VGA.Sol0_X = sol_x[0];  VGA.Sol0_Y = sol_y[0];
		VGA.Sol1_X = sol_x[1];  VGA.Sol1_Y = sol_y[1];
		VGA.Sol2_X = sol_x[2];  VGA.Sol2_Y = sol_y[2];
		VGA.Sol3_X = sol_x[3];  VGA.Sol3_Y = sol_y[3];
		VGA.Sol4_X = sol_x[4];  VGA.Sol4_Y = sol_y[4];

		VGA.Cass0_X = cass_x[0]; VGA.Cass0_Y = cass_y[0];
		VGA.Cass1_X = cass_x[1]; VGA.Cass1_Y = cass_y[1];
		VGA.Cass2_X = cass_x[2]; VGA.Cass2_Y = cass_y[2];

		delay_ms(frame_delay);
	}

	return 0;
}

void Default_Handler(void)
{
	GPIOB.ODR = 0xFFFF;
}