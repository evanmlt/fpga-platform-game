library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity VGA_Basic_ROM is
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
end VGA_Basic_ROM;

architecture Behavioral of VGA_Basic_ROM is

    constant hbp : unsigned(9 downto 0) := "0010010000";
    constant vbp : unsigned(9 downto 0) := "0000011111";

    constant WP : unsigned(9 downto 0) := to_unsigned(112, 10);
    constant HP : unsigned(9 downto 0) := to_unsigned(100, 10);

    constant WE : unsigned(9 downto 0) := to_unsigned(75, 10);
    constant HE : unsigned(9 downto 0) := to_unsigned(105, 10);

    constant WS : unsigned(9 downto 0) := to_unsigned(66, 10);
    constant HS : unsigned(9 downto 0) := to_unsigned(20, 10);
    
    constant WSC : unsigned(9 downto 0) := to_unsigned(64, 10);
    constant HSC : unsigned(9 downto 0) := to_unsigned(19, 10);
    
    constant WF : unsigned(9 downto 0) := to_unsigned(160, 10);
    constant HF : unsigned(9 downto 0) := to_unsigned(120, 10);

    constant WD : unsigned(9 downto 0) := to_unsigned(75, 10);
    constant HD : unsigned(9 downto 0) := to_unsigned(40, 10);

    constant WFIN : unsigned(9 downto 0) := to_unsigned(75, 10);
    constant HFIN : unsigned(9 downto 0) := to_unsigned(40, 10);

    signal vidon_d1, vidon_d2 : std_logic;
    signal sw_d1, sw_d2 : std_logic_vector(11 downto 0);

    signal on_perso, on_enemy : std_logic;
    signal on_sol0, on_sol1, on_sol2, on_sol3, on_sol4 : std_logic;
    signal on_cass0, on_cass1, on_cass2 : std_logic;

    signal on_perso_d1, on_perso_d2 : std_logic;
    signal on_enemy_d1, on_enemy_d2 : std_logic;
    signal on_sol0_d1, on_sol0_d2 : std_logic;
    signal on_sol1_d1, on_sol1_d2 : std_logic;
    signal on_sol2_d1, on_sol2_d2 : std_logic;
    signal on_sol3_d1, on_sol3_d2 : std_logic;
    signal on_sol4_d1, on_sol4_d2 : std_logic;
    signal on_cass0_d1, on_cass0_d2 : std_logic;
    signal on_cass1_d1, on_cass1_d2 : std_logic;
    signal on_cass2_d1, on_cass2_d2 : std_logic;

    signal xp, yp, xe, ye : unsigned(9 downto 0);
    signal xs0, ys0, xs1, ys1, xs2, ys2, xs3, ys3, xs4, ys4 : unsigned(9 downto 0);
    signal xc0, yc0, xc1, yc1, xc2, yc2 : unsigned(9 downto 0);

    signal xpix_p, ypix_p : unsigned(9 downto 0);
    signal xpix_e, ypix_e : unsigned(9 downto 0);
    signal xpix_s0, ypix_s0, xpix_s1, ypix_s1, xpix_s2, ypix_s2, xpix_s3, ypix_s3, xpix_s4, ypix_s4 : unsigned(9 downto 0);
    signal xpix_c0, ypix_c0, xpix_c1, ypix_c1, xpix_c2, ypix_c2 : unsigned(9 downto 0);
    
    signal xf, yf, xd, yd, xfin, yfin : unsigned(9 downto 0);

    signal on_fond, on_debut, on_fin : std_logic;
    signal on_fond_d1, on_fond_d2 : std_logic;
    signal on_debut_d1, on_debut_d2 : std_logic;
    signal on_fin_d1, on_fin_d2 : std_logic;

    signal xpix_fond, ypix_fond : unsigned(9 downto 0);
    signal fond_dx, fond_dy : unsigned(9 downto 0);
    signal xpix_debut, ypix_debut : unsigned(9 downto 0);
    signal xpix_fin, ypix_fin : unsigned(9 downto 0);
    signal debut_dx, debut_dy : unsigned(9 downto 0);
    signal fin_dx, fin_dy     : unsigned(9 downto 0);
    signal sol0_dx, sol0_dy, sol1_dx, sol1_dy, sol2_dx, sol2_dy, sol3_dx, sol3_dy, sol4_dx, sol4_dy : unsigned(9 downto 0);
    signal cass0_dx, cass0_dy, cass1_dx, cass1_dy, cass2_dx, cass2_dy : unsigned(9 downto 0);
    

    function rgb222_to_rgb444(pix : std_logic_vector(5 downto 0)) return std_logic_vector is
        variable rgb : std_logic_vector(11 downto 0);
    begin
        -- R[5:4], G[3:2], B[1:0]
        rgb(11 downto 8) := pix(5 downto 4) & pix(5 downto 4); -- R 2b -> 4b
        rgb(7 downto 4)  := pix(3 downto 2) & pix(3 downto 2); -- G 2b -> 4b
        rgb(3 downto 0)  := pix(1 downto 0) & pix(1 downto 0); -- B 2b -> 4b
        return rgb;
    end function;
begin

    xp <= unsigned(perso_x); yp <= unsigned(perso_y);
    xe <= unsigned(enemy_x); ye <= unsigned(enemy_y);

    xs0 <= unsigned(sol0_x); ys0 <= unsigned(sol0_y);
    xs1 <= unsigned(sol1_x); ys1 <= unsigned(sol1_y);
    xs2 <= unsigned(sol2_x); ys2 <= unsigned(sol2_y);
    xs3 <= unsigned(sol3_x); ys3 <= unsigned(sol3_y);
    xs4 <= unsigned(sol4_x); ys4 <= unsigned(sol4_y);

    xc0 <= unsigned(cass0_x); yc0 <= unsigned(cass0_y);
    xc1 <= unsigned(cass1_x); yc1 <= unsigned(cass1_y);
    xc2 <= unsigned(cass2_x); yc2 <= unsigned(cass2_y);
    
    xf   <= unsigned(fond_x);   yf   <= unsigned(fond_y);
    xd   <= unsigned(debut_x);  yd   <= unsigned(debut_y);
    xfin <= unsigned(fin_x);    yfin <= unsigned(fin_y);

    on_perso <= '1' when (unsigned(hc) >= xp + hbp and unsigned(hc) < xp + hbp + WP and unsigned(vc) >= yp + vbp and unsigned(vc) < yp + vbp + HP) else '0';
    on_enemy <= '1' when (unsigned(hc) >= xe + hbp and unsigned(hc) < xe + hbp + WE and unsigned(vc) >= ye + vbp and unsigned(vc) < ye + vbp + HE) else '0';

    on_sol0 <= '1' when (unsigned(hc) >= xs0 + hbp and unsigned(hc) < xs0 + hbp + WS*2 and unsigned(vc) >= ys0 + vbp and unsigned(vc) < ys0 + vbp + HS*2) else '0';
    on_sol1 <= '1' when (unsigned(hc) >= xs1 + hbp and unsigned(hc) < xs1 + hbp + WS*2 and unsigned(vc) >= ys1 + vbp and unsigned(vc) < ys1 + vbp + HS*2) else '0';
    on_sol2 <= '1' when (unsigned(hc) >= xs2 + hbp and unsigned(hc) < xs2 + hbp + WS*2 and unsigned(vc) >= ys2 + vbp and unsigned(vc) < ys2 + vbp + HS*2) else '0';
    on_sol3 <= '1' when (unsigned(hc) >= xs3 + hbp and unsigned(hc) < xs3 + hbp + WS*2 and unsigned(vc) >= ys3 + vbp and unsigned(vc) < ys3 + vbp + HS*2) else '0';
    on_sol4 <= '1' when (unsigned(hc) >= xs4 + hbp and unsigned(hc) < xs4 + hbp + WS*2 and unsigned(vc) >= ys4 + vbp and unsigned(vc) < ys4 + vbp + HS*2) else '0';
    
    on_cass0 <= '1' when (unsigned(hc) >= xc0 + hbp and unsigned(hc) < xc0 + hbp + WSC*2 and unsigned(vc) >= yc0 + vbp and unsigned(vc) < yc0 + vbp + HSC*2) else '0';
    on_cass1 <= '1' when (unsigned(hc) >= xc1 + hbp and unsigned(hc) < xc1 + hbp + WSC*2 and unsigned(vc) >= yc1 + vbp and unsigned(vc) < yc1 + vbp + HSC*2) else '0';
    on_cass2 <= '1' when (unsigned(hc) >= xc2 + hbp and unsigned(hc) < xc2 + hbp + WSC*2 and unsigned(vc) >= yc2 + vbp and unsigned(vc) < yc2 + vbp + HSC*2) else '0';
    
    on_fond <= '1' when (unsigned(hc) >= xf + hbp and unsigned(hc) < xf + hbp + WF*4 and unsigned(vc) >= yf + vbp and unsigned(vc) < yf + vbp + HF*4) else '0';
    on_debut <= '1' when (unsigned(hc) >= xd + hbp and unsigned(hc) < xd + hbp + WD*2 and unsigned(vc) >= yd + vbp and unsigned(vc) < yd + vbp + HD*2) else '0';
    on_fin <= '1' when (unsigned(hc) >= xfin + hbp and unsigned(hc) < xfin + hbp + WFIN*2 and unsigned(vc) >= yfin + vbp and unsigned(vc) < yfin + vbp + HFIN*2) else '0';
    
    
    xpix_p <= unsigned(hc) - (hbp + xp);   ypix_p <= unsigned(vc) - (vbp + yp);
    xpix_e <= unsigned(hc) - (hbp + xe);   ypix_e <= unsigned(vc) - (vbp + ye);

    sol0_dx <= unsigned(hc) - (hbp + xs0); sol0_dy <= unsigned(vc) - (vbp + ys0);
    sol1_dx <= unsigned(hc) - (hbp + xs1); sol1_dy <= unsigned(vc) - (vbp + ys1);
    sol2_dx <= unsigned(hc) - (hbp + xs2); sol2_dy <= unsigned(vc) - (vbp + ys2);
    sol3_dx <= unsigned(hc) - (hbp + xs3); sol3_dy <= unsigned(vc) - (vbp + ys3);
    sol4_dx <= unsigned(hc) - (hbp + xs4); sol4_dy <= unsigned(vc) - (vbp + ys4);
    
    cass0_dx <= unsigned(hc) - (hbp + xc0); cass0_dy <= unsigned(vc) - (vbp + yc0);
    cass1_dx <= unsigned(hc) - (hbp + xc1); cass1_dy <= unsigned(vc) - (vbp + yc1);
    cass2_dx <= unsigned(hc) - (hbp + xc2); cass2_dy <= unsigned(vc) - (vbp + yc2);
    
    xpix_s0 <= '0' & sol0_dx(9 downto 1); ypix_s0 <= '0' & sol0_dy(9 downto 1);
    xpix_s1 <= '0' & sol1_dx(9 downto 1); ypix_s1 <= '0' & sol1_dy(9 downto 1);
    xpix_s2 <= '0' & sol2_dx(9 downto 1); ypix_s2 <= '0' & sol2_dy(9 downto 1);
    xpix_s3 <= '0' & sol3_dx(9 downto 1); ypix_s3 <= '0' & sol3_dy(9 downto 1);
    xpix_s4 <= '0' & sol4_dx(9 downto 1); ypix_s4 <= '0' & sol4_dy(9 downto 1);
    
    xpix_c0 <= '0' & cass0_dx(9 downto 1); ypix_c0 <= '0' & cass0_dy(9 downto 1);
    xpix_c1 <= '0' & cass1_dx(9 downto 1); ypix_c1 <= '0' & cass1_dy(9 downto 1);
    xpix_c2 <= '0' & cass2_dx(9 downto 1); ypix_c2 <= '0' & cass2_dy(9 downto 1);
    

    debut_dx <= unsigned(hc) - (hbp + xd);
    debut_dy <= unsigned(vc) - (vbp + yd);
    
    fin_dx <= unsigned(hc) - (hbp + xfin);
    fin_dy <= unsigned(vc) - (vbp + yfin);
    
    xpix_debut <= '0' & debut_dx(9 downto 1);
    ypix_debut <= '0' & debut_dy(9 downto 1);
    
    xpix_fin <= '0' & fin_dx(9 downto 1);
    ypix_fin <= '0' & fin_dy(9 downto 1);


    fond_dx <= unsigned(hc) - (hbp + xf);
    fond_dy <= unsigned(vc) - (vbp + yf);
    
    xpix_fond <= "00" & fond_dx(9 downto 2);
    ypix_fond <= "00" & fond_dy(9 downto 2);

    
    addr_perso <= std_logic_vector(resize(ypix_p * WP + xpix_p, 14)) when on_perso = '1' else (others => '0');
    addr_enemy <= std_logic_vector(resize(ypix_e * WE + xpix_e, 13)) when on_enemy = '1' else (others => '0');

    addr_sol0 <= std_logic_vector(resize(ypix_s0 * WS + xpix_s0, 11)) when on_sol0 = '1' else (others => '0');
    addr_sol1 <= std_logic_vector(resize(ypix_s1 * WS + xpix_s1, 11)) when on_sol1 = '1' else (others => '0');
    addr_sol2 <= std_logic_vector(resize(ypix_s2 * WS + xpix_s2, 11)) when on_sol2 = '1' else (others => '0');
    addr_sol3 <= std_logic_vector(resize(ypix_s3 * WS + xpix_s3, 11)) when on_sol3 = '1' else (others => '0');
    addr_sol4 <= std_logic_vector(resize(ypix_s4 * WS + xpix_s4, 11)) when on_sol4 = '1' else (others => '0');
    
    addr_cass0 <= std_logic_vector(resize(ypix_c0 * WSC + xpix_c0, 11)) when on_cass0 = '1' else (others => '0');
    addr_cass1 <= std_logic_vector(resize(ypix_c1 * WSC + xpix_c1, 11)) when on_cass1 = '1' else (others => '0');
    addr_cass2 <= std_logic_vector(resize(ypix_c2 * WSC + xpix_c2, 11)) when on_cass2 = '1' else (others => '0');
    
    addr_fond  <= std_logic_vector(resize(ypix_fond  * WF   + xpix_fond,  15)) when on_fond  = '1' else (others => '0');

    addr_debut <= std_logic_vector(resize(ypix_debut * WD   + xpix_debut, 12)) when on_debut = '1' else (others => '0');
    addr_fin   <= std_logic_vector(resize(ypix_fin   * WFIN + xpix_fin,   12)) when on_fin   = '1' else (others => '0');
    
    

    process(clk)
    begin
        if rising_edge(clk) then
            vidon_d1 <= vidon;
            vidon_d2 <= vidon_d1;

            sw_d1 <= sw;
            sw_d2 <= sw_d1;

            on_perso_d1 <= on_perso; on_perso_d2 <= on_perso_d1;
            on_enemy_d1 <= on_enemy; on_enemy_d2 <= on_enemy_d1;

            on_sol0_d1 <= on_sol0; on_sol0_d2 <= on_sol0_d1;
            on_sol1_d1 <= on_sol1; on_sol1_d2 <= on_sol1_d1;
            on_sol2_d1 <= on_sol2; on_sol2_d2 <= on_sol2_d1;
            on_sol3_d1 <= on_sol3; on_sol3_d2 <= on_sol3_d1;
            on_sol4_d1 <= on_sol4; on_sol4_d2 <= on_sol4_d1;

            on_cass0_d1 <= on_cass0; on_cass0_d2 <= on_cass0_d1;
            on_cass1_d1 <= on_cass1; on_cass1_d2 <= on_cass1_d1;
            on_cass2_d1 <= on_cass2; on_cass2_d2 <= on_cass2_d1;
            
            on_fond_d1 <= on_fond;   on_fond_d2 <= on_fond_d1;
            on_debut_d1 <= on_debut; on_debut_d2 <= on_debut_d1;
            on_fin_d1 <= on_fin;     on_fin_d2 <= on_fin_d1;
        end if;
    end process;

    process(vidon_d2, sw_d2,
        on_fin_d2, on_debut_d2, on_fond_d2,
        on_perso_d2, on_enemy_d2,
        on_sol0_d2, on_sol1_d2, on_sol2_d2, on_sol3_d2, on_sol4_d2,
        on_cass0_d2, on_cass1_d2, on_cass2_d2,
        M_fin, M_debut, M_fond,
        M_perso, M_enemy,
        M_sol0, M_sol1, M_sol2, M_sol3, M_sol4,
        M_cass0, M_cass1, M_cass2)
    variable rgb : std_logic_vector(11 downto 0);
    begin
        red   <= (others => '0');
        green <= (others => '0');
        blue  <= (others => '0');
    
        if vidon_d2 = '1' then
            if on_fin_d2 = '1' and M_fin /= "111111" then
                rgb := rgb222_to_rgb444(M_fin);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);

            elsif on_debut_d2 = '1' and M_debut /= "111111" then
                rgb := rgb222_to_rgb444(M_debut);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);

            elsif on_perso_d2 = '1' and M_perso /= "111111" then
                rgb := rgb222_to_rgb444(M_perso);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
    
            elsif on_enemy_d2 = '1' and M_enemy /= "111111" then
                rgb := rgb222_to_rgb444(M_enemy);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
    
            elsif on_cass0_d2 = '1' and M_cass0 /= "111111" then
                rgb := rgb222_to_rgb444(M_cass0);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
            elsif on_cass1_d2 = '1' and M_cass1 /= "111111" then
                rgb := rgb222_to_rgb444(M_cass1);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
            elsif on_cass2_d2 = '1' and M_cass2 /= "111111" then
                rgb := rgb222_to_rgb444(M_cass2);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
    
            elsif on_sol0_d2 = '1' and M_sol0 /= "111111" then
                rgb := rgb222_to_rgb444(M_sol0);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
            elsif on_sol1_d2 = '1' and M_sol1 /= "111111" then
                rgb := rgb222_to_rgb444(M_sol1);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
            elsif on_sol2_d2 = '1' and M_sol2 /= "111111" then
                rgb := rgb222_to_rgb444(M_sol2);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
            elsif on_sol3_d2 = '1' and M_sol3 /= "111111" then
                rgb := rgb222_to_rgb444(M_sol3);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
            elsif on_sol4_d2 = '1' and M_sol4 /= "111111" then
                rgb := rgb222_to_rgb444(M_sol4);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);
    
            elsif on_fond_d2 = '1' and M_fond /= "111111" then
                rgb := rgb222_to_rgb444(M_fond);
                red   <= rgb(11 downto 8);
                green <= rgb(7 downto 4);
                blue  <= rgb(3 downto 0);

            else
                red   <= sw_d2(11 downto 8);
                green <= sw_d2(7 downto 4);
                blue  <= sw_d2(3 downto 0);
            end if;
        end if;
    end process;

end Behavioral;