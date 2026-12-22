----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 18:21:37
-- Design Name: 
-- Module Name: LF - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- Schleifenfilter der EPLL
    -- Erhaelt den Ausgang des Phasendetektors (PD)
    -- Structural so aufgebaut, dass
        -- 1. der DI ausgefuehrt wird
        -- 2. die Produkte (zwei parallel) und die abschließende Addition ausgefuehrt wird
        --    (als Ausgangsstufe des LF bezeichnet)
            -- a) Ausgang des Integrators mit k_LF / T_LF multipliziert
            --    siehe die Konstanten unten
            -- b) e_PD wird mit k_LF multipliziert
            -- c) Produkte werden miteinander addiert und als u_LF ausgegeben
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 1.00 - Auslagerung der Operationen in synchronisierte Prozesse!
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

entity LF is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- z.B. 10 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- z.B. 20us = 50kHz
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Ts            : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_e_PD          : in  sfixed (11 downto -7);
    o_u_LF          : out sfixed (20 downto -27);
    o_Fertig        : out STD_LOGIC
  );
end LF;

architecture Structural of LF is

--# COMPONENT #

COMPONENT DI_Trapez_24_24_48 is
  Generic(
    L_I : integer; -- max. 24 Vorkommastellen 
    R_I : integer;
    L_O : integer; -- max. L_O bis R_O 48-bit Wort
    R_O : integer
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
end COMPONENT;

COMPONENT LF_Produkte is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_DI_out    : in  sfixed (2 downto -21);
    i_e_PD      : in  sfixed (11 downto -7);
    i_k_over_T  : in  sfixed (16 downto -7);
    i_k_LF      : in  sfixed (8 downto -15);
    o_u_LF      : out sfixed (20 downto -27);
    o_Fertig    : out STD_LOGIC
  );
end COMPONENT;

--# SIGNALE #

-- DI
signal r_Fertig_DI : STD_LOGIC := '0';
signal r_DI_Ausgang : sfixed (2 downto -21) := ( others => '0' );

-- Ausgangsstufe
signal r_u_LF_hres : sfixed (20 downto -27) := ( others => '0' );
signal r_Fertig : STD_LOGIC := '0';

-- Konstanten sind 24 bit breit
-- In den Kommentaren sind die Parameter des LF angegeben
-- OMEGA = 75 fest gewählt
constant c_k_LF        : sfixed (8 downto -15) := to_sfixed(  106.0660172  ,7,-16); -- 2 / sqrt(2) * omega, mit omega = 75
constant c_T_LF        : sfixed (1 downto -22) := to_sfixed(    0.009428090,1,-22); -- k_LF / omega^2
constant c_k_over_T_LF : sfixed (16 downto -7) := to_sfixed(11250          ,16,-7); -- k/T entspricht 2 * omega^2


begin

--# INSTANZEN #

DI_LF : DI_Trapez_24_24_48 -- DI_Trapez 
  Generic map(
    L_I =>       i_e_PD'LEFT, R_I =>       i_e_PD'RIGHT, 
    L_O => r_DI_Ausgang'LEFT, R_O => r_DI_Ausgang'RIGHT
  )
  Port map( 
    i_Clk       => i_Clk,
    i_Reset     => i_Reset,
    i_Start     => i_Start,
    i_Ts        => i_Ts,--to_sfixed(0.00001,0,-23),
    i_Argument  => i_e_PD,
    o_Integral  => r_DI_Ausgang,
    o_Fertig    => r_Fertig_DI
  );

Ausgangsstufe_LF : LF_Produkte
  Port map( 
    i_Clk       => i_Clk,
    i_Reset     => i_Reset,
    i_Start     => r_Fertig_DI,
    i_DI_out    => r_DI_Ausgang,
    i_e_PD      => i_e_PD,
    i_k_over_T  => c_k_over_T_LF,
    i_k_LF      => c_k_LF,
    o_u_LF      => r_u_LF_hres,
    o_Fertig    => r_Fertig
  );

--# KOMBINATORIK #

o_Fertig <= r_Fertig;
o_u_LF   <= r_u_LF_hres;

--# PROZESSE #

-- keine, da Structural

end Structural;
