----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 12.04.2022 17:31:03
-- Design Name: 
-- Module Name: Sample_Hold_one_Comp - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Sample_Hold_one_Comp is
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
end Sample_Hold_one_Comp;

architecture Behavioral of Sample_Hold_one_Comp is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LESE_WERTE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;


signal r_Trigger  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
--signal quit  : std_logic;

signal r_signal : sfixed (signal_from downto signal_downto);


begin

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
      state <= next_state;
      r_Trigger <= i_Trigger;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Trigger)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Trigger = '1' then
        next_state <= S_LESE_WERTE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LESE_WERTE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Trigger = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LESE_WERTE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LESE_WERTE =>
        r_signal <= i_signal;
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

o_signal <= r_signal;
o_Fertig <= r_Fertig;

end Behavioral;
