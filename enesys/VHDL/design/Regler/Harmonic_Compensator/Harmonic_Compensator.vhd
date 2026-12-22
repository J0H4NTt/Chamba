----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Jan Goericke
-- 
-- Create Date: 03.05.2024 09:05:04
-- Design Name: 
-- Module Name: Harmonic_Compensator - Behavioral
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

entity Harmonic_Compensator is
Port ( 
    i_clk			: in STD_LOGIC;								-- Clock
	i_Start			: in STD_LOGIC;								-- Start
	i_Reset			: in STD_LOGIC;								-- Reset des PI-Reglers -- zurücksetzen des Integratorzustands
    i_Ts			: in  sfixed (0 downto -23); 				-- 24 bit Breit, 119 ns Aufloesung
	i_ki_res		: in  sfixed (19 downto 5);	-- I-Anteil
    i_e				: in  sfixed (11 downto -13);	-- Regelabweichung
    i_lim_flag      : in STD_LOGIC;
    i_enable        : in std_logic;
	o_u_res			: out sfixed (10 downto -13);	-- Sollwert nach PI-Regler
	o_Fertig		: out STD_LOGIC								-- Fertig Signal 
);
end Harmonic_Compensator;

architecture Behavioral of Harmonic_Compensator is

component OR_gate is
  Port ( 
         A_inv : in std_logic;      -- OR gate input
         B : in std_logic;      -- OR gate input
         Y : out std_logic);    -- OR gate output;
end component;

component DI_Trapez_24_24_48 is
  Generic(
    L_I, R_I, L_O, R_O : integer
  );
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_Ts        : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_Argument  : in  sfixed (L_I downto R_I);
    o_Integral  : out sfixed (L_O downto R_O);
    o_Fertig    : out STD_LOGIC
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

component AWU_MAJG is
Port ( 
 i_clk : in STD_LOGIC;
 i_awu : in sfixed (23 downto -13);
 i_lim_flag : in std_logic;
 o_awu : out sfixed (23 downto -13)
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

component enable_output_HC is
 Port ( 
 i_clk : in std_logic;
 i_enable_hc : in std_logic;
 i_integral : in sfixed (10 downto -13);
 o_integral : out sfixed (10 downto -13)
 );
end component;

component SH_HC_enable
Port ( 
i_clk   : in std_logic;
i_Trigger : in  STD_LOGIC;
i_signal: in STD_LOGIC;
o_signal: out STD_LOGIC;
o_Fertig  : out STD_LOGIC
);
end component;


signal r_e : sfixed (11 downto -13)				:= (others => '0');				-- Eingang Regelabweichung
signal fertig_multi1 : std_logic := '0';
signal fertig_multi2 : std_logic := '0';
signal r_produkt_multi1 : sfixed (23 downto -13) := (others => '0');	
signal r_produkt_multi2 : sfixed (23 downto -13) := (others => '0');
signal fertig_latch1 : std_logic := '0';
signal fertig_sub1 : std_logic := '0';
signal r_DI2 : sfixed (23 downto -13) := (others => '0');
signal r_sub1 : sfixed (23 downto -13) := (others => '0'); 
signal r_lim_flag : std_logic := '0';
signal r_o_awu : sfixed (23 downto -13) := (others => '0');
signal r_DI1_ergebnis : sfixed (10 downto -13) := (others => '0');
signal r_DI2_ergebnis : sfixed (23 downto -13) := (others => '0');
signal fertig_DI1 : std_logic := '0';
signal fertig_DI2 : std_logic := '0';
signal wn_squared : sfixed (23 downto -13) := to_sfixed(3553057.58439,23,-13); -- 2*pi*300Hz fuer Komp. 5. und 7. Harmonische
signal fertig_2 : std_logic := '0';
signal r_enable : std_logic := '0';
signal r_start_enabled : std_logic := '0'; 
signal fertig_final : std_logic := '0';
signal r_fertig_halteglied : std_logic := '0';

begin

Multi1 : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> 11,
	in_downto1			=> -13,
	in_from2			=> 19,
	in_downto2			=> 5,
	out_from			=> 23,
	out_downto			=> -13
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> i_start,
	o_Fertig			=> fertig_multi1,
	i_Faktor1			=> r_e,
	i_Faktor2			=> i_ki_res,
	o_Produkt			=> r_produkt_multi1
);

sub1:  subtrahierer_sf_generic
Generic map(
    in_from1        =>23,
    in_downto1      =>-13,
    in_from2        =>23,
    in_downto2      =>-13,
    out_from        =>23,
    out_downto      =>-13
)
    Port map(
    i_Clk          =>i_clk,
    i_Reset        =>i_Reset,
    i_Start        =>fertig_latch1,
    o_Fertig       =>fertig_sub1,
    i_Minuend      =>r_produkt_multi1,
    i_Subtrahend   =>r_DI2,
    o_Differenz    =>r_sub1
);

AWU : AWU_MAJG
Port map( 
 i_clk => i_clk,
 i_awu =>r_sub1,
 i_lim_flag => r_lim_flag,
 o_awu => r_o_awu
);

DI1: DI_Trapez_24_24_48
  Generic map(
    L_I => 23,
    R_I => -13,
    L_O => 10,
    R_O => -13
  )
  Port map( 
    i_Clk       => i_clk,
    i_Reset     => i_Reset,
    i_Start     =>fertig_sub1,
    i_Ts        => i_Ts,
    i_Argument  =>r_o_awu,
    o_Integral  => r_DI1_ergebnis,
    o_Fertig    => fertig_DI1
  );
  
  Multi2 : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> 10,
	in_downto1			=> -13,
	in_from2			=> 23,
	in_downto2			=> -13,
	out_from			=> 23,
	out_downto			=> -13
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> i_start,
	o_Fertig			=> fertig_multi2,
	i_Faktor1			=> r_DI1_ergebnis,
	i_Faktor2			=> wn_squared,
	o_Produkt			=> r_produkt_multi2
);

DI2: DI_Trapez_24_24_48
  Generic map(
    L_I => 23,
    R_I => -13,
    L_O => 23,
    R_O => -13
  )
  Port map( 
    i_Clk       => i_clk,
    i_Reset     => i_Reset,
    i_Start     =>fertig_multi2,
    i_Ts        => i_Ts,
    i_Argument  =>r_produkt_multi2,
    o_Integral  => r_DI2,
    o_Fertig    => fertig_DI2
  );
  
  latch1: SR_latch_sum_2 
  Port map( 
  i_clk => i_clk,
  i_S1  => fertig_DI2,
  i_S2  => fertig_multi1,
  o_Q  => fertig_latch1
  );
  
--  latch2: SR_latch_sum_2 
--  Port map( 
--  i_clk => i_clk,
--  i_S1  => i_start,
--  i_S2  => r_enable,
--  o_Q  => r_start_enabled
--  );
  
--OR1 : OR_gate
--  Port map( 
--         A_inv => r_enable,
--         B => fertig_DI1,     -- OR gate input
--         Y => fertig_final -- OR gate output;
--);    

enable_output :  enable_output_HC
 Port map( 
 i_clk => i_clk,
 i_enable_hc =>r_enable,
 i_integral => r_DI1_ergebnis,
 o_integral => o_u_res
 );
 
halteglied :  SH_HC_enable
Port map( 
i_clk   => i_clk,
i_Trigger => i_Reset,
i_signal => i_enable,
o_signal=>r_enable,
o_Fertig  =>r_fertig_halteglied
);




r_lim_flag <= i_lim_flag;
--r_enable <=i_enable;
o_Fertig <= fertig_DI1;
--o_u_res <= r_DI1_ergebnis;
r_e <= i_e;

end Behavioral;
