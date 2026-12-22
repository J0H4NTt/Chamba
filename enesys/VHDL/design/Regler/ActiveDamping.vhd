----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 02.07.2017 18:43:24
-- Design Name: 
-- Module Name: ActiveDamping - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Performs the active damping: u = u_des_controller - iC*kd
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: --> Pipelining changed 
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

entity ActiveDamping is
Port ( 
    i_clk                           : in std_logic;
    i_Reset                         : in  STD_LOGIC;
    i_Start                         : in  STD_LOGIC;
    i_kAD                           : in sfixed (10 downto -13);
--    i_u_a_des_Controller,
--    i_u_b_des_Controller,
--    i_u_c_des_Controller            : in sfixed (10 downto -13);
    i_iC_1, i_iC_2, i_iC_3          : in sfixed (10 downto -13);
    o_u_a_des_AD,
    o_u_b_des_AD,
    o_u_c_des_AD                    : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
);
end ActiveDamping;

architecture Behavioral of ActiveDamping is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
                     S_Resizing,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal r_kAD : sfixed (10 downto -13):= (others=>'0');
--signal r_u_a_des_Controller, r_u_b_des_Controller, r_u_c_des_Controller : sfixed (10 downto -13):= (others=>'0');
signal r_iC_1, r_iC_2, r_iC_3          : sfixed (10 downto -13):= (others=>'0');
signal r_Multi_Raw1,r_Multi_Raw2,r_Multi_Raw3 : sfixed (21 downto -26) := (others => '0'); 
signal r_u_a_des_AD, r_u_b_des_AD, r_u_c_des_AD : sfixed (10 downto -13):= (others=>'0');

begin

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_u_a_des_AD <= r_u_a_des_AD;
o_u_b_des_AD <= r_u_b_des_AD;
o_u_c_des_AD <= r_u_c_des_AD;


-- ################################################################################################
-- process

--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Start <= '0';
    else
      state <= next_state;
      r_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_BERECHNUNGEN;
      
    when S_STARTE_BERECHNUNGEN =>
      next_state <= S_RESIZING;--S_WARTE;
      
    when S_RESIZING =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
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
--        r_u_a_des_Controller <= i_u_a_des_Controller;
--        r_u_b_des_Controller  <= i_u_b_des_Controller;
--        r_u_c_des_Controller  <= i_u_c_des_Controller;
        r_iC_1 <= i_iC_1;
        r_iC_2 <= i_iC_2;
        r_iC_3 <= i_iC_3;
        r_kAD <= i_kAD;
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
            r_Multi_Raw1 <= r_kAD * r_iC_1;
            r_Multi_Raw2 <= r_kAD * r_iC_2;
            r_Multi_Raw3 <= r_kAD * r_iC_3; 
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

RESIZING : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_RESIZING =>
--        r_u_a_des_AD <= resize( r_u_a_des_Controller - (i_kAD * i_iC_a), 10, -13);
--        r_u_b_des_AD <= resize( r_u_b_des_Controller - (i_kAD * i_iC_b), 10, -13);
--        r_u_c_des_AD <= resize( r_u_c_des_Controller - (i_kAD * i_iC_c), 10, -13);
        r_u_a_des_AD <= resize( r_Multi_Raw1, 10, -13);
        r_u_b_des_AD <= resize( r_Multi_Raw2, 10, -13);
        r_u_c_des_AD <= resize( r_Multi_Raw3, 10, -13);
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
