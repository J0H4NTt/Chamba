----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 02.09.2022
-- Design Name: 
-- Module Name: Regler_Strom_Netz_dq_HN - Structural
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


entity Regler_Strom_Netz_dq_NE is
Port(
	i_clk			: in  STD_LOGIC;
	i_clk_Debug		: in  STD_LOGIC;
	i_Reset			: in  STD_LOGIC;
	i_Start			: in  STD_LOGIC;
	
	i_kp : in sfixed ( 4 downto -5);
    i_ki : in sfixed (14 downto 0);
	
	i_I_Soll_d, i_I_Soll_q : in sfixed (10 downto -13); --Netzstrme d,q
	i_I_Netz_d, i_I_Netz_q : in sfixed (10 downto -13); --Netzstrme d,q
	i_U_Netz_d, i_U_Netz_q : in sfixed (10 downto -13); --Netzspannungen d,q
	i_U_ZK : in sfixed (10 downto -13); --ZK-Spannung
	
	o_U_RM_d_soll	: out sfixed (10 downto -13);
	o_U_RM_q_soll	: out sfixed (10 downto -13);
	o_Fertig		: out STD_LOGIC
);
end Regler_Strom_Netz_dq_NE;

architecture Structural of Regler_Strom_Netz_dq_NE is

component addierer_sf_generic is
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
    i_Summand_1     : in  sfixed (in_from1 downto in_downto1);
    i_Summand_2     : in  sfixed (in_from2 downto in_downto2);
    o_Summe         : out sfixed (out_from downto out_downto)
     );
end component;

component multiplizierer_of2_sf_generic is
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
    i_Faktor1		: in  sfixed (in_from1 downto in_downto1);
    i_Faktor2	  	: in  sfixed (in_from2 downto in_downto2);
    o_Produkt       : out sfixed (out_from downto out_downto)
     );
end component;

component multiplizierer_of3_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    in_from3        : integer:=  10;
    in_downto3      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Faktor1		: in  sfixed (in_from1 downto in_downto1);
    i_Faktor2	  	: in  sfixed (in_from2 downto in_downto2);
    i_Faktor3	  	: in  sfixed (in_from3 downto in_downto3);
    o_Produkt       : out sfixed (out_from downto out_downto)
     );
end component;

--component oneORedge is
--Port(
--	i_clk			: in  STD_LOGIC;	-- Clock
--	i_Start			: in  STD_LOGIC;	-- Startsignal
--	i_global_Reset	: in  STD_LOGIC;	-- Reset bei '1'
--	i_edge_Reset	: in  STD_LOGIC;	-- Reset bei Flanke
--	o_DI_Reset		: out STD_LOGIC;	-- Ausgabe oder
--	o_Fertig		: out STD_LOGIC 	-- Fertigsignal
--);
--end component;

component Sample_Hold_one_Comp is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
i_clk   : in std_logic;
i_Trigger : in  STD_LOGIC;
i_signal: in sfixed (signal_from downto signal_downto);
o_signal: out sfixed (signal_from downto signal_downto);
o_Fertig  : out STD_LOGIC
);
end component;

component PI_Regler is
Generic(
	In_from		: integer	:= 10;		-- Range der Regelabweichung
	In_downto	: integer	:= -13;
	Out_from	: integer	:= 10;		-- Range des Ausgangs des PI-Reglers
	Out_downto	: integer	:= -13;
	kP_from		: integer	:= 10;		-- Range des P-Anteils
	kP_downto	: integer	:= -13;
	kI_from		: integer	:= 10;		-- Range des I-Anteils
	kI_downto	: integer	:= -13;
	DI_from		: integer	:= 5;		-- nach Integration mit DI
	DI_downto	: integer	:= -43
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

component AWU is
Generic(
    ks_is_pos   : STD_LOGIC := '0'; -- negative Streckenverstaerkung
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

component Entkopplung_Netz_Strom_in_Umrichter is
Port (
	--inputs Piplining
    i_clk   	: in STD_LOGIC;              -- Clock
    i_Reset		: in STD_LOGIC; 
    i_Start		: in STD_LOGIC;
    --Parameters
	i_L_Netz     : in sfixed (-2 downto -20); --Netzinduktivitaet
	-- inputs signale
	i_omega_Netz : in sfixed ( 9 downto -5 );	--Netzfrequenz (rad/s)
	i_I_Netz_d, i_I_Netz_q : in sfixed (10 downto -13); --Netzstrme d,q
	i_U_Netz_d, i_U_Netz_q : in sfixed (10 downto -13); --Netzspannungen d,q
	-- outputs
	o_u_entk_d	: out sfixed (10 downto -13);
	o_u_entk_q	: out sfixed (10 downto -13);
	o_fertig	: out STD_LOGIC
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

component dq_Limiter is
Generic (
	dq_from		: integer	:=  10;
	dq_downto	: integer	:= -13;
	out_from	: integer 	:= 10;
	out_downto	: integer 	:= -13
);
Port ( 
	i_clk		: in STD_LOGIC;
	i_Reset		: in STD_LOGIC;
	i_Start		: in STD_LOGIC; -- Start-Impuls (!), kein enable (welches dauerhaft high sein msste)
	i_d			: in sfixed (dq_from downto dq_downto);
	i_q			: in sfixed (dq_from downto dq_downto);
	i_limVal	: in sfixed (9 downto 0);
	o_d_lim		: out sfixed (out_from downto out_downto);
	o_q_lim		: out sfixed (out_from downto out_downto);
	o_lim_flag	: out STD_LOGIC;
	o_Fertig	: out STD_LOGIC
);
end component;


component Debug_dq_Stromregelung is
    Port (
        i_clk           : in STD_LOGIC;
        i_kp            : in sfixed (8 downto -1);
        i_ki            : in sfixed (19 downto 5);
        --i_limVal        : in integer range 0 to 1023;	
        i_I_Soll_d      : in sfixed (10 downto -13); --Netzstrme d,q;
        i_I_Soll_q      : in sfixed (10 downto -13); --Netzstrme d,q
        i_I_Netz_d      : in sfixed (10 downto -13); --Netzstrme d,q
        i_I_Netz_q      : in sfixed (10 downto -13); --Netzstrme d,q
        i_U_Netz_d      : in sfixed (10 downto -13); --Netzspannungen d,q
        i_U_Netz_q      : in sfixed (10 downto -13); --Netzspannungen d,q
        i_lim_flag      : in STD_LOGIC;
        i_U_RM_d_soll   : in sfixed (10 downto -13);
        i_U_RM_q_soll   : in sfixed (10 downto -13);
        i_URd_soll_lim  : in sfixed (10 downto -13);
        i_URq_soll_lim  : in sfixed (10 downto -13);
        i_e_d           : in sfixed (11 downto -13);
        i_e_q           : in sfixed (11 downto -13)
    );
end component;

component rate_Limiter_generic is 
generic (
    in_from     : integer:=  10;
    in_downto   : integer:= -13;
    out_from    : integer:=  10;
    out_downto  : integer:= -13;
    i_Normierung: sfixed (10 downto 0)  := to_sfixed(63, 10, 0);
    i_T         : sfixed (0 downto -32) := to_sfixed(0.00079577472, 0, -32); -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling  : sfixed (0 downto -32) := to_sfixed(0.0001, 0, -32)-- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001; 5 us = 0.000005 => 200 kHz
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    o_limited    : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end component;

component Tiefpass_generic is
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
    o_filtered  : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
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


-- # SIGNALE #
-- entity
signal r_U_RM_d_soll, r_U_RM_q_soll : sfixed (10 downto -13)	:= (others => '0');

-- Reglerparameter
--signal r_kp						: sfixed ( 8 downto -1)		:= (others => '0');
--signal r_ki 						: sfixed (19 downto 5)		:= (others => '0');

--Tiefpass Sollwerte
signal r_I_Soll_d_gegl : sfixed (10 downto -13)	:= (others => '0');
signal r_I_Soll_q_gegl : sfixed (10 downto -13)	:= (others => '0');
signal r_I_q_Start     : sfixed (10 downto -13)	:= to_sfixed(-165, 10, -13);
 

-- Reglerabweichungen
signal r_e_id						: sfixed (11 downto -13)	:= (others => '0');
signal r_e_iq						: sfixed (11 downto -13)	:= (others => '0');

--Halbe Spannung
signal r_U_ZK_halb : sfixed(9 downto 0) := (others => '0');

-- AWUs
signal r_e_AWU_id					: sfixed (11 downto -13)	:= (others => '0');
signal r_e_AWU_iq					: sfixed (11 downto -13)	:= (others => '0');

-- PI-Regler
signal r_DI_Reset					: STD_LOGIC					:= '0';
--signal r_kp_ir_n					: sfixed (8 downto -1)		:= i_kp_ir_n;
--signal r_kp_ir_syn					: sfixed (8 downto -1)		:= i_kp_ir_syn;
--signal r_ki_ir_n					: sfixed (19 downto 5)		:= i_ki_ir_n;
--signal r_ki_ir_syn					: sfixed (19 downto 5)		:= i_ki_ir_syn;
signal r_Ud_PI, r_Uq_PI				: sfixed (10 downto -13)	:= (others => '0');

-- RS_comb
-- siehe fertig signale


-- Entkopplung
signal r_u_entk_d, r_u_entk_q		: sfixed (10 downto -13)	:= (others => '0');

-- Produkt um auf Sekundrseite umzurechnen
--signal r_U_RM_d_soll_prim, r_U_RM_q_soll_prim : sfixed (10 downto -13)	:= (others => '0');

-- Limiter
signal r_URd_soll_lim				: sfixed (10 downto -13)	:= (others => '0');
signal r_URq_soll_lim				: sfixed (10 downto -13)	:= (others => '0');
signal r_lim_flag					: std_logic 				:= '0';

--Abtastzeit
signal r_Ts : sfixed (0 downto -23) := to_sfixed(0.000005,0,-23);

signal r_limVal	: sfixed (9 downto 0); 

-- SH fuer Wert Netzspannung
signal r_U_Netz_d_SH, r_U_Netz_q_SH : sfixed(10 downto -13);

-- # fertig SIGNALE #
-- syncronisierungssollwerte berechnen
-- Reglerabweichungen
-- AWU
-- PI-Regler
-- Entkopplung
-- RS-letches
-- Addierer
-- Prdukt (*u)
-- Limiter
signal r_Fertig_TP_Soll_d, r_Fertig_TP_Soll_q, r_fertig_e_d, r_fertig_e_q, r_Fertig_Halb_U_ZK, r_AWU_fertig_d, r_AWU_fertig_q ,r_Fertig_PId,
r_Fertig_PIq, r_Entk_fertig, r_Fertig_letch, r_Fertig_PI,
r_Fertig_add_d, r_Fertig_add_q, r_Fertig_add, r_Fertig_latch,r_Fertig_Latch_Uzk,
r_Fertig_prod_u, r_Fertig_limiter    						: STD_LOGIC := '0';
signal r_Fertig_SH_U_d_Netz, r_Fertig_SH_U_q_Netz : STD_LOGIC := '0';

begin

-- # components instantiation #

Sollwert_d_Tiefpass : Tiefpass_generic
generic map(
    in_from     => 10,
    in_downto   => -13,
    out_from    => 10,
    out_downto  => -13,
    i_T         => to_sfixed(0.0018859, 0, -32), --An Reglereinstellung anpassen! (0.0018859 fuer Netzemualtor)
    i_T_sampling  => to_sfixed (0.000005, 0, -32)
)
Port map( 
    i_clk       => i_Clk,
    i_Start     => i_Start,
    i_Reset     => i_Reset,
    i_sig       => i_I_Soll_d,
    o_filtered  => r_I_Soll_d_gegl,
    o_Fertig    => r_Fertig_TP_Soll_d
);

Sollwert_q_Tiefpass : Tiefpass_generic_Initialisierung_Variabel
generic map(
    in_from     => 10,
    in_downto   => -13,
    out_from    => 10,
    out_downto  => -13,
    i_T         => to_sfixed(0.0018859, 0, -32), --An Reglereinstellung anpassen!
    i_T_sampling  => to_sfixed (0.000005, 0, -32)
)
Port map( 
    i_clk       => i_Clk,
    i_Start     => i_Start,
    i_Reset     => i_Reset,
    i_sig       => i_I_Soll_q,
    i_init_value=> r_I_q_Start,
    o_filtered  => r_I_Soll_q_gegl,
    o_Fertig    => r_Fertig_TP_Soll_q
);

--Rate_Limiter_d_Sollwert : rate_Limiter_generic
--generic map(
--    in_from         => 10,
--    in_downto       => -13,
--    out_from        => 10,
--    out_downto      => -13,
--    i_Normierung    => to_sfixed(1000, 10, 0),-- Normierung des Rate Limiters 
--    i_T             => to_sfixed(0.00111592, 0, -32), --An Reglereinstellung anpassen!
--    i_T_sampling    => to_sfixed (0.000005, 0, -32)
--)
--Port map( 
--    i_clk       => i_Clk,
--    i_Start     => i_Start,
--    i_Reset     => i_Reset,
--    i_sig       => i_I_Soll_d,
--    o_limited  => r_I_Soll_d_gegl,
--    o_Fertig    => r_Fertig_TP_Soll_d
--);

--Rate_Limiter_q_Sollwert : rate_Limiter_generic
--generic map(
--    in_from         => 10,
--    in_downto       => -13,
--    out_from        => 10,
--    out_downto      => -13,
--    i_Normierung    => to_sfixed(1000, 10, 0), --Normierung Rate Limiter auf maximalen Strom 
--    i_T             => to_sfixed(0.00111592, 0, -32), --An Reglereinstellung anpassen!
--    i_T_sampling    => to_sfixed (0.000005, 0, -32)
--)
--Port map( 
--    i_clk       => i_Clk,
--    i_Start     => i_Start,
--    i_Reset     => i_Reset,
--    i_sig       => i_I_Soll_q,
--    o_limited  => r_I_Soll_q_gegl,
--    o_Fertig    => r_Fertig_TP_Soll_q
--);
-- # Reglerabweichungen #
e_d : Subtrahierer_sf_generic
Generic map(
    out_from        => 11,
    out_downto		=> -13
)
Port map(
    i_Clk   		=>	i_Clk,
    i_Reset 		=>	i_Reset,
    i_Start 		=>	r_Fertig_TP_Soll_d,
    o_Fertig		=>	r_fertig_e_d,
    i_Minuend		=>	r_I_Soll_d_gegl,
    i_Subtrahend	=>	i_I_Netz_d,
    o_Differenz		=>	r_e_id
);
e_q : Subtrahierer_sf_generic
Generic map(
    out_from        => 11,
    out_downto		=> -13
)
Port map(
    i_Clk   		=>	i_Clk,
    i_Reset 		=>	i_Reset,
    i_Start 		=>	r_Fertig_TP_Soll_q,
    o_Fertig		=>	r_fertig_e_q,
    i_Minuend		=>	r_I_Soll_q_gegl,
    i_Subtrahend	=>	i_I_Netz_q,	
    o_Differenz		=>	r_e_iq
);

Teile_U_ZK : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> 10,
	in_downto1			=> -13,
	in_from2			=> 0,
	in_downto2			=> -13,
	out_from			=> 9,
	out_downto			=> 0
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> i_Start,
	o_Fertig			=> r_Fertig_Halb_U_ZK,
	i_Faktor1			=> i_U_ZK,
	i_Faktor2			=> to_sfixed(0.56003,0,-13), --Max. Aussteuerung -> Symm. Sinusmod: 2/(sqrt(3)); Wechselsperrzeit: 3us von 1/(2*5kHz) Abtastzeit -> (2/(sqrt(3))*0.97*(U_ZK/2)
	o_Produkt			=> r_U_ZK_halb
);
--r_limVal <= to_integer(resize(r_U_ZK_halb,9,0));
r_limVal <= r_U_ZK_halb;

-- AWUs
AWU_d : AWU
Generic map(
    ks_is_pos   => '0', --Negative Streckenverstaerkung
	e_from		=> 11,
	e_downto	=> -13,
	u_from		=> 10,
	u_downto	=> -13
)
Port map(
	i_clk		=>	i_clk,
	i_Reset		=>	i_Reset,
	i_Start		=>	r_fertig_e_d,
	i_e			=>	r_e_id,
	i_u			=>	r_U_RM_d_soll,
	i_lim_flag	=>	r_lim_flag,
	o_e_AWU		=>	r_e_AWU_id,
	o_Fertig	=>	r_AWU_fertig_d
);

AWU_q : AWU 
Generic map(
    ks_is_pos   => '0', --Negative Streckenverstaerkung
	e_from		=> 11,
	e_downto	=> -13,
	u_from		=> 10,
	u_downto	=> -13
)
Port map(
	i_clk		=>	i_clk,
	i_Reset		=>	i_Reset,
	i_Start		=>	r_fertig_e_q,
	i_e			=>	r_e_iq,
	i_u			=>	r_U_RM_q_soll,
	i_lim_flag	=>	r_lim_flag,
	o_e_AWU		=>	r_e_AWU_iq,
	o_Fertig	=>	r_AWU_fertig_q	-- ein AWU reicht
);

-- PI-Regler
PI_R_d : PI_Regler
Generic map(
	In_from		=> 11,
	Out_from	=> 10,
	kP_from		=> 4,
	kP_downto	=> -5,
	kI_from		=> 14,
	kI_downto	=> 0,
	DI_from		=> 5,
	DI_downto	=> -43
)
Port map(
	i_clk			=> i_clk,
	i_Start			=> r_AWU_fertig_d,
	i_Reset			=> i_Reset,
	i_Ts			=> r_Ts,
	i_kp			=> i_kp,
	i_ki			=> i_ki,
    i_e				=> r_e_id,
	i_e_AWU			=> r_e_AWU_id,
	o_u				=> r_Ud_PI,
	o_Fertig		=> r_Fertig_PId
);

PI_R_q : PI_Regler
Generic map(
	In_from		=> 11,
	Out_from	=> 10,
	kP_from		=> 4,
	kP_downto	=> -5,
	kI_from		=> 14,
	kI_downto	=> 0,
	DI_from		=> 5,
	DI_downto	=> -43
)
Port map(
	i_clk			=> i_clk,
	i_Start			=> r_AWU_fertig_q,
	i_Reset			=> i_Reset,
	i_Ts			=> r_Ts,
	i_kp			=> i_kp,
	i_ki			=> i_ki,
    i_e				=> r_e_iq,
	i_e_AWU			=> r_e_AWU_iq,
	o_u				=> r_Uq_PI,
	o_Fertig		=> r_Fertig_PIq
);

--Halte_u_d_Netz : Sample_Hold_one_Comp
--Generic map (
--	signal_from		=> 10,
--	signal_downto	=> -13
--)
--Port map ( 
--i_clk   => i_clk,
--i_Trigger => i_Reset,
--i_signal => i_U_Netz_d,
--o_signal => r_U_Netz_d_SH,
--o_Fertig  => r_Fertig_SH_U_d_Netz --Nicht verwendet, da nur einmal bei Reset ausgefuehrt
--);

--Halte_u_q_Netz : Sample_Hold_one_Comp
--Generic map (
--	signal_from		=> 10,
--	signal_downto	=> -13
--)
--Port map ( 
--i_clk   => i_clk,
--i_Trigger => i_Reset,
--i_signal => i_U_Netz_q,
--o_signal => r_U_Netz_q_SH,
--o_Fertig  => r_Fertig_SH_U_q_Netz --Nicht verwendet, da nur einmal bei Reset ausgefuehrt
--);

Entk_Netz : Entkopplung_Netz_Strom_in_Umrichter
Port map (
	--inputs Piplining
    i_clk   	=> i_clk,
    i_Reset		=> i_Reset,
    i_Start		=> i_start,
    --Parameters
	i_L_Netz    => to_sfixed(0.000028, -2, -20),
	-- inputs signale
	i_omega_Netz => to_sfixed(314.1592654, 9, -5), --2*pi*50
	i_I_Netz_d => i_I_Netz_d,
	i_I_Netz_q => i_I_Netz_q,
	i_U_Netz_d => i_U_Netz_d,--to_sfixed(0,10,-13),
	i_U_Netz_q => i_U_Netz_q,--to_sfixed(0,10,-13),
	-- outputs
	o_u_entk_d	=> r_u_entk_d,
	o_u_entk_q	=> r_u_entk_q,
	o_fertig	=> r_Entk_fertig
);

-- RS - comb zum Addieren der Spannungen
RS_PI : SR_latch_sum_2
Port map(
    i_clk   => i_clk,
    i_S1    => r_Fertig_PId,
    i_S2    => r_Fertig_PIq,
    o_Q     => r_Fertig_PI
);
RS_entk : SR_latch_sum_2
Port map(
    i_clk   => i_clk,
    i_S1    => r_Fertig_PI,
    i_S2    => r_Entk_fertig,
    o_Q     => r_Fertig_letch
);

--  Addierer von Entkopplung und PI-Ausgang
URd_ADD : Addierer_sf_generic
Generic map(
    in_from1    => 10,
    in_from2    => 10,
    out_from    => 10
    )
Port map(
    i_Clk		=>	i_clk,
    i_Reset		=>	i_Reset,
    i_Start		=>	r_Fertig_letch,
    o_Fertig	=>	r_Fertig_add_d,
    i_Summand_1	=>	r_Ud_PI,
    i_Summand_2	=>	r_u_entk_d,
    o_Summe		=>	r_U_RM_d_soll
);

URq_ADD : Addierer_sf_generic
Generic map(
    in_from1    => 10,
    in_from2    => 10,
    out_from    => 10
    )
Port map(
    i_Clk		=>	i_clk,
    i_Reset		=>	i_Reset,
    i_Start		=>	r_Fertig_letch,
    o_Fertig	=>	r_Fertig_add_q,
    i_Summand_1	=>	r_Uq_PI,
    i_Summand_2	=>	r_u_entk_q,
    o_Summe		=>	r_U_RM_q_soll
);

-- RS - comb der addierten Spannungen
RS_add : SR_latch_sum_2
Port map(
    i_clk   => i_clk,
    i_S1    => r_Fertig_add_d,
    i_S2    => r_Fertig_add_q,
    o_Q     => r_Fertig_latch
);

dq_Lim : dq_Limiter
Generic map(
	dq_from 	=> 10,
	dq_downto	=> -13
)
Port map(
	i_clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> r_Fertig_Latch_Uzk,
	i_d			=> r_U_RM_d_soll,
	i_q			=> r_U_RM_q_soll,
	i_limVal	=> r_limVal,
	o_d_lim		=> r_URd_soll_lim,
	o_q_lim		=> r_URq_soll_lim,
	o_lim_flag	=> r_lim_flag,
	o_Fertig	=> r_Fertig_limiter
);	



Debug_dq_Stromregelung_1 : Debug_dq_Stromregelung
    Port map(
        i_clk           => i_clk_Debug,
        i_kp            => i_kp,
        i_ki            => i_ki,
        --i_limVal        => r_limVal,
        i_I_Soll_d      => r_I_Soll_d_gegl,
        i_I_Soll_q      => r_I_Soll_q_gegl,
        i_I_Netz_d      => i_I_Netz_d,
        i_I_Netz_q      => i_I_Netz_q,
        i_U_Netz_d      => i_U_Netz_d,
        i_U_Netz_q      => i_U_Netz_q,
        i_lim_flag      => r_lim_flag,
        i_U_RM_d_soll   => r_U_RM_d_soll,
        i_U_RM_q_soll   => r_U_RM_q_soll,
        i_URd_soll_lim  => r_URd_soll_lim,
        i_URq_soll_lim  => r_URq_soll_lim,
        i_e_d           =>r_e_id, 
        i_e_q           =>r_e_iq 
    );
    
    
r_Fertig_Latch_Uzk <= r_Fertig_Latch;-- and r_Fertig_Halb_U_ZK; 
o_Fertig <= r_Fertig_limiter;
o_U_RM_d_soll <= r_URd_soll_lim;
o_U_RM_q_soll <= r_URq_soll_lim;



end Structural;