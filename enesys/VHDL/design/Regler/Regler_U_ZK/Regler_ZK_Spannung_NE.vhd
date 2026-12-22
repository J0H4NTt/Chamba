----------------------------------------------------------------------------------
-- Company: 
-- Engineer: B. Spichartz
-- 
-- Create Date: 29.03.2022
-- Design Name: 
-- Module Name: Regler_ZK_Spannung - Structure
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- ZK-Regler mit Quadrierung der Sollwerte und Istwerte, Differenzbildung und PI mit Anti-Windup
--
-- Dependencies: 
-- 
-- Revision:
--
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

entity Regler_ZK_Spannung_NE is
  --Generic(
  --  Wartezeit_sanft_Zuschalten_max : integer --Maximalwert fuer Zeit wo der Sollwert auf Startwert des Istwerts gehalten wird -> 100000*0,1 ms = 10 s
  --);
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Clk_5MHz_Deb : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    
    --i_Wartezeit_sanft_Zuschalten : in integer range 0 to Wartezeit_sanft_Zuschalten_max;
    --i_Offset_U_ZK_Zuschalten : in sfixed (10 downto -13);
    
    i_U_ZK_Soll  : in sfixed(10 downto -13);
    i_U_ZK : in sfixed(10 downto -13);
    i_U_ZK_gegl : in sfixed(10 downto -13);
    i_lim_d_flag : in STD_LOGIC;
    i_kp_U_ZK : in sfixed (-4 downto -14); --Erwarteter Wert: k_p = -2.5693e-04
    i_ki_U_ZK : in sfixed (0 downto -10); --Erwarteter Wert: k_I = -0.0111
    
    o_i_d_Soll : out sfixed(10 downto -13);
    o_Fertig    : out STD_LOGIC
  );
end Regler_ZK_Spannung_NE;

architecture Structure of Regler_ZK_Spannung_NE is

--# COMPONENT #

--component Zuschaltlogik_U_ZK_Sollwert is
--Generic (
--	signal_from		: integer;
--	signal_downto	: integer
--	--Wartezeit_max : integer --Maximalwert fuer Zeit die Eingabe Istwert gehalten wird -> 10000*0,1 ms = 1 s
--);
--Port ( 
--i_clk   : in std_logic;
--i_Start : in std_logic;
----i_Wartezeit : in integer range 0 to Wartezeit_max;
--i_Trigger : in  STD_LOGIC;
--i_Istwert: in sfixed (signal_from downto signal_downto);
--i_Sollwert: in sfixed (signal_from downto signal_downto);
----i_Offset : in sfixed (signal_from downto signal_downto);
--o_Sollwert: out sfixed (signal_from downto signal_downto);
--o_Fertig  : out STD_LOGIC;
--o_Zuschaltprozess_Aktiv : out STD_LOGIC
--);
--end component;

component Quadrierer_Generic is
Generic(
    in_from        : integer:=  10; -- in_from+in_downto=24
    in_downto      : integer:= -13;
    out_from        : integer:=  20; --out_from=2*in_from und Maximal out_from=2*in_from+1
    out_downto      : integer:= -3   --Maximal neg. Wert: out_downto=2*in_downto
);
Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_x_Wert  : in sfixed(in_from downto in_downto);
    o_x_Wert_Quadr     : out sfixed(out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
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

component subtrahierer_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Minuend       : in  sfixed (in_from1 downto in_downto1);
    i_Subtrahend    : in  sfixed (in_from2 downto in_downto2);
    o_Differenz     : out sfixed (out_from downto out_downto)
     );
end component;

component AWU is
Generic(
    ks_is_pos   : STD_LOGIC := '1'; -- positive Streckenverstaerkung
	e_from		: integer	:= 10;
	e_downto	: integer	:= -13;
	u_from		: integer	:= 10;
	u_downto	: integer	:= -13
);
Port(
	i_clk		: in STD_LOGIC;
	i_Reset		: in STD_LOGIC;
	i_Start		: in STD_LOGIC;
	
	i_e			: in sfixed (e_from downto e_downto);
	i_u			: in sfixed (u_from downto u_downto);
	i_lim_flag	: in STD_LOGIC;
	
	o_e_AWU		: out sfixed(e_from downto e_downto);
	o_Fertig	: out STD_LOGIC
);
end component;

component PI_Regler_Kleine_Reglerpar is
Generic(
	In_from		: integer	:= 20;		-- Range der Regelabweichung
	In_downto	: integer	:= -3;
	Vor_I_Reg_from : integer	:= 18;		-- Range vor I_Regler
	Vor_I_Reg_downto : integer	:= -5;
	Out_from	: integer	:= 10;		-- Range des Ausgangs des PI-Reglers
	Out_downto	: integer	:= -13;
	kP_from		: integer	:= -9;		-- Range des P-Anteils
	kP_downto	: integer	:= -19;
	kI_from		: integer	:= -3;		-- Range des I-Anteils
	kI_downto	: integer	:= -13
	--DI_from		: integer	:= 5;		-- nach Integration mit DI
	--DI_downto	: integer	:= -43
);
Port (
	i_clk			: in STD_LOGIC;								-- Clock
	i_Start			: in STD_LOGIC;								-- Start
	i_Reset			: in STD_LOGIC;								-- Reset des PI-Reglers -- zurcksetzen des Integratorzustands
    i_Ts			: in  sfixed (0 downto -23); 				-- 24 bit Breit, 119 ns Aufloesung
	i_kp			: in  sfixed (kP_from downto kP_downto);	-- P-Anteil
	i_ki			: in  sfixed (kI_from downto kI_downto);	-- I-Anteil
    i_e				: in  sfixed (In_from downto In_downto);	-- Regelabweichung
	i_e_AWU			: in  sfixed (In_from downto In_downto);	-- Regelabweichung nach AWU fr I-Anteil
	o_u				: out sfixed (Out_from downto Out_downto);	-- Sollwert nach PI-Regler
	o_Fertig		: out STD_LOGIC								-- Fertig Signal 
);
end component;

component Debug_U_ZK_Regler is
Port (
    i_clk           : in STD_LOGIC;
    
    i_Start_ZK_Regler : in STD_LOGIC;
    i_Fertig_Quadr_Soll : in STD_LOGIC;
    i_Fertig_Quadr_Ist : in STD_LOGIC;
    i_Fertig_Quadr : in STD_LOGIC;
    i_Fertig_Regelabweichung : in STD_LOGIC;
    i_Fertig_AWU : in STD_LOGIC;
    i_Fertig_ZK_Regler : in STD_LOGIC;
    
    i_U_ZK_Soll : in sfixed(10 downto -13);
    i_U_ZK_Soll_Quadr : in sfixed(20 downto -3);
    i_U_ZK : in sfixed(10 downto -13);
    i_U_ZK_Quadr : in sfixed(20 downto -3);
    i_e_U_ZK : in sfixed(20 downto -3);
    i_e_AWU_U_ZK : in sfixed(20 downto -3);
    i_i_d_Soll : in sfixed(10 downto -13)
);
end component;

component Tiefpass_generic_Initialisierung_Variabel is
generic (
    in_from     : integer;
    in_downto   : integer;
    out_from    : integer;
    out_downto  : integer;
    i_T         : sfixed (0 downto -32); -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling  : sfixed (0 downto -32) -- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    i_init_value : in sfixed (in_from downto in_downto);
    o_filtered  : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end component;

component rate_Limiter_initialised is 
generic (
    in_from     : integer:=  10;
    in_downto   : integer:= -13;
    out_from    : integer:=  10;
    out_downto  : integer:= -13;
    i_Normierung: sfixed (20 downto 0)  := to_sfixed(490000, 10, 0);
    i_T         : sfixed (0 downto -32) := to_sfixed(0.00079577472, 0, -32); -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling  : sfixed (0 downto -32) := to_sfixed(0.0001, 0, -32)-- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001; 5 us = 0.000005 => 200 kHz
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    i_init_value : in sfixed (in_from downto in_downto);
    o_limited    : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end component;



component Multiport_Switch_2_Werte is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Auswahl : in std_logic; --Wert 0 -> Signal 1 durchleiten, Wert 1 -> Signal 2 durchleiten, 
    i_signal_in_1 : in sfixed (signal_from downto signal_downto);
    i_signal_in_2 : in sfixed (signal_from downto signal_downto);
    o_signal_out : out sfixed (signal_from downto signal_downto);
    o_Fertig  : out STD_LOGIC
);
end component;


--# SIGNALE #

--signal r_U_ZK_Soll : sfixed(10 downto -13) := to_sfixed(0,20,-3);
signal r_U_ZK_soll_limited : sfixed (10 downto -13):= to_sfixed(0,10,-13);
signal r_U_ZK_Soll_Quadr, r_U_ZK_Quadr : sfixed(20 downto -3) := to_sfixed(0,20,-3);
signal r_U_ZK_Soll_Quadr_gegl : sfixed(20 downto -3) := to_sfixed(0,20,-3);

signal r_e_U_ZK, r_e_AWU_U_ZK : sfixed(20 downto -3) := to_sfixed(0,20,-3);
--signal r_e_U_ZK_ges : sfixed(20 downto -3) := to_sfixed(0,20,-3);
signal r_i_d_Soll  : sfixed(10 downto -13);

signal c_Ts : sfixed (0 downto -23) := to_sfixed(0.000005,0,-23);

--signal r_Zuschaltprozess_Aktiv : STD_LOGIC := '0';

--signal r_Fertig_Zuschaltlogik_U_ZK : STD_LOGIC := '0';
signal r_Fertig_Quadr_Soll : STD_LOGIC := '0';
signal r_Fertig_TP_U_ZK_Soll : STD_LOGIC := '0';
signal r_Fertig_Limiter_U_ZK_sol : STD_LOGIC := '0'; 
signal r_Fertig_Quadr_ist : STD_LOGIC := '0';
signal r_Fertig_Quadr : STD_LOGIC := '0';
signal r_Fertig_Regelabweichung : STD_LOGIC := '0';
--signal r_Fertig_Switch_e : STD_LOGIC := '0';
signal r_Fertig_AWU : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

begin

--# KOMBINATORIK #
o_i_d_Soll <= r_i_d_Soll;
o_Fertig <= r_Fertig;


--# PROZESSE #

--Zuschaltlogik : Zuschaltlogik_U_ZK_Sollwert
--Generic map (
--	signal_from		=> 10,
--	signal_downto	=> -13
--	--Wartezeit_max => 10 --Wartezeit_sanft_Zuschalten_max
--)
--Port map ( 
--i_clk   => i_Clk,
--i_Start => i_Start,
----i_Wartezeit => 0,--i_Wartezeit_sanft_Zuschalten,
--i_Trigger => i_Reset,
--i_Istwert => i_U_ZK,
--i_Sollwert => i_U_ZK_Soll,
----i_Offset => to_sfixed(0,10,-13),--i_Offset_U_ZK_Zuschalten,
--o_Sollwert => r_U_ZK_Soll,
--o_Fertig => r_Fertig_Zuschaltlogik_U_ZK,
--o_Zuschaltprozess_Aktiv => r_Zuschaltprozess_Aktiv
--);

Quadriere_Sollwert : Quadrierer_Generic
Generic map(
    in_from =>  10, -- in_from+in_downto=24
    in_downto => -13,
    out_from =>  20, --out_from=2*in_from und Maximal out_from=2*in_from+1
    out_downto => -3   --Maximal neg. Wert: out_downto=2*in_downto
)
Port map ( 
    i_Clk => i_Clk,
    i_Reset => i_Reset,
    i_Start => i_Start, --r_Fertig_Zuschaltlogik_U_ZK,
    i_x_Wert => i_U_ZK_Soll,--r_U_ZK_Soll,
    o_x_Wert_Quadr => r_U_ZK_Soll_Quadr,
    o_Fertig => r_Fertig_Quadr_Soll
);

Quadriere_Istwert : Quadrierer_Generic
Generic map(
    in_from =>  10, -- in_from+in_downto=24
    in_downto => -13,
    out_from =>  20, --out_from=2*in_from und Maximal out_from=2*in_from+1
    out_downto => -3   --Maximal neg. Wert: out_downto=2*in_downto
)
Port map ( 
    i_Clk => i_Clk,
    i_Reset => i_Reset,
    i_Start => i_Start,
    i_x_Wert => i_U_ZK,
    o_x_Wert_Quadr => r_U_ZK_Quadr,
    o_Fertig => r_Fertig_Quadr_Ist
);

RS_PI : SR_latch_sum_2
Port map(
    i_clk   => i_clk,
    i_S1    => r_Fertig_Quadr_Soll,
    i_S2    => r_Fertig_Quadr_Ist,
    o_Q     => r_Fertig_Quadr
);

--Sollwert_U_ZK_Tiefpass : Tiefpass_generic_Initialisierung_Variabel
--generic map(
--    in_from     => 20,
--    in_downto   => -3,
--    out_from    => 20,
--    out_downto  => -3,
--    i_T         => to_sfixed(0.012663790306010, 0, -32), --An Reglereinstellung Anpassen!
--    i_T_sampling  => to_sfixed (0.000005, 0, -32)
--)
--Port map( 
--    i_clk       => i_Clk,
--    i_Start     => r_Fertig_Quadr,
--    i_Reset     => i_Reset,
--    i_sig       => r_U_ZK_Soll_Quadr,
--    i_init_value => r_U_ZK_Quadr,
--    o_filtered  => r_U_ZK_Soll_Quadr_gegl,
--    o_Fertig    => r_Fertig_TP_U_ZK_Soll
--);

Tiefpass_Filterung_SymOptim : Tiefpass_generic_Initialisierung_Variabel
generic map(
    in_from     => 20,
    in_downto   => -3,
    out_from    => 20,
    out_downto  => -3,
    i_T         => to_sfixed(0.016973, 0, -32), --An Reglereinstellung Anpassen!
    i_T_sampling  => to_sfixed (0.000005, 0, -32)
)
Port map( 
    i_clk       => i_Clk,
    i_Start     => r_Fertig_Quadr,
    i_Reset     => i_Reset,
    i_sig       => r_U_ZK_Soll_Quadr,
    i_init_value => r_U_ZK_Quadr,
    o_filtered  => r_U_ZK_Soll_Quadr_gegl,
    o_Fertig    => r_Fertig_TP_U_ZK_Soll
);


Regelabweichung_Berechnen : subtrahierer_sf_generic
Generic map(
    in_from1      => 20,
    in_downto1    => -3,
    in_from2      => 20, 
    in_downto2    => -3, 
    out_from      => 20, 
    out_downto    => -3
)
Port map(
    i_Clk               => i_Clk,   
    i_Reset             => i_Reset, 
    i_Start             => r_Fertig_TP_U_ZK_Soll, 
    o_Fertig            => r_Fertig_Regelabweichung,    
    i_minuend           => r_U_ZK_Soll_Quadr_gegl,
    i_Subtrahend        => r_U_ZK_Quadr,
    o_Differenz         => r_e_U_ZK
);

--Switch_Reglerabweichung_Zuschalten : Multiport_Switch_2_Werte
--Generic map (
--	signal_from		=>  20,
--	signal_downto	=> -3
--)
--Port map ( 
--    i_clk => i_clk,
--    i_Start => r_Fertig_Regelabweichung,
--    i_Auswahl => r_Zuschaltprozess_Aktiv,
--    i_signal_in_1 => r_e_U_ZK,
--    i_signal_in_2 => (others => '0'), --Während Zuschalten keine Reglerabweichung
--    o_signal_out => r_e_U_ZK_ges,
--    o_Fertig  => r_Fertig_Switch_e
--);

AWU_U_ZK : AWU
Generic map(
    ks_is_pos   => '1',
	e_from		=> 20,
	e_downto	=> -3,
	u_from		=> 20,
	u_downto	=> -3
)
Port map(
	i_clk		=>	i_clk,
	i_Reset		=>	i_Reset,
	i_Start		=>	r_Fertig_Regelabweichung, --r_Fertig_Switch_e,
	i_e			=>	r_e_U_ZK, --r_e_U_ZK_ges,
	i_u			=>	r_i_d_Soll,
	i_lim_flag	=>	i_lim_d_flag,
	o_e_AWU		=>	r_e_AWU_U_ZK,
	o_Fertig	=>	r_Fertig_AWU
);

PI_Regler_U_ZK : PI_Regler_Kleine_Reglerpar
Generic map(
	In_from		=> 20,
	In_downto	=> -3,
	Vor_I_Reg_from => 18,
	Vor_I_Reg_downto => -5,
	Out_from	=> 10,
	Out_downto	=> -13,
	kP_from		=> -4, --Erwarteter Wert: k_p = -2.5693e-04
	kP_downto	=> -14,
	kI_from		=> 0, --Erwarteter Wert: k_I = -0.0111
	kI_downto	=> -10
--	DI_from		=> 5,
--	DI_downto	=> -43
)
Port map(
	i_clk			=> i_clk,
	i_Start			=> r_Fertig_AWU,
	i_Reset			=> i_Reset,
	i_Ts			=> c_Ts,
	i_kp			=> i_kp_U_ZK,
	i_ki			=> i_ki_U_ZK,
    i_e				=> r_e_U_ZK, --r_e_U_ZK_ges,
	i_e_AWU			=> r_e_AWU_U_ZK,
	o_u				=> r_i_d_Soll,
	o_Fertig		=> r_Fertig
);

--Debug_U_ZK_Reg : Debug_U_ZK_Regler
--Port map (
--    i_clk                       => i_Clk_5MHz_Deb,
    
--    i_Start_ZK_Regler           => i_Start,
--    i_Fertig_Quadr_Soll         => r_Fertig_Quadr_Soll,
--    i_Fertig_Quadr_Ist          => r_Fertig_Quadr_Ist,
--    i_Fertig_Quadr              => r_Fertig_Quadr,
--    i_Fertig_Regelabweichung    => r_Fertig_Regelabweichung,
--    i_Fertig_AWU                => r_Fertig_AWU,
--    i_Fertig_ZK_Regler          => r_Fertig,
    
--    i_U_ZK_Soll                 => i_U_ZK_Soll, --r_U_ZK_Soll,
--    i_U_ZK_Soll_Quadr           => r_U_ZK_Soll_Quadr_gegl,
--    i_U_ZK                      => i_U_ZK,
--    i_U_ZK_Quadr                => r_U_ZK_Quadr,
--    i_e_U_ZK                    => r_e_U_ZK, --r_e_U_ZK_ges,
--    i_e_AWU_U_ZK                => r_e_AWU_U_ZK,
--    i_i_d_Soll                  => r_i_d_Soll

--);


end Structure;
