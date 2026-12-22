----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 18:54:03
-- Design Name: 
-- Module Name: CO - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- 
    -- Gesteuerter Oszillator (CO, controlled oscillator)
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

entity CO is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Ts            : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_u_LF          : in  sfixed (20 downto -27);
    --i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_theta         : out sfixed (2 downto -21);
    o_cos           : out sfixed (2 downto -21); -- ohne _d !!
    o_sin           : out sfixed (2 downto -21);
    o_Fertig        : out STD_LOGIC
  );
end CO;

architecture Structural of CO is

--# COMPONENT #

COMPONENT Frequenzabweichung is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_u_LF    : in  sfixed (20 downto -27);
    i_omega_0 : in  sfixed (10 downto -7);
    --i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_Delta_w : out sfixed (16 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

COMPONENT Phasenintegrator_CO is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_Ts      : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_Delta_w : in  sfixed (16 downto -7);
    o_theta   : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

COMPONENT cos_sin_CO is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_theta   : in  sfixed (2 downto -21);
    o_cos_phi : out sfixed (2 downto -21);
    o_sin_phi : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

--# SIGNALE #

-- Frequenzabweichung
signal r_Fertig_DIFF : STD_LOGIC := '0';
signal r_Delta_w : sfixed (16 downto -7) := (others => '0');
constant c_omega_0 : sfixed (10 downto -7) := to_sfixed(314.1593,10,-7);

-- Phasenintegrator
signal r_Fertig_DI : STD_LOGIC := '0';
signal r_theta : sfixed (2 downto -21) := (others => '0');

-- Entity CO Ausgänge und Signale
signal r_Fertig : STD_LOGIC := '0';
signal r_cos, r_sin : sfixed (2 downto -21) := (others => '0');

begin

--# INSTANZEN #

DIFF : Frequenzabweichung
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_u_LF    => i_u_LF,
    i_omega_0 => c_omega_0,
    --i_Wahl_Spannung => i_Wahl_Spannung,
    o_Delta_w => r_Delta_w,
    o_Fertig  => r_Fertig_DIFF
  );

DI : Phasenintegrator_CO 
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_DIFF,
    i_Ts      => i_Ts,
    i_Delta_w => r_Delta_w,
    o_theta   => r_theta,
    o_Fertig  => r_Fertig_DI
  );

Ausgangsstufe_CO : cos_sin_CO
  Port map( 
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => r_Fertig_DI,
    i_theta   => r_theta,
    o_cos_phi => r_cos,
    o_sin_phi => r_sin,
    o_Fertig  => r_Fertig
  );
  
  
--# KOMBINATORIK #

o_theta  <= r_theta;
o_cos    <= r_cos;
o_sin    <= r_sin;
o_Fertig <= r_Fertig;


--# PROZESSE #

-- keine, da Strukturentitaet !!


end Structural;
