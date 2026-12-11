#ifndef __ARCH_VGA_H__
#define __ARCH_VGA_H__

typedef struct
{
volatile unsigned int Background;

    volatile unsigned int Perso_X;
    volatile unsigned int Perso_Y;
    volatile unsigned int Enemy_X;
    volatile unsigned int Enemy_Y;

    volatile unsigned int Sol0_X;
    volatile unsigned int Sol0_Y;
    volatile unsigned int Sol1_X;
    volatile unsigned int Sol1_Y;
    volatile unsigned int Sol2_X;
    volatile unsigned int Sol2_Y;
    volatile unsigned int Sol3_X;
    volatile unsigned int Sol3_Y;
    volatile unsigned int Sol4_X;
    volatile unsigned int Sol4_Y;

    volatile unsigned int Cass0_X;
    volatile unsigned int Cass0_Y;
    volatile unsigned int Cass1_X;
    volatile unsigned int Cass1_Y;
    volatile unsigned int Cass2_X;
    volatile unsigned int Cass2_Y;

    volatile unsigned int Fond_X;
    volatile unsigned int Fond_Y;
    volatile unsigned int Debut_X;
    volatile unsigned int Debut_Y;
    volatile unsigned int Fin_X;
    volatile unsigned int Fin_Y;

} VGA_t;

#endif

