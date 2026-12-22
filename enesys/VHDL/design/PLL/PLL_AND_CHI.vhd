----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Nachtigall
-- 
-- Create Date: 24.02.2022 11:14:25
-- Design Name: 
-- Module Name: PLL_AND_CHI - Structural
-- Project Name: DFIG_WK1_M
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

entity PLL_AND_CHI is
Port(
	-- inputs
    i_clk_100MHz		       		: in  STD_LOGIC;
    i_clk_cd2   		       		: in  STD_LOGIC;
    i_Reset							: in  STD_LOGIC;
    i_Start							: in  STD_LOGIC;
	i_th_m							: in sfixed ( 2 downto -21);	-- in [-pi,pi]
	i_U_N_alpha						: in sfixed (10 downto -13);	-- Netzspannung
	i_U_N_beta						: in sfixed (10 downto -13);
	-- outputs
	o_th_PsiN						: out sfixed ( 2 downto -21);
	o_chi_r							: out sfixed ( 2 downto -21);
	
	o_Fertig  						: out STD_LOGIC
);
end PLL_AND_CHI;


architecture Structural of PLL_AND_CHI is

-- # componets #


component FIFO_sfixed is
    generic (
        decimalBits : integer;
        fractionalBits: integer
        );
    Port (
        i_clkWriting : in STD_LOGIC;
        i_clkReading : in STD_LOGIC;
        i_data       : in  sfixed (decimalBits downto fractionalBits);
        o_data       : out sfixed (decimalBits downto fractionalBits)
    );
end component;


component FIFO_std is
Port (
	i_clkWriting : in STD_LOGIC;
	i_clkReading : in STD_LOGIC;
	i_data       : in  STD_LOGIC;
	o_data       : out STD_LOGIC
);
end component;

component stretchPulse is
Port ( 
    i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
    i_delay_counts     : in integer range 0 to 2047; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_signal           : in STD_LOGIC; -- Eingangssignal
    o_signal_streched  : out STD_LOGIC  -- Ausgangssignal
);
end component;

component resize_sfixed is
Generic (
    a : integer;        -- Eingangswert im Q-Format Qa.b
    b : integer;
    c : integer;        -- Ausgangswert im Q-Format Qc.d
    d : integer
);
Port (
    i_ab  : in sfixed (a downto b);     --Eingangswert
    o_cd  : out sfixed (c downto d)    --Ausgangswert
);
end component;


COMPONENT SVEPLL is
Port ( 
	i_Clk		: in  STD_LOGIC;				-- 100 MHz, da Regelungszyklus mit 20 us festgelegt ist!
	i_Reset		: in  STD_LOGIC; 
	i_Start		: in  STD_LOGIC;
	i_w_alpha	: in  sfixed (10 downto -7);
	i_w_beta	: in  sfixed (10 downto -7);
	o_theta		: out sfixed (2 downto -21);
	o_Fertig	: out STD_LOGIC
);
end COMPONENT;


COMPONENT compute_chi_r is
generic (
	p			: sfixed (3 downto 0)			-- Polpaarzahl
);
Port (
    i_clk      : in STD_LOGIC;              -- Clock
    i_Reset	   : in STD_LOGIC; 
    i_Start    : in STD_LOGIC;
	i_th_PsiN  : in  sfixed ( 2 downto -21); -- in [-pi,pi]
    i_th_m     : in  sfixed ( 2 downto -21); -- in [-pi,pi]
    o_chi_r    : out sfixed ( 2 downto -21); -- in [-pi,pi]
    o_fertig   : out STD_LOGIC
);
end COMPONENT;

-- ################################################################################################################


-- # SIGNALE #
-- Entity Signale
signal r_Start			: STD_LOGIC := '0'; -- wird hier streng genommen nicht benoetigt
signal r_Fertig			: STD_LOGIC := '0';

--signal r_U_N_alpha, r_U_N_beta	: sfixed (10 downto -7) := (others => '0');



-- PLL und FIFO -> cd2 = clock domain 2
signal r_Reset_PLL              : std_logic := '0';  
signal r_Reset_PLL_cd2          : STD_LOGIC := '0';
--signal r_Trig_RegZyk_und_SigKon_cd2 : std_logic := '0';
signal r_Fertig_PLL			      : STD_LOGIC := '0';
signal r_Fertig_PLL_cd2         : STD_LOGIC := '0';
--signal r_Start_KS_Trafo_cd2     : STD_LOGIC := '0';
--signal i_th_m_cd2			    : sfixed (2 downto -21) := (others => '0');
signal r_U_N_alpha_10_7         : sfixed (10 downto -7) := (others => '0');
signal r_U_N_beta_10_7          : sfixed (10 downto -7) := (others => '0');
signal r_U_N_alpha_10_7_cd2     : sfixed (10 downto -7) := (others => '0');
signal r_U_N_beta_10_7_cd2      : sfixed (10 downto -7) := (others => '0');
signal r_theta_PLL              : sfixed (2 downto -21) := (others => '0');
signal r_theta_PLL_cd2          : sfixed (2 downto -21) := (others => '0');



-- # Winkel #
signal r_th_PsiN		: sfixed (2 downto -21) := (others => '0');
signal r_chi_r			: sfixed (2 downto -21) := (others => '0');
signal r_th_m			: sfixed (2 downto -21) := (others => '0');


signal r_Start_cd2		: STD_LOGIC := '0';

-- fertig Signale
--signal r_fertig_PLL		: STD_LOGIC := '0';
signal r_fertig_chi	    : STD_LOGIC := '0';
signal r_fertig_rs		: STD_LOGIC := '0';



--signal i_Start_missing : STD_LOGIC := '0';

-- ################################################################################################################


attribute mark_debug : string;
--attribute mark_debug of i_Start_missing  : signal is "true";
--attribute mark_debug of i_Start  : signal is "true";
attribute mark_debug of i_clk_cd2           : signal is "true";
attribute mark_debug of r_Reset_PLL         : signal is "true";
attribute mark_debug of r_Reset_PLL_cd2     : signal is "true";
attribute mark_debug of i_Start             : signal is "true";
attribute mark_debug of r_Start_cd2         : signal is "true";
attribute mark_debug of r_Fertig_PLL_cd2    : signal is "true";
attribute mark_debug of r_Fertig_PLL        : signal is "true";

-- ################################################################################################################


begin

 -- # Instanzen #
 
-- ######### PLL resize #########
PLL_res_U_Netz_alpha : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
    i_ab => i_U_N_alpha,
    o_cd  => r_U_N_alpha_10_7
);


PLL_res_U_Netz_beta : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
    i_ab => i_U_N_beta,
    o_cd  => r_U_N_beta_10_7
);

-- ######### PLL FIFO #########

PLL_reset_stretchPulse : stretchPulse
Port map ( 
    i_clk_100MHz       => i_clk_100MHz,
    i_delay_counts     => 3,
    i_signal           => r_Reset_PLL,
    o_signal_streched  => r_Reset_PLL_cd2
);

PLL_start_stretchPulse : stretchPulse
Port map ( 
    i_clk_100MHz       => i_clk_100MHz,
    i_delay_counts     => 3,
    i_signal           => i_Start,
    o_signal_streched  => r_Start_cd2
);

-- FIFO sfixed
FIFO_sf_alpha : FIFO_sfixed
generic map (
    decimalBits => 10,
    fractionalBits => -7
    )
Port map (
    i_clkWriting => i_clk_100MHz,
    i_clkReading => i_clk_cd2,
    i_data       => r_U_N_alpha_10_7,
    o_data       => r_U_N_alpha_10_7_cd2
);

-- FIFO sfixed
FIFO_sf_beta : FIFO_sfixed
generic map (
    decimalBits => 10,
    fractionalBits => -7
    )
Port map (
    i_clkWriting => i_clk_100MHz,
    i_clkReading => i_clk_cd2,
    i_data       => r_U_N_beta_10_7,
    o_data       => r_U_N_beta_10_7_cd2
);

-- FIFO sfixed
FIFO_sf_chi_r : FIFO_sfixed
generic map (
    decimalBits => 2,
    fractionalBits => -21
    )
Port map (
    i_clkWriting => i_clk_cd2,
    i_clkReading => i_clk_100MHz,
    i_data       => r_theta_PLL_cd2,
    o_data       => r_theta_PLL
);

-- FIFO STD
FIFO_PLL_fertig : FIFO_std
Port map (
	i_clkWriting => i_clk_cd2,   
	i_clkReading => i_clk_100MHz,
	i_data       => r_Fertig_PLL_cd2,
	o_data       => r_Fertig_PLL
);

-- cd2 ==> clock domain 2
SVEPLL_UN : SVEPLL
  Port map ( 
    i_Clk     => i_clk_cd2, --r_clk_100MHz,
    i_Reset   => r_Reset_PLL_cd2,
    i_Start   => r_Start_cd2,
    i_w_alpha => r_U_N_alpha_10_7_cd2,
    i_w_beta  => r_U_N_beta_10_7_cd2,
    o_theta   => r_theta_PLL_cd2,
    o_Fertig  => r_Fertig_PLL_cd2
  );
  




ChiR: compute_chi_r
Generic map ( p => to_sfixed(2,3,0)) -- p = 2
Port map(
	i_clk    	=> i_clk_100MHz,
	i_Reset  	=> r_Reset_PLL,
	i_Start  	=> r_fertig_PLL,
	i_th_PsiN  	=> r_theta_PLL, --r_th_PsiN,
	i_th_m   	=> i_th_m,
	o_chi_r  	=> r_chi_r,
	o_fertig 	=> r_fertig_chi
 );
 
 -- # Kombinatorik #
 
 r_Reset_PLL <= i_Reset;
 
o_Fertig	<= r_fertig_chi;
o_th_PsiN   <= r_theta_PLL; --r_th_PsiN;
o_chi_r		<= r_chi_r;


end Structural;