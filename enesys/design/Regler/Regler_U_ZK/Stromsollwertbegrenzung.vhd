----------------------------------------------------------------------------------
-- Company: 
-- Engineer: B. Spichartz
-- 
-- Create Date: 29.03.2022
-- Design Name: 
-- Module Name: Stromsollwertbegrenzung - Structure
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- - Begrenzung von d- und q-Anteil des Stromsollwerts unter mit jeweiligen betragsmaessigen Maximalwerten i_i_d_max und i_i_q_max
-- - Bei Erreichen der jeweiligen Begrenzung wird das jeweilige Flag o_lim_d_flag bzw. o_lim_q_flag auf Eins gesetzt
-- Dependencies: 
-- 
-- Revision:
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

entity Stromsollwertbegrenzung is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_i_d_Soll  : in sfixed(10 downto -13);
    i_i_q_Soll  : in sfixed(10 downto -13);
    i_i_d_max     : in sfixed(10 downto -13); --A und nur positive Werte erlaubt
    i_i_q_max     : in sfixed(10 downto -13); --A und nur positive Werte erlaubt
    o_i_d_Soll_lim      : out sfixed (10 downto -13);
    o_i_q_Soll_lim      : out sfixed (10 downto -13);
    o_lim_d_flag    : out STD_LOGIC;
    o_lim_q_flag    : out STD_LOGIC;
    o_Fertig    : out STD_LOGIC
  );
end Stromsollwertbegrenzung;

architecture Structure of Stromsollwertbegrenzung is

--# COMPONENT #
component Begrenzung_Einachsig is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_x_Soll  : in sfixed(10 downto -13); --Zieleinheit
    i_x_max     : in sfixed(10 downto -13); --Zieleinheit und nur positive Werte erlaubt
    o_x_lim      : out sfixed (10 downto -13);
    o_lim_flag    : out STD_LOGIC;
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

--# SIGNALE #
signal r_i_d_Soll_lim, r_i_q_Soll_lim : sfixed(10 downto -13);
signal r_lim_d_flag, r_lim_q_flag : STD_LOGIC;
signal r_Fertig : STD_LOGIC;

signal r_Fertig_lim_Strom_d : std_logic;
signal r_Fertig_lim_Strom_q : std_logic;

begin

o_i_d_Soll_lim <= r_i_d_Soll_lim;
o_i_q_Soll_lim <= r_i_q_Soll_lim;
o_lim_d_flag <= r_lim_d_flag;
o_lim_q_flag <= r_lim_q_flag;
o_Fertig <= r_Fertig;

--# KOMBINATORIK #

--# PROZESSE #
Begrenzung_i_D : Begrenzung_Einachsig
Port map ( 
    i_Clk => i_Clk,
    i_Reset => i_Reset,
    i_Start => i_Start,
    i_x_Soll => i_i_d_Soll,
    i_x_max => i_i_d_max,
    o_x_lim => r_i_d_Soll_lim,
    o_lim_flag => r_lim_d_flag,
    o_Fertig => r_Fertig_lim_Strom_d
  );
  
Begrenzung_i_Q : Begrenzung_Einachsig
Port map ( 
    i_Clk => i_Clk,
    i_Reset => i_Reset,
    i_Start => i_Start,
    i_x_Soll => i_i_q_Soll,
    i_x_max => i_i_q_max,
    o_x_lim => r_i_q_Soll_lim,
    o_lim_flag => r_lim_q_flag,
    o_Fertig => r_Fertig_lim_Strom_q
  );
  
Fertig_Sammeln_Begr_I_Soll : SR_latch_sum_2
Port map(
    i_clk   => i_Clk,
    i_S1    => r_Fertig_lim_Strom_d,
    i_S2    => r_Fertig_lim_Strom_q,
    o_Q     => r_Fertig
);

end Structure;
