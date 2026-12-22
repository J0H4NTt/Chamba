----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor, Benedikt Spichartz
-- 
-- Create Date: 04.02.2022 18:45:31
-- Design Name: 
-- Module Name: DQ_Transformationen - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
    -- benoetigt den Phasenwinkel aus der PLL, d.h. DQ-Transformationen erfolgen getrennt von den Signaltransformationen
    -- d.h. Trennung zwischen linearen skalaren Transformationen und Rotationstransformationen.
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

entity DQ_Transformationen is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    -- Input sf
    i_theta      : in  sfixed ( 2 downto -21); -- Phasenwinkel für Transformation z.B. aus PLL
    i_I_WR_alpha : in  sfixed (10 downto -13); -- stationäre alpha-beta Koordinatensystem
    i_I_WR_beta  : in  sfixed (10 downto -13);
--    i_I_C_alpha  : in  sfixed (10 downto -13);
--    i_I_C_beta   : in  sfixed (10 downto -13);
    i_I_Netz_alpha : in  sfixed (10 downto -13); -- ggf. selbststaendig umbenennen << gemeint ist der LCL Ausgangsstrom
    i_I_Netz_beta  : in  sfixed (10 downto -13); -- "
    i_U_Netz_alpha : in  sfixed (10 downto -13); 
    i_U_Netz_beta  : in  sfixed (10 downto -13);
    -- Output sf
    o_I_WR_d     : out sfixed (10 downto -13); -- synchrones dq Koordinatensystem (virtueller Netzfluss)
    o_I_WR_q     : out sfixed (10 downto -13);
--    o_I_C_d      : out sfixed (10 downto -13);
--    o_I_C_q      : out sfixed (10 downto -13);
    o_I_Netz_d     : out sfixed (10 downto -13);
    o_I_Netz_q     : out sfixed (10 downto -13);
    o_U_Netz_d     : out sfixed (10 downto -13);
    o_U_Netz_q     : out sfixed (10 downto -13);
    --
    o_Fertig  : out STD_LOGIC
  );
end DQ_Transformationen;

architecture Structural of DQ_Transformationen is

--# COMPONENT #
COMPONENT KS_Rotation is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X       : in  sfixed (10 downto -13);
    i_Y       : in  sfixed (10 downto -13);
    i_theta   : in  sfixed ( 2 downto -21); -- in [-pi,pi], Ableitung entscheidet über Rotationsrichtung?? << pruefen!
    o_A       : out sfixed (10 downto -13);
    o_B       : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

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

--# SIGNALE #

-- Entity Signale
--signal r_Start  : STD_LOGIC := '0'; -- wird hier streng genommen nicht benoetigt
signal r_Fertig_neg_Phase : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

-- KS_Rotation Signale
-- d-q
signal r_I_WR_d     : sfixed (10 downto -13) := (others=>'0');
signal r_I_WR_q     : sfixed (10 downto -13) := (others=>'0');
--signal r_I_C_d      : sfixed (10 downto -13) := (others=>'0');
--signal r_I_C_q      : sfixed (10 downto -13) := (others=>'0');
signal r_I_Netz_d     : sfixed (10 downto -13) := (others=>'0');
signal r_I_Netz_q     : sfixed (10 downto -13) := (others=>'0');
signal r_U_Netz_d     : sfixed (10 downto -13) := (others=>'0');
signal r_U_Netz_q     : sfixed (10 downto -13) := (others=>'0');

signal r_theta_neg : sfixed ( 2 downto -21);


begin --# BEGIN #

--Negative Phase bilden
Bilde_neg_Phase : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> 2,
	in_downto1			=> -21,
	in_from2			=> 1,
	in_downto2			=> 0,
	out_from			=> 2,
	out_downto			=> -21
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> i_Start,
	o_Fertig			=> r_Fertig_neg_Phase,
	i_Faktor1			=> i_theta,
	i_Faktor2			=> to_sfixed(-1,1,0),
	o_Produkt			=> r_theta_neg
);

--# INSTANZEN #
Rotation_1 : KS_Rotation
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => r_Fertig_neg_Phase,
    i_X      => i_I_WR_alpha,
    i_Y      => i_I_WR_beta,
    i_theta  => r_theta_neg,
    o_A      => r_I_WR_d,
    o_B      => r_I_WR_q,
    o_Fertig => open
  );
  
--Rotation_2 : KS_Rotation
--  Port map( 
--    i_Clk    => i_Clk,
--    i_Reset  => i_Reset,
--    i_Start  => i_Start,
--    i_X      => i_I_C_alpha,
--    i_Y      => i_I_C_beta,
--    i_theta  => i_theta,
--    o_A      => r_I_C_d,
--    o_B      => r_I_C_q,
--    o_Fertig => open
--  );

Rotation_3 : KS_Rotation
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => r_Fertig_neg_Phase,
    i_X      => i_I_Netz_alpha,
    i_Y      => i_I_Netz_beta,
    i_theta  => r_theta_neg,
    o_A      => r_I_Netz_d,
    o_B      => r_I_Netz_q,
    o_Fertig => open
  );
  
Rotation_4 : KS_Rotation
  Port map( 
    i_Clk    => i_Clk,
    i_Reset  => i_Reset,
    i_Start  => r_Fertig_neg_Phase,
    i_X      => i_U_Netz_alpha,
    i_Y      => i_U_Netz_beta,
    i_theta  => r_theta_neg,
    o_A      => r_U_Netz_d,
    o_B      => r_U_Netz_q,
    o_Fertig => r_Fertig -- beliebige andere Instanz moeglich, da zeitgleich fertig!
  );

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_I_WR_d <= r_I_WR_d;
o_I_WR_q <= r_I_WR_q;
--o_I_C_d  <= r_I_C_d ;
--o_I_C_q  <= r_I_C_q ;
o_I_Netz_d <= r_I_Netz_d;
o_I_Netz_q <= r_I_Netz_q;
o_U_Netz_d <= r_U_Netz_d;
o_U_Netz_q <= r_U_Netz_q;

--# PROZESSE #

end Structural;
