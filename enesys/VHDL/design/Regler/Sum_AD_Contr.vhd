----------------------------------------------------------------------------------
-- Company: 
-- Engineer: sync_PWM_ADC_Control
-- 
-- Create Date: 2022
-- Design Name: 
-- Module Name: Sum_AD_Contr - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Performs the active damping: u = u_des_controller - iC*kd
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

--library ieee_proposed;
--use ieee_proposed.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Sum_AD_Contr is
Port ( 
    i_clk                           : in std_logic;
    i_Reset                         : in  STD_LOGIC;
    i_Start_AD                      : in  STD_LOGIC;
    i_Start_Control                      : in  STD_LOGIC;
    i_u_a_des_Controller,
    i_u_b_des_Controller,
    i_u_c_des_Controller            : in sfixed (10 downto -13);
    i_u_a_des_AD,
    i_u_b_des_AD,
    i_u_c_des_AD                    : in sfixed (10 downto -13);
    o_u_a_ges,
    o_u_b_ges,
    o_u_c_ges                    : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
);
end Sum_AD_Contr;

architecture Behavioral of Sum_AD_Contr is

-- Zustandsautomat
type state_type is ( S_WARTE_START_AD,
                     S_WARTE_START_Control,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START_AD;

-- Entity Signale
signal r_Start_AD, r_Start_Control  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal r_kAD : sfixed (10 downto -13):= (others=>'0');
signal r_u_a_des_Controller, r_u_b_des_Controller, r_u_c_des_Controller : sfixed (10 downto -13):= (others=>'0');
signal r_u_a_des_AD, r_u_b_des_AD, r_u_c_des_AD : sfixed (10 downto -13):= (others=>'0');
signal r_u_a_ges, r_u_b_ges, r_u_c_ges : sfixed (10 downto -13):= (others=>'0');

begin

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_u_a_ges <= r_u_a_ges;
o_u_b_ges <= r_u_b_ges;
o_u_c_ges <= r_u_c_ges;


-- ################################################################################################
-- process

--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START_AD;
      r_Start_AD <= '0';
      r_Start_Control <= '0';
    else
      state <= next_state;
      r_Start_AD <= i_Start_AD;
      r_Start_Control <= i_Start_Control;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start_AD, r_Start_Control)
begin
  case (state) is
    when S_WARTE_START_AD =>
      if r_Start_AD = '1' then
        next_state <= S_WARTE_START_Control;
      else
        next_state <= S_WARTE_START_AD;
      end if;
      
    when S_WARTE_START_Control =>
      if r_Start_Control = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START_Control;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_BERECHNUNGEN;
      
    when S_STARTE_BERECHNUNGEN =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start_AD = '0' and r_Start_Control = '0' then
        next_state <= S_WARTE_START_AD; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_u_a_des_Controller <= i_u_a_des_Controller;
        r_u_b_des_Controller  <= i_u_b_des_Controller;
        r_u_c_des_Controller  <= i_u_c_des_Controller;
        r_u_a_des_AD <= i_u_a_des_AD;
        r_u_b_des_AD <= i_u_b_des_AD;
        r_u_c_des_AD <= i_u_c_des_AD;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_BERECHNUNGEN =>
        r_u_a_ges <= resize( r_u_a_des_Controller - r_u_a_des_AD, 10, -13);
        r_u_b_ges <= resize( r_u_b_des_Controller - r_u_b_des_AD, 10, -13);
        r_u_c_ges <= resize( r_u_c_des_Controller - r_u_c_des_AD, 10, -13);
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;


ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
