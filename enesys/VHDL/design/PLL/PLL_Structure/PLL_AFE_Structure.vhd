
-- PLL fuer HN und UN zusammen, getriggert mit 312,5MHz
--PLL benoetigt bei clk = 312,5MHz 820ns von start bis fertig
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;
use IEEE.NUMERIC_STD.ALL;

entity PLL_AFE_Structure is
    Port ( 
        i_clk : in std_logic;
        i_Start : in std_logic;
		i_Reset : in std_logic;
        i_U_alpha_HN, i_U_beta_HN  : in sfixed (10 downto -13);
		i_U_alpha_UN, i_U_beta_UN  : in sfixed (10 downto -13);
		i_U_HN_1, I_U_UN_1 : in sfixed (10 downto -13);
		i_i_d_UN_soll  : in sfixed (10 downto -13);
		i_freigabe_opal : in std_logic;
		o_Fertig : out std_logic;
		o_theta_HN, o_theta_UN   : out sfixed (2 downto -21);
		o_PLL_not_locked_HN : out std_logic;
		o_PLL_not_locked_UN : out std_logic;
		o_i_d_UN_soll : out sfixed (10 downto -13);
		-- BA Schierholz
		o_U_UN_PLL_alpha    : out sfixed (10 downto -7);
        o_jU_UN_PLL_beta    : out sfixed (10 downto -7);
		o_U_PSE_UN			: out sfixed (10 downto -7);							   
		o_trigger_sprung : out std_logic
        );
end PLL_AFE_Structure;

architecture Structural of PLL_AFE_Structure is

-- # KOMPONENTEN #

component sync_sollwert is
Port (
	--Inputs
		i_clk                           : in std_logic;
		i_Start                         : in  STD_LOGIC;
		i_Reset                         : in std_logic;
		i_theta_UN 						: in sfixed (2 downto -21);
		i_i_d_soll_UN					: in sfixed (10 downto -13);
		i_freigabe_opal 				: in std_logic;
	--Outputs
		o_sollwert 						: out sfixed (10 downto -13);
		o_trigger_sprung 				: out std_logic;
		o_Fertig  : out STD_LOGIC
);
end component;



component PLL_locked_pipeline is
    generic (
        decimalBits_theta    : integer;
        fractionalBits_theta : integer;
        decimalBits_U_N_1    : integer;
        fractionalBits_U_N_1 : integer
        );
    Port (
        i_clk 		    : in STD_LOGIC;
	    i_PLL_theta     : in sfixed (decimalBits_theta downto fractionalBits_theta);
	    i_U_N           : in sfixed (decimalBits_U_N_1 downto fractionalBits_U_N_1);
	    i_threshold_U_N : in sfixed (10 downto 0);
	    i_start : in std_logic;
        o_PLL_is_locked : out STD_LOGIC;
        o_Fertig : out STD_LOGIC
    );
end component;

component SR_latch_sum_2 is
  Port ( 
  i_clk : in std_logic;
  i_S1  : in std_logic;
  i_S2  : in std_logic;
  o_Q   : out std_logic
  );
end component;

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

component stretchPulse is
Port ( 
    i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
    i_delay_counts     : in integer range 0 to 2047; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_signal           : in STD_LOGIC; -- Eingangssignal
    o_signal_streched  : out STD_LOGIC  -- Ausgangssignal
);
end component;

component resize_sfixed is
    Generic
(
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

component SVEPLL is
Generic(
c_Ts : sfixed (0 downto -23)
);
  Port ( 
    i_Clk     : in  STD_LOGIC; -- 100 MHz
    i_Reset   : in  STD_LOGIC; 
    i_Start   : in  STD_LOGIC;
    i_w_alpha : in  sfixed (10 downto -7);
    i_w_beta  : in  sfixed (10 downto -7);
    o_theta   : out sfixed (2 downto -21);
		--Ba Schierholz 
	o_U       : out sfixed (10 downto -7);
    o_jU      : out sfixed (10 downto -7);
	o_U_PSE_db	:out sfixed (10 downto -7);							   
    o_Fertig  : out STD_LOGIC
  );
end component;


-- # SIGNALE #
--signal r_theta_PLL_HN, r_theta_PLL_UN     : sfixed (2 downto -21) := to_sfixed(0, 2, -21);

signal r_alpha_HN, r_alpha_UN : sfixed (10 downto -7)  := to_sfixed(0, 10, -7);
signal r_beta_HN, r_beta_UN : sfixed (10 downto -7)  := to_sfixed(0, 10, -7);

signal r_delay_counts_to_100MHz : integer range 0 to 2047 := 4;
signal r_Fertig_PLL_HN, r_Fertig_PLL_UN  : std_logic;
signal r_theta_PLL_HN, r_theta_PLL_UN     : sfixed (2 downto -21) := to_sfixed(0, 2, -21);
signal r_U_PLL_UN, r_jU_PLL_UN : sfixed (10 downto -7) := (others => '0');
signal r_U_PSE_UN : sfixed (10 downto -7) := (others => '0');
signal r_fertig_sync : std_logic;

--PLL locked Detection
signal r_PLL_locked_thresh_U : sfixed (10 downto 0) := (others => '0'); --Spannungsbereich außerhalb wird PLL locked geprueft
signal r_PLL_is_locked_HN : std_logic := '0';
signal r_PLL_is_locked_UN : std_logic := '0';
signal r_fertig_is_locked_HN : std_logic := '0';
signal r_fertig_is_locked_UN : std_logic := '0';


--attribute mark_debug : string;
--attribute mark_debug of i_start : signal is "true";
--attribute mark_debug of r_PLL_is_locked_HN    : signal is "true";
--attribute mark_debug of r_PLL_is_locked_UN    : signal is "true";

begin

--# INSTANZEN #


SYNC_SOLLWERT_MAJG : sync_sollwert
Port map(
	--Inputs
		i_clk                           => i_clk,
		i_Start                         => r_fertig_PLL_UN,
		i_Reset                         => i_Reset,
		i_theta_UN 						=> r_theta_PLL_UN,
		i_i_d_soll_UN					=> i_i_d_UN_soll,
		i_freigabe_opal 				=> i_freigabe_opal,
	--Outputs
		o_sollwert 						=> o_i_d_UN_soll,
		o_trigger_sprung 				=> o_trigger_sprung,
		o_Fertig => r_fertig_sync
);

PLL_res_alpha_HN : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
i_ab => i_U_alpha_HN,
o_cd  => r_alpha_HN
);

PLL_res_beta_HN  : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
i_ab => i_U_beta_HN,
o_cd  => r_beta_HN
);

PLL_res_alpha_UN : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
i_ab => i_U_alpha_UN,
o_cd  => r_alpha_UN
);

PLL_res_beta_UN  : resize_sfixed
Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -13,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -7
)
Port map (
i_ab => i_U_beta_UN,
o_cd  => r_beta_UN
);

PLL_HN : SVEPLL
Generic map(
c_Ts => to_sfixed(0.00000500,0,-23)
)
Port map ( 
    i_Clk     => i_clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_w_alpha => r_alpha_HN,
    i_w_beta  => r_beta_HN,
    o_theta   => r_theta_PLL_HN,
    o_Fertig  => r_Fertig_PLL_HN
  );
  
PLL_UN : SVEPLL
Generic map(
c_Ts => to_sfixed(0.00000500,0,-23)
)
Port map ( 
    i_Clk     => i_clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_w_alpha => r_alpha_UN,
    i_w_beta  => r_beta_UN,
    o_theta   => r_theta_PLL_UN,
	o_U       => r_U_PLL_UN,
    o_jU      => r_jU_PLL_UN, 
	o_U_PSE_db	=> r_U_PSE_UN, 						 						
    o_Fertig  => r_Fertig_PLL_UN
  );


PLL_Fertig:  SR_latch_sum_2
  Port map( 
  i_clk => i_clk,
  i_S1  => r_Fertig_PLL_HN,
  i_S2  => r_Fertig_PLL_UN,
  o_Q   => o_Fertig
  );
  
  PLL_locked_HN : PLL_locked_pipeline
generic map(
    decimalBits_theta    => 2,
    fractionalBits_theta => -21,
    decimalBits_U_N_1    => 10,
    fractionalBits_U_N_1 => -13
    )
Port map (
    i_clk 		    => i_clk,
    i_PLL_theta     => r_theta_PLL_HN,
    i_U_N           => i_U_HN_1,
    i_threshold_U_N => r_PLL_locked_thresh_U,
    i_start => i_Start,
    o_PLL_is_locked => r_PLL_is_locked_HN,
    o_Fertig => r_fertig_is_locked_HN --Nicht weiter verwendet
);

  PLL_locked_UN : PLL_locked_pipeline
generic map(
    decimalBits_theta    => 2,
    fractionalBits_theta => -21,
    decimalBits_U_N_1    => 10,
    fractionalBits_U_N_1 => -13
    )
Port map (
    i_clk 		    => i_clk,
    i_PLL_theta     => r_theta_PLL_UN,
    i_U_N           => i_U_UN_1,
    i_threshold_U_N => r_PLL_locked_thresh_U,
    i_start => i_Start,
    o_PLL_is_locked => r_PLL_is_locked_UN,
    o_Fertig => r_fertig_is_locked_UN --Nicht weiter verwendet
);




--# KOMBINATORIK #
r_PLL_locked_thresh_U <= to_sfixed(130,10,0); -- Threshold fuer Ueberpruefung Einrastung PLL
o_theta_HN <=r_theta_PLL_HN;
o_theta_UN <= r_theta_PLL_UN;
o_U_UN_PLL_alpha <= r_U_PLL_UN;
o_jU_UN_PLL_beta <= r_jU_PLL_UN;
o_U_PSE_UN		<= r_U_PSE_UN;						  									  
o_PLL_not_locked_HN <= not r_PLL_is_locked_HN;
o_PLL_not_locked_UN <= not r_PLL_is_locked_UN;
end Structural;