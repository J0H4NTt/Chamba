----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 24.02.2023 15:10:48
-- Design Name: 
-- Module Name: Zustandsautomat_Structure - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsautomat_Structure_UN_U_ZK is
Port (
    i_clk   : in std_logic;
    i_clk_5MHz_debug : in std_logic;
    -- Fehlereingaben
    i_failure_sum : in std_logic;
    i_no_failure_uC : in std_logic;
    -- Freigaben OPAL
    i_freig_OPAL_Zusch_HN : in std_logic;
    i_freig_OPAL_UN : in std_logic;
    i_freig_OPAL_HN : in std_logic;
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
    -- ZK Spannung
    i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    -- Grenzwerte
    i_U_ZK_min_Zusch : in sfixed (10 downto -13);
	-- Startsignal
	i_Start : in std_logic;
    
    --Ausgaben
    o_state : out std_logic_vector (2 downto 0);
    o_freig_FPGA : out std_logic;
    o_freig_Reg_UN : out std_logic;
    o_freig_Reg_HN : out std_logic;
    o_quit : out std_logic;
    o_reset_PLL : out std_logic
);
end Zustandsautomat_Structure_UN_U_ZK;

architecture Structural of Zustandsautomat_Structure_UN_U_ZK is

component Zustandsautomat_Vorverarb is
Port (
    i_clk   : in std_logic;
    -- Fehlereingaben
    i_failure_sum : in std_logic;
    i_no_failure_uC : in std_logic;
    -- Freigaben OPAL
    i_freig_OPAL_Zusch_HN : in std_logic;
    i_freig_OPAL_UN : in std_logic;
    i_freig_OPAL_HN : in std_logic;
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
    -- ZK Spannung
    i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    -- Grenzwerte
    i_U_ZK_min_Zusch : in sfixed (10 downto -13);
	-- Startsignal
	i_Start : in std_logic;
    
    --Uebergaenge von ZK_VORLADEN
	o_ZK_VORLADEN_zu_ZUSCHALTEN_UN : out std_logic;
	--Uebergaenge von ZUSCHALTEN_UN
	o_ZUSCHALTEN_UN_zu_ZK_VORLADEN : out std_logic;
	o_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : out std_logic;
	--Uebergaenge von WARTE_FREIGABE
	o_WARTE_FREIGABE_zu_ZK_VORLADEN : out std_logic;
	o_WARTE_FREIGABE_zu_BETRIEB_UN : out std_logic;
	o_WARTE_FREIGABE_zu_FEHLER : out std_logic;
	--Uebergaenge von BETRIEB_UN
	o_BETRIEB_UN_zu_WARTE_FREIGABE : out std_logic;
	o_BETRIEB_UN_zu_FEHLER : out std_logic;
	o_BETRIEB_UN_zu_BETRIEB_HN : out std_logic;
	--Uebergaenge von BETRIEB_HN
	o_BETRIEB_HN_zu_WARTE_FREIGABE : out std_logic;
	o_BETRIEB_HN_zu_FEHLER : out std_logic;
	o_BETRIEB_HN_zu_BETRIEB_UN : out std_logic;
	--Uebergaenge von FEHLER
	o_FEHLER_zu_ZK_VORLADEN : out std_logic;
	o_FEHLER_zu_WARTE_FREIGABE : out std_logic;
	--Fertigsignal
	o_Fertig : out std_logic
);
end component;

component Zustandsautomat_ohneStartFertig is
Port (
    i_clk   : in std_logic;
    --Weitere Eingaben
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
    --Uebergaenge von ZK_VORLADEN
	i_ZK_VORLADEN_zu_ZUSCHALTEN_UN : in std_logic;
	--Uebergaenge von ZUSCHALTEN_UN
	i_ZUSCHALTEN_UN_zu_ZK_VORLADEN : in std_logic;
	i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : in std_logic;
	--Uebergaenge von WARTE_FREIGABE
	i_WARTE_FREIGABE_zu_ZK_VORLADEN : in std_logic;
	i_WARTE_FREIGABE_zu_BETRIEB_UN : in std_logic;
	i_WARTE_FREIGABE_zu_FEHLER : in std_logic;
	--Uebergaenge von BETRIEB_UN
	i_BETRIEB_UN_zu_WARTE_FREIGABE : in std_logic;
	i_BETRIEB_UN_zu_FEHLER : in std_logic;
	i_BETRIEB_UN_zu_BETRIEB_HN : in std_logic;
	--Uebergaenge von BETRIEB_HN
	i_BETRIEB_HN_zu_WARTE_FREIGABE : in std_logic;
	i_BETRIEB_HN_zu_FEHLER : in std_logic;
	i_BETRIEB_HN_zu_BETRIEB_UN : in std_logic;
	--Uebergaenge von FEHLER
	i_FEHLER_zu_ZK_VORLADEN : in std_logic;
	i_FEHLER_zu_WARTE_FREIGABE : in std_logic;
	-- Startsignal
	--i_Start : in std_logic;
    
    --Ausgaben
    o_state : out std_logic_vector (2 downto 0);
    o_freig_FPGA : out std_logic;
    o_freig_Reg_UN : out std_logic;
    o_freig_Reg_HN : out std_logic;
    o_quit : out std_logic;
    o_reset_PLL : out std_logic
    -- Fertigsignal
	--o_Fertig : out std_logic
);
end component;

component Debug_Zustandsautomat is
    Port (
        i_clk : in STD_LOGIC;
		i_failure_sum : in std_logic;
        i_no_failure_uC : in std_logic;
        -- Freigaben OPAL
        i_freig_OPAL_Zusch_HN : in std_logic;
        i_freig_OPAL_UN : in std_logic;
        i_freig_OPAL_HN : in std_logic;
        i_quit_OPAL : in std_logic;
        i_reset_PLL_OPAL : in std_logic;
        -- ZK Spannung
        i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
        -- Grenzwerte
        i_U_ZK_min_Zusch : in sfixed (10 downto -13);
        --Uebergaenge von ZK_VORLADEN
        i_ZK_VORLADEN_zu_ZUSCHALTEN_UN : in std_logic;
        --Uebergaenge von ZUSCHALTEN_UN
        i_ZUSCHALTEN_UN_zu_ZK_VORLADEN : in std_logic;
        i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : in std_logic;
        --Uebergaenge von WARTE_FREIGABE
        i_WARTE_FREIGABE_zu_ZK_VORLADEN : in std_logic;
        i_WARTE_FREIGABE_zu_BETRIEB_UN : in std_logic;
        i_WARTE_FREIGABE_zu_FEHLER : in std_logic;
        --Uebergaenge von BETRIEB_UN
        i_BETRIEB_UN_zu_WARTE_FREIGABE : in std_logic;
        i_BETRIEB_UN_zu_FEHLER : in std_logic;
        i_BETRIEB_UN_zu_BETRIEB_HN : in std_logic;
        --Uebergaenge von BETRIEB_HN
        i_BETRIEB_HN_zu_WARTE_FREIGABE : in std_logic;
        i_BETRIEB_HN_zu_FEHLER : in std_logic;
        i_BETRIEB_HN_zu_BETRIEB_UN : in std_logic;
        --Uebergaenge von FEHLER
        i_FEHLER_zu_ZK_VORLADEN : in std_logic;
        i_FEHLER_zu_WARTE_FREIGABE : in std_logic;
        i_state : in std_logic_vector (2 downto 0);
        i_freig_FPGA : in std_logic;
        i_freig_Reg_UN : in std_logic;
        i_freig_Reg_HN : in std_logic;
        i_quit : in std_logic;
        i_reset_PLL : in std_logic
    );
end component;

--Zustandsautomat Vorverarbeitung
--Uebergaenge von ZK_VORLADEN
signal r_ZK_VORLADEN_zu_ZUSCHALTEN_UN : std_logic := '0';
--Uebergaenge von ZUSCHALTEN_UN
signal r_ZUSCHALTEN_UN_zu_ZK_VORLADEN : std_logic := '0';
signal r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : std_logic := '0';
--Uebergaenge von WARTE_FREIGABE
signal r_WARTE_FREIGABE_zu_ZK_VORLADEN : std_logic := '0';
signal r_WARTE_FREIGABE_zu_BETRIEB_UN : std_logic := '0';
signal r_WARTE_FREIGABE_zu_FEHLER : std_logic := '0';
--Uebergaenge von BETRIEB_UN
signal r_BETRIEB_UN_zu_WARTE_FREIGABE : std_logic := '0';
signal r_BETRIEB_UN_zu_FEHLER : std_logic := '0';
signal r_BETRIEB_UN_zu_BETRIEB_HN : std_logic := '0';
--Uebergaenge von BETRIEB_HN
signal r_BETRIEB_HN_zu_WARTE_FREIGABE : std_logic := '0';
signal r_BETRIEB_HN_zu_FEHLER : std_logic := '0';
signal r_BETRIEB_HN_zu_BETRIEB_UN : std_logic := '0';
--Uebergaenge von FEHLER
signal r_FEHLER_zu_ZK_VORLADEN : std_logic := '0';
signal r_FEHLER_zu_WARTE_FREIGABE : std_logic := '0';

--Timing
signal r_Fertig_Vorver_Zustandsautomat : std_logic;

--Debug Zwischensignale
signal r_state : std_logic_vector (2 downto 0) := (others => '0');
signal r_freig_FPGA : std_logic := '0';
signal r_freig_Reg_UN : std_logic := '0';
signal r_freig_Reg_HN : std_logic := '0';
signal r_quit : std_logic := '0';
signal r_reset_PLL : std_logic := '0';

begin

Zustandsaut_Vorverarbeitung : Zustandsautomat_Vorverarb
Port map (
    i_clk  => i_clk,
    -- Fehlereingaben
    i_failure_sum => i_failure_sum,
    i_no_failure_uC => i_no_failure_uC,
    -- Freigaben OPAL
    i_freig_OPAL_Zusch_HN => i_freig_OPAL_Zusch_HN,
    i_freig_OPAL_UN => i_freig_OPAL_UN,
    i_freig_OPAL_HN => i_freig_OPAL_HN,
    i_quit_OPAL => i_quit_OPAL,
    i_reset_PLL_OPAL => i_reset_PLL_OPAL,
    -- ZK Spannung
    i_U_ZK => i_U_ZK,
    -- Grenzwerte
    i_U_ZK_min_Zusch => i_U_ZK_min_Zusch,
	-- Startsignal
	i_Start => i_Start,
    
    --Uebergaenge von ZK_VORLADEN
	o_ZK_VORLADEN_zu_ZUSCHALTEN_UN => r_ZK_VORLADEN_zu_ZUSCHALTEN_UN,
	--Uebergaenge von ZUSCHALTEN_UN
	o_ZUSCHALTEN_UN_zu_ZK_VORLADEN => r_ZUSCHALTEN_UN_zu_ZK_VORLADEN,
	o_ZUSCHALTEN_UN_zu_WARTE_FREIGABE => r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE,
	--Uebergaenge von WARTE_FREIGABE
	o_WARTE_FREIGABE_zu_ZK_VORLADEN => r_WARTE_FREIGABE_zu_ZK_VORLADEN,
	o_WARTE_FREIGABE_zu_BETRIEB_UN => r_WARTE_FREIGABE_zu_BETRIEB_UN,
	o_WARTE_FREIGABE_zu_FEHLER => r_WARTE_FREIGABE_zu_FEHLER,
	--Uebergaenge von BETRIEB_UN
	o_BETRIEB_UN_zu_WARTE_FREIGABE => r_BETRIEB_UN_zu_WARTE_FREIGABE,
	o_BETRIEB_UN_zu_FEHLER => r_BETRIEB_UN_zu_FEHLER,
	o_BETRIEB_UN_zu_BETRIEB_HN => r_BETRIEB_UN_zu_BETRIEB_HN,
	--Uebergaenge von BETRIEB_HN
	o_BETRIEB_HN_zu_WARTE_FREIGABE => r_BETRIEB_HN_zu_WARTE_FREIGABE,
	o_BETRIEB_HN_zu_FEHLER => r_BETRIEB_HN_zu_FEHLER,
	o_BETRIEB_HN_zu_BETRIEB_UN => r_BETRIEB_HN_zu_BETRIEB_UN,
	--Uebergaenge von FEHLER
	o_FEHLER_zu_ZK_VORLADEN => r_FEHLER_zu_ZK_VORLADEN,
	o_FEHLER_zu_WARTE_FREIGABE => r_FEHLER_zu_WARTE_FREIGABE,
	--Fertigsignal
	o_Fertig => r_Fertig_Vorver_Zustandsautomat
);

Zustandsaut : Zustandsautomat_ohneStartFertig
Port map (
    i_clk  => i_clk,
    --Weitere Eingaben
    i_quit_OPAL => i_quit_OPAL,
    i_reset_PLL_OPAL => i_reset_PLL_OPAL,
    --Uebergaenge von ZK_VORLADEN
	i_ZK_VORLADEN_zu_ZUSCHALTEN_UN => r_ZK_VORLADEN_zu_ZUSCHALTEN_UN,
	--Uebergaenge von ZUSCHALTEN_UN
	i_ZUSCHALTEN_UN_zu_ZK_VORLADEN => r_ZUSCHALTEN_UN_zu_ZK_VORLADEN,
	i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE => r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE,
	--Uebergaenge von WARTE_FREIGABE
	i_WARTE_FREIGABE_zu_ZK_VORLADEN => r_WARTE_FREIGABE_zu_ZK_VORLADEN,
	i_WARTE_FREIGABE_zu_BETRIEB_UN => r_WARTE_FREIGABE_zu_BETRIEB_UN,
	i_WARTE_FREIGABE_zu_FEHLER => r_WARTE_FREIGABE_zu_FEHLER,
	--Uebergaenge von BETRIEB_UN
	i_BETRIEB_UN_zu_WARTE_FREIGABE => r_BETRIEB_UN_zu_WARTE_FREIGABE,
	i_BETRIEB_UN_zu_FEHLER => r_BETRIEB_UN_zu_FEHLER,
	i_BETRIEB_UN_zu_BETRIEB_HN => r_BETRIEB_UN_zu_BETRIEB_HN,
	--Uebergaenge von BETRIEB_HN
	i_BETRIEB_HN_zu_WARTE_FREIGABE => r_BETRIEB_HN_zu_WARTE_FREIGABE,
	i_BETRIEB_HN_zu_FEHLER => r_BETRIEB_HN_zu_FEHLER,
	i_BETRIEB_HN_zu_BETRIEB_UN => r_BETRIEB_HN_zu_BETRIEB_UN,
	--Uebergaenge von FEHLER
	i_FEHLER_zu_ZK_VORLADEN => r_FEHLER_zu_ZK_VORLADEN,
	i_FEHLER_zu_WARTE_FREIGABE => r_FEHLER_zu_WARTE_FREIGABE,
	-- Startsignal
	--i_Start => r_Fertig_Vorver_Zustandsautomat,
    
    --Ausgaben
    o_state => r_state,               -- Zustand 3 Bit wird an uC uebermittelt ueber das Bussystem
    o_freig_FPGA => r_freig_FPGA,     -- Hardwarefreigabe --
    o_freig_Reg_UN => r_freig_Reg_UN,
    o_freig_Reg_HN => r_freig_Reg_HN,
    o_quit => r_quit,
    o_reset_PLL => r_reset_PLL
);

o_state <= r_state;           
o_freig_FPGA <= r_freig_FPGA;
o_freig_Reg_UN <= r_freig_Reg_UN;
o_freig_Reg_HN <= r_freig_Reg_HN;
o_quit <= r_quit;
o_reset_PLL <= r_reset_PLL;

--Debug_Zustandsaut : Debug_Zustandsautomat
--Port map (
--    i_clk => i_clk_5MHz_debug,
--    i_failure_sum => i_failure_sum,
--    i_no_failure_uC => i_no_failure_uC,
--    -- Freigaben OPAL
--    i_freig_OPAL_Zusch_HN => i_freig_OPAL_Zusch_HN,
--    i_freig_OPAL_UN => i_freig_OPAL_UN,
--    i_freig_OPAL_HN => i_freig_OPAL_HN,
--    i_quit_OPAL => i_quit_OPAL,
--    i_reset_PLL_OPAL => i_reset_PLL_OPAL,
--    -- ZK Spannung
--    i_U_ZK => i_U_ZK,
--    -- Grenzwerte
--    i_U_ZK_min_Zusch => i_U_ZK_min_Zusch,
--    --Uebergaenge von ZK_VORLADEN
--    i_ZK_VORLADEN_zu_ZUSCHALTEN_UN => r_ZK_VORLADEN_zu_ZUSCHALTEN_UN,
--    --Uebergaenge von ZUSCHALTEN_UN
--    i_ZUSCHALTEN_UN_zu_ZK_VORLADEN => r_ZUSCHALTEN_UN_zu_ZK_VORLADEN,
--    i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE => r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE,
--    --Uebergaenge von WARTE_FREIGABE
--    i_WARTE_FREIGABE_zu_ZK_VORLADEN => r_WARTE_FREIGABE_zu_ZK_VORLADEN,
--    i_WARTE_FREIGABE_zu_BETRIEB_UN => r_WARTE_FREIGABE_zu_BETRIEB_UN,
--    i_WARTE_FREIGABE_zu_FEHLER => r_WARTE_FREIGABE_zu_FEHLER,
--    --Uebergaenge von BETRIEB_UN
--    i_BETRIEB_UN_zu_WARTE_FREIGABE => r_BETRIEB_UN_zu_WARTE_FREIGABE,
--    i_BETRIEB_UN_zu_FEHLER => r_BETRIEB_UN_zu_FEHLER,
--    i_BETRIEB_UN_zu_BETRIEB_HN => r_BETRIEB_UN_zu_BETRIEB_HN,
--    --Uebergaenge von BETRIEB_HN
--    i_BETRIEB_HN_zu_WARTE_FREIGABE => r_BETRIEB_HN_zu_WARTE_FREIGABE,
--    i_BETRIEB_HN_zu_FEHLER => r_BETRIEB_HN_zu_FEHLER,
--    i_BETRIEB_HN_zu_BETRIEB_UN => r_BETRIEB_HN_zu_BETRIEB_UN,
--    --Uebergaenge von FEHLER
--    i_FEHLER_zu_ZK_VORLADEN => r_FEHLER_zu_ZK_VORLADEN,
--    i_FEHLER_zu_WARTE_FREIGABE => r_FEHLER_zu_WARTE_FREIGABE,
--    i_state => r_state,
--    i_freig_FPGA => r_freig_FPGA,
--    i_freig_Reg_UN => r_freig_Reg_UN,
--    i_freig_Reg_HN => r_freig_Reg_HN,
--    i_quit => r_quit,
--    i_reset_PLL => r_reset_PLL
--);


end Structural;
