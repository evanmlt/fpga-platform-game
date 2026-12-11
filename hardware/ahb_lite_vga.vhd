library ieee;
use ieee.std_logic_1164.all;

library amba3;
use amba3.ahblite.all;

entity ahb_lite_vga is
port (
    HRESETn     : in  std_logic;
    HCLK        : in  std_logic;

    HSEL        : in  std_logic;
    HREADY      : in  std_logic;

    Hsync       : out STD_LOGIC;
    Vsync       : out STD_LOGIC;
    vgaRed      : out STD_LOGIC_VECTOR (3 downto 0);
    vgaGreen    : out STD_LOGIC_VECTOR (3 downto 0);
    vgaBlue     : out STD_LOGIC_VECTOR (3 downto 0);

    AHBLITE_IN  : in  AHBLite_master_vector;
    AHBLITE_OUT : out AHBLite_slave_vector
);
end;

architecture arch of ahb_lite_vga is

    component VGA_Display_Top
    port (
        clk       : in  STD_LOGIC;
        btnR      : in  STD_LOGIC;
        Hsync     : out STD_LOGIC;
        Vsync     : out STD_LOGIC;
        sw        : in  STD_LOGIC_VECTOR (11 downto 0);

        perso_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        perso_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        enemy_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        enemy_y   : in  STD_LOGIC_VECTOR(9 downto 0);

        sol0_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol0_y    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol1_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol1_y    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol2_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol2_y    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol3_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol3_y    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol4_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        sol4_y    : in  STD_LOGIC_VECTOR(9 downto 0);

        cass0_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        cass0_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        cass1_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        cass1_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        cass2_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        cass2_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        
        fond_x   : in  STD_LOGIC_VECTOR(9 downto 0);
        fond_y   : in  STD_LOGIC_VECTOR(9 downto 0);
        debut_x  : in  STD_LOGIC_VECTOR(9 downto 0);
        debut_y  : in  STD_LOGIC_VECTOR(9 downto 0);
        fin_x    : in  STD_LOGIC_VECTOR(9 downto 0);
        fin_y    : in  STD_LOGIC_VECTOR(9 downto 0);

        vgaRed    : out STD_LOGIC_VECTOR (3 downto 0);
        vgaGreen  : out STD_LOGIC_VECTOR (3 downto 0);
        vgaBlue   : out STD_LOGIC_VECTOR (3 downto 0)
    );
    end component;

    signal RST      : std_logic;
    signal transfer : std_logic;
    signal invalid  : std_logic;
    signal SlaveIn  : AHBLite_master;
    signal SlaveOut : AHBLite_slave;

    signal address  : std_logic_vector(9 downto 2);
    signal lastaddr : std_logic_vector(9 downto 2);
    signal lastwr   : std_logic;

    signal Background : std_logic_vector(31 downto 0);

    signal PERSO_X  : std_logic_vector(9 downto 0);
    signal PERSO_Y  : std_logic_vector(9 downto 0);
    signal ENEMY_X  : std_logic_vector(9 downto 0);
    signal ENEMY_Y  : std_logic_vector(9 downto 0);

    signal SOL0_X   : std_logic_vector(9 downto 0);
    signal SOL0_Y   : std_logic_vector(9 downto 0);
    signal SOL1_X   : std_logic_vector(9 downto 0);
    signal SOL1_Y   : std_logic_vector(9 downto 0);
    signal SOL2_X   : std_logic_vector(9 downto 0);
    signal SOL2_Y   : std_logic_vector(9 downto 0);
    signal SOL3_X   : std_logic_vector(9 downto 0);
    signal SOL3_Y   : std_logic_vector(9 downto 0);
    signal SOL4_X   : std_logic_vector(9 downto 0);
    signal SOL4_Y   : std_logic_vector(9 downto 0);
    
    signal FOND_X   : std_logic_vector(9 downto 0);
    signal FOND_Y   : std_logic_vector(9 downto 0);
    signal DEBUT_X  : std_logic_vector(9 downto 0);
    signal DEBUT_Y  : std_logic_vector(9 downto 0);
    signal FIN_X    : std_logic_vector(9 downto 0);
    signal FIN_Y    : std_logic_vector(9 downto 0);

    signal CASS0_X  : std_logic_vector(9 downto 0);
    signal CASS0_Y  : std_logic_vector(9 downto 0);
    signal CASS1_X  : std_logic_vector(9 downto 0);
    signal CASS1_Y  : std_logic_vector(9 downto 0);
    signal CASS2_X  : std_logic_vector(9 downto 0);
    signal CASS2_Y  : std_logic_vector(9 downto 0);

begin

    U_VGA : VGA_Display_Top
    port map (
        clk      => HCLK,
        btnR     => RST,
        Hsync    => Hsync,
        Vsync    => Vsync,
        sw       => Background(11 downto 0),

        perso_x  => PERSO_X,
        perso_y  => PERSO_Y,
        enemy_x  => ENEMY_X,
        enemy_y  => ENEMY_Y,

        sol0_x   => SOL0_X,
        sol0_y   => SOL0_Y,
        sol1_x   => SOL1_X,
        sol1_y   => SOL1_Y,
        sol2_x   => SOL2_X,
        sol2_y   => SOL2_Y,
        sol3_x   => SOL3_X,
        sol3_y   => SOL3_Y,
        sol4_x   => SOL4_X,
        sol4_y   => SOL4_Y,

        cass0_x  => CASS0_X,
        cass0_y  => CASS0_Y,
        cass1_x  => CASS1_X,
        cass1_y  => CASS1_Y,
        cass2_x  => CASS2_X,
        cass2_y  => CASS2_Y,
        
        fond_x   => FOND_X,
        fond_y   => FOND_Y,
        debut_x  => DEBUT_X,
        debut_y  => DEBUT_Y,
        fin_x    => FIN_X,
        fin_y    => FIN_Y,

        vgaRed   => vgaRed,
        vgaGreen => vgaGreen,
        vgaBlue  => vgaBlue
    );

    RST <= not HRESETn;

    AHBLITE_OUT <= to_vector(SlaveOut);
    SlaveIn <= to_record(AHBLITE_IN);

    transfer <= HSEL and SlaveIn.HTRANS(1) and HREADY;
    invalid  <= transfer and (SlaveIn.HSIZE(2) or (not SlaveIn.HSIZE(1)) or SlaveIn.HSIZE(0) or SlaveIn.HADDR(1) or SlaveIn.HADDR(0));

    address <= SlaveIn.HADDR(address'range);

    process (HCLK, HRESETn) begin
        if HRESETn = '0' then
            SlaveOut.HREADYOUT <= '1';
            SlaveOut.HRESP <= '0';
            SlaveOut.HRDATA <= (others => '0');

            lastwr <= '0';
            lastaddr <= (others => '0');

            Background <= (others => '0');

            PERSO_X <= (others => '0');
            PERSO_Y <= (others => '0');
            ENEMY_X <= (others => '0');
            ENEMY_Y <= (others => '0');

            SOL0_X <= (others => '0'); SOL0_Y <= (others => '0');
            SOL1_X <= (others => '0'); SOL1_Y <= (others => '0');
            SOL2_X <= (others => '0'); SOL2_Y <= (others => '0');
            SOL3_X <= (others => '0'); SOL3_Y <= (others => '0');
            SOL4_X <= (others => '0'); SOL4_Y <= (others => '0');

            CASS0_X <= (others => '0'); CASS0_Y <= (others => '0');
            CASS1_X <= (others => '0'); CASS1_Y <= (others => '0');
            CASS2_X <= (others => '0'); CASS2_Y <= (others => '0');
            
            FOND_X  <= (others => '0');
            FOND_Y  <= (others => '0');
            DEBUT_X <= (others => '1');
            DEBUT_Y <= (others => '1');
            FIN_X   <= (others => '1');
            FIN_Y   <= (others => '1');

        elsif rising_edge(HCLK) then
            SlaveOut.HREADYOUT <= not invalid;
            SlaveOut.HRESP <= invalid or not SlaveOut.HREADYOUT;

            if SlaveOut.HRESP = '0' and lastwr = '1' then
                case lastaddr is
                    when x"00" => Background <= SlaveIn.HWDATA;

                    when x"01" => PERSO_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"02" => PERSO_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"03" => ENEMY_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"04" => ENEMY_Y <= SlaveIn.HWDATA(9 downto 0);

                    when x"05" => SOL0_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"06" => SOL0_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"07" => SOL1_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"08" => SOL1_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"09" => SOL2_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"0A" => SOL2_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"0B" => SOL3_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"0C" => SOL3_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"0D" => SOL4_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"0E" => SOL4_Y <= SlaveIn.HWDATA(9 downto 0);

                    when x"0F" => CASS0_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"10" => CASS0_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"11" => CASS1_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"12" => CASS1_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"13" => CASS2_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"14" => CASS2_Y <= SlaveIn.HWDATA(9 downto 0);
                    
                    when x"15" => FOND_X  <= SlaveIn.HWDATA(9 downto 0);
                    when x"16" => FOND_Y  <= SlaveIn.HWDATA(9 downto 0);
                    when x"17" => DEBUT_X <= SlaveIn.HWDATA(9 downto 0);
                    when x"18" => DEBUT_Y <= SlaveIn.HWDATA(9 downto 0);
                    when x"19" => FIN_X   <= SlaveIn.HWDATA(9 downto 0);
                    when x"1A" => FIN_Y   <= SlaveIn.HWDATA(9 downto 0);

                    when others =>
                end case;
            end if;

            if transfer = '1' and invalid = '0' then
                if SlaveIn.HWRITE = '0' then
                    SlaveOut.HRDATA <= (others => '0');
                    case address is
                        when x"00" => SlaveOut.HRDATA <= Background;

                        when x"01" => SlaveOut.HRDATA(9 downto 0) <= PERSO_X;
                        when x"02" => SlaveOut.HRDATA(9 downto 0) <= PERSO_Y;
                        when x"03" => SlaveOut.HRDATA(9 downto 0) <= ENEMY_X;
                        when x"04" => SlaveOut.HRDATA(9 downto 0) <= ENEMY_Y;

                        when x"05" => SlaveOut.HRDATA(9 downto 0) <= SOL0_X;
                        when x"06" => SlaveOut.HRDATA(9 downto 0) <= SOL0_Y;
                        when x"07" => SlaveOut.HRDATA(9 downto 0) <= SOL1_X;
                        when x"08" => SlaveOut.HRDATA(9 downto 0) <= SOL1_Y;
                        when x"09" => SlaveOut.HRDATA(9 downto 0) <= SOL2_X;
                        when x"0A" => SlaveOut.HRDATA(9 downto 0) <= SOL2_Y;
                        when x"0B" => SlaveOut.HRDATA(9 downto 0) <= SOL3_X;
                        when x"0C" => SlaveOut.HRDATA(9 downto 0) <= SOL3_Y;
                        when x"0D" => SlaveOut.HRDATA(9 downto 0) <= SOL4_X;
                        when x"0E" => SlaveOut.HRDATA(9 downto 0) <= SOL4_Y;

                        when x"0F" => SlaveOut.HRDATA(9 downto 0) <= CASS0_X;
                        when x"10" => SlaveOut.HRDATA(9 downto 0) <= CASS0_Y;
                        when x"11" => SlaveOut.HRDATA(9 downto 0) <= CASS1_X;
                        when x"12" => SlaveOut.HRDATA(9 downto 0) <= CASS1_Y;
                        when x"13" => SlaveOut.HRDATA(9 downto 0) <= CASS2_X;
                        when x"14" => SlaveOut.HRDATA(9 downto 0) <= CASS2_Y;
                        
                        when x"15" => SlaveOut.HRDATA(9 downto 0) <= FOND_X;
                        when x"16" => SlaveOut.HRDATA(9 downto 0) <= FOND_Y;
                        when x"17" => SlaveOut.HRDATA(9 downto 0) <= DEBUT_X;
                        when x"18" => SlaveOut.HRDATA(9 downto 0) <= DEBUT_Y;
                        when x"19" => SlaveOut.HRDATA(9 downto 0) <= FIN_X;
                        when x"1A" => SlaveOut.HRDATA(9 downto 0) <= FIN_Y;

                        when others =>
                    end case;
                end if;

                lastaddr <= address;
                lastwr   <= SlaveIn.HWRITE;
            else
                lastwr <= '0';
            end if;
        end if;
    end process;
end;