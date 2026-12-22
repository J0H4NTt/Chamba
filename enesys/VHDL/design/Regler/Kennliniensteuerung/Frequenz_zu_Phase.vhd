----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 28.08.2026 15:32:23
-- Design Name: 
-- Module Name: Frequenz_zu_Phase - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: -- Erzeugung einer variablen Ausgangsphasenlage, zur Berechnung eines Sollspannung Sinussignales 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
-- Module Name: Frequenz_zu_Phase - Behavioral
-- Description: Nimmt eine Frequenz (0-100 Hz) entgegen und erzeugt daraus 
--              per Phasenintegrator_CO eine auf ±pi begrenzte Phasenrampe.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

entity Frequenz_zu_Phase is
  Port ( 
    i_Clk    : in  STD_LOGIC;
    i_Reset  : in  STD_LOGIC;
    i_Start  : in  STD_LOGIC;
    i_Ts     : in  sfixed (0 downto -23);  -- Abtastzeit, wie gehabt
    i_Freq   : in  sfixed (7 downto -7);   -- Frequenz in Hz, 0 .. 100 Hz
                                             -- Aufloesung ca. 0.0078 Hz
    o_theta  : out sfixed (2 downto -21);  -- Phase, -pi .. +pi
    o_Fertig : out STD_LOGIC
  );
end Frequenz_zu_Phase;

architecture Behavioral of Frequenz_zu_Phase is

--# COMPONENT #

COMPONENT Phasenintegrator_CO is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_Ts      : in  sfixed (0 downto -23);
    i_Delta_w : in  sfixed (16 downto -7);
    o_theta   : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

--# KONSTANTEN #

constant c_2pi : sfixed (3 downto -20) := to_sfixed(6.283185307179586, 3, -20);

--# SIGNALE #

-- volle Praezision nach der Multiplikation (unresized)
signal w_Delta_w_voll : sfixed (i_Freq'LEFT + c_2pi'LEFT + 1 downto i_Freq'RIGHT + c_2pi'RIGHT);

-- auf das von Phasenintegrator_CO erwartete Format reduziert
signal w_Delta_w : sfixed (16 downto -7);

begin

--# KOMBINATORIK #

-- Umrechnung Frequenz [Hz] -> Kreisfrequenz Delta_w [rad/s]
w_Delta_w_voll <= i_Freq * c_2pi;
w_Delta_w      <= resize(w_Delta_w_voll, w_Delta_w'LEFT, w_Delta_w'RIGHT);

--# INSTANZEN #

Integrator : Phasenintegrator_CO
  Port map(
    i_Clk     => i_Clk,
    i_Reset   => i_Reset,
    i_Start   => i_Start,
    i_Ts      => i_Ts,
    i_Delta_w => w_Delta_w,
    o_theta   => o_theta,
    o_Fertig  => o_Fertig
  );

end Behavioral;