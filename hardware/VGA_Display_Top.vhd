library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity VGA_Display_Top is
    Port (
        clk      : in  STD_LOGIC;
        btnR     : in  STD_LOGIC;
        Hsync    : out STD_LOGIC;
        Vsync    : out STD_LOGIC;
        sw       : in  STD_LOGIC_VECTOR (11 downto 0);

        perso_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        perso_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        enemy_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        enemy_y  : in  STD_LOGIC_VECTOR(9 downto 0);

        sol0_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol0_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol1_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol1_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol2_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol2_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol3_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol3_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol4_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol4_y   : in  STD_LOGIC_VECTOR(9 downto 0);

        cass0_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass0_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass1_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass1_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass2_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass2_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        
        fond_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        fond_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        debut_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        debut_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        fin_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        fin_y    : in  STD_LOGIC_VECTOR(9 downto 0);

        vgaRed   : out STD_LOGIC_VECTOR (3 downto 0);
        vgaGreen : out STD_LOGIC_VECTOR (3 downto 0);
        vgaBlue  : out STD_LOGIC_VECTOR (3 downto 0)
    );
end VGA_Display_Top;

architecture Behavioral of VGA_Display_Top is

component VGA_Clock
    Port (
        reset : in  STD_LOGIC;
        mclk  : in  STD_LOGIC;
        clk25 : out STD_LOGIC
    );
end component;

component VGA_640_x_480
    Port (
        rst   : in  STD_LOGIC;
        clk   : in  STD_LOGIC;
        hsync : out STD_LOGIC;
        vsync : out STD_LOGIC;
        hc    : out STD_LOGIC_VECTOR (9 downto 0);
        vc    : out STD_LOGIC_VECTOR (9 downto 0);
        vidon : out STD_LOGIC
    );
end component;

component VGA_Basic_ROM
    Port (
        clk      : in  STD_LOGIC;
        vidon    : in  STD_LOGIC;
        hc       : in  STD_LOGIC_VECTOR (9 downto 0);
        vc       : in  STD_LOGIC_VECTOR (9 downto 0);
        sw       : in  STD_LOGIC_VECTOR(11 downto 0);

        perso_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        perso_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        enemy_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        enemy_y  : in  STD_LOGIC_VECTOR(9 downto 0);

        sol0_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol0_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol1_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol1_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol2_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol2_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol3_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol3_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol4_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        sol4_y   : in  STD_LOGIC_VECTOR(9 downto 0);

        cass0_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass0_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass1_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass1_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass2_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        cass2_y  : in  STD_LOGIC_VECTOR(9 downto 0);

        addr_perso : out STD_LOGIC_VECTOR(13 downto 0);
        addr_enemy : out STD_LOGIC_VECTOR(12 downto 0);

        addr_sol0  : out STD_LOGIC_VECTOR(10 downto 0);
        addr_sol1  : out STD_LOGIC_VECTOR(10 downto 0);
        addr_sol2  : out STD_LOGIC_VECTOR(10 downto 0);
        addr_sol3  : out STD_LOGIC_VECTOR(10 downto 0);
        addr_sol4  : out STD_LOGIC_VECTOR(10 downto 0);

        addr_cass0 : out STD_LOGIC_VECTOR(10 downto 0);
        addr_cass1 : out STD_LOGIC_VECTOR(10 downto 0);
        addr_cass2 : out STD_LOGIC_VECTOR(10 downto 0);

        M_perso : in  STD_LOGIC_VECTOR(5 downto 0);
        M_enemy : in  STD_LOGIC_VECTOR(5 downto 0);

        M_sol0  : in  STD_LOGIC_VECTOR(5 downto 0);
        M_sol1  : in  STD_LOGIC_VECTOR(5 downto 0);
        M_sol2  : in  STD_LOGIC_VECTOR(5 downto 0);
        M_sol3  : in  STD_LOGIC_VECTOR(5 downto 0);
        M_sol4  : in  STD_LOGIC_VECTOR(5 downto 0);

        M_cass0 : in  STD_LOGIC_VECTOR(5 downto 0);
        M_cass1 : in  STD_LOGIC_VECTOR(5 downto 0);
        M_cass2 : in  STD_LOGIC_VECTOR(5 downto 0);
        
        fond_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        fond_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        debut_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        debut_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        fin_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        fin_y    : in  STD_LOGIC_VECTOR(9 downto 0);
        
        addr_fond  : out STD_LOGIC_VECTOR(14 downto 0);
        addr_debut : out STD_LOGIC_VECTOR(11 downto 0);
        addr_fin   : out STD_LOGIC_VECTOR(11 downto 0);
        
        M_fond  : in  STD_LOGIC_VECTOR(5 downto 0);
        M_debut : in  STD_LOGIC_VECTOR(5 downto 0);
        M_fin   : in  STD_LOGIC_VECTOR(5 downto 0);

        red      : out STD_LOGIC_VECTOR (3 downto 0);
        green    : out STD_LOGIC_VECTOR (3 downto 0);
        blue     : out STD_LOGIC_VECTOR (3 downto 0)
    );
end component;

component rom_perso
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(13 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;

component rom_enemy
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(12 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;

component rom_sol0
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_sol1
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_sol2
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_sol3
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_sol4
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;

component rom_cass0
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_cass1
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_cass2
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(10 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;

component rom_fond
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(14 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_debut
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(11 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;
component rom_fin
    Port ( clka : in STD_LOGIC; addra : in STD_LOGIC_VECTOR(11 downto 0); douta : out STD_LOGIC_VECTOR(5 downto 0) );
end component;

signal rst, clk25, vidon : std_logic;
signal hc, vc            : std_logic_vector(9 downto 0);

signal addr_perso : std_logic_vector(13 downto 0);
signal addr_enemy : std_logic_vector(12 downto 0);

signal addr_sol0, addr_sol1, addr_sol2, addr_sol3, addr_sol4 : std_logic_vector(10 downto 0);
signal addr_cass0, addr_cass1, addr_cass2 : std_logic_vector(10 downto 0);

signal M_perso, M_enemy : std_logic_vector(5 downto 0);
signal M_sol0, M_sol1, M_sol2, M_sol3, M_sol4 : std_logic_vector(5 downto 0);
signal M_cass0, M_cass1, M_cass2 : std_logic_vector(5 downto 0);

signal addr_fond  : std_logic_vector(14 downto 0);
signal addr_debut : std_logic_vector(11 downto 0);
signal addr_fin   : std_logic_vector(11 downto 0);

signal M_fond  : std_logic_vector(5 downto 0);
signal M_debut : std_logic_vector(5 downto 0);
signal M_fin   : std_logic_vector(5 downto 0);

begin

    rst <= btnR;

    U1: VGA_Clock
    port map (
        mclk  => clk,
        reset => rst,
        clk25 => clk25
    );

    U2: VGA_640_x_480
    port map (
        rst   => rst,
        clk   => clk25,
        hsync => Hsync,
        vsync => Vsync,
        hc    => hc,
        vc    => vc,
        vidon => vidon
    );

    U3: VGA_Basic_ROM
    port map (
        clk      => clk25,
        vidon    => vidon,
        hc       => hc,
        vc       => vc,
        sw       => sw,

        perso_x  => perso_x,
        perso_y  => perso_y,
        enemy_x  => enemy_x,
        enemy_y  => enemy_y,

        sol0_x   => sol0_x,  sol0_y => sol0_y,
        sol1_x   => sol1_x,  sol1_y => sol1_y,
        sol2_x   => sol2_x,  sol2_y => sol2_y,
        sol3_x   => sol3_x,  sol3_y => sol3_y,
        sol4_x   => sol4_x,  sol4_y => sol4_y,

        cass0_x  => cass0_x, cass0_y => cass0_y,
        cass1_x  => cass1_x, cass1_y => cass1_y,
        cass2_x  => cass2_x, cass2_y => cass2_y,

        addr_perso => addr_perso,
        addr_enemy => addr_enemy,

        addr_sol0 => addr_sol0,
        addr_sol1 => addr_sol1,
        addr_sol2 => addr_sol2,
        addr_sol3 => addr_sol3,
        addr_sol4 => addr_sol4,

        addr_cass0 => addr_cass0,
        addr_cass1 => addr_cass1,
        addr_cass2 => addr_cass2,

        M_perso => M_perso,
        M_enemy => M_enemy,

        M_sol0 => M_sol0,
        M_sol1 => M_sol1,
        M_sol2 => M_sol2,
        M_sol3 => M_sol3,
        M_sol4 => M_sol4,

        M_cass0 => M_cass0,
        M_cass1 => M_cass1,
        M_cass2 => M_cass2,
        
        fond_x   => fond_x,
        fond_y   => fond_y,
        debut_x  => debut_x,
        debut_y  => debut_y,
        fin_x    => fin_x,
        fin_y    => fin_y,
        addr_fond  => addr_fond,
        addr_debut => addr_debut,
        addr_fin   => addr_fin,
        M_fond  => M_fond,
        M_debut => M_debut,
        M_fin   => M_fin,

        red => vgaRed,
        green => vgaGreen,
        blue => vgaBlue
    );

    U_PERSO : rom_perso port map (clka => clk25, addra => addr_perso, douta => M_perso);
    U_ENEMY : rom_enemy port map (clka => clk25, addra => addr_enemy, douta => M_enemy);

    U_SOL0 : rom_sol0 port map (clka => clk25, addra => addr_sol0, douta => M_sol0);
    U_SOL1 : rom_sol1 port map (clka => clk25, addra => addr_sol1, douta => M_sol1);
    U_SOL2 : rom_sol2 port map (clka => clk25, addra => addr_sol2, douta => M_sol2);
    U_SOL3 : rom_sol3 port map (clka => clk25, addra => addr_sol3, douta => M_sol3);
    U_SOL4 : rom_sol4 port map (clka => clk25, addra => addr_sol4, douta => M_sol4);

    U_CASS0 : rom_cass0 port map (clka => clk25, addra => addr_cass0, douta => M_cass0);
    U_CASS1 : rom_cass1 port map (clka => clk25, addra => addr_cass1, douta => M_cass1);
    U_CASS2 : rom_cass2 port map (clka => clk25, addra => addr_cass2, douta => M_cass2);
    
    U_FOND  : rom_fond  port map (clka => clk25, addra => addr_fond,  douta => M_fond);
    U_DEBUT : rom_debut port map (clka => clk25, addra => addr_debut, douta => M_debut);
    U_FIN   : rom_fin   port map (clka => clk25, addra => addr_fin,   douta => M_fin);

end Behavioral;