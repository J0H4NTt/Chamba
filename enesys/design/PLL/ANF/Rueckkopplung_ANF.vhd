----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 16:01:19
-- Design Name: 
-- Module Name: Rueckkopplung_ANF - Behavioral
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

entity Rueckkopplung_ANF is
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Speichern : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_U         : in  sfixed (10 downto -7); 
    o_U_d       : out sfixed (10 downto -7)
  );
end Rueckkopplung_ANF;

architecture Behavioral of Rueckkopplung_ANF is

--# COMPONENT #

--# SIGNALE #

signal r_Eingang_Start : STD_LOGIC := '0';
signal r_Zwischenspeicher : sfixed (10 downto -7) := (others=>'0');

type state_type is ( S_WARTE_START,
                     S_EINGANG_LESEN,
                     S_FERTIG,
                     S_RESET
                    );
signal state      : state_type := S_WARTE_START;
signal next_state : state_type := S_WARTE_START;


begin --# BEGIN #

--# INSTANZEN #


--# KOMBINATORIK #

o_U_d <= r_Zwischenspeicher;

--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if (i_Reset = '1') then
      state <= S_RESET;
      r_Eingang_Start <= '0';
    else
      state <= next_state;
      r_Eingang_Start <= i_Speichern;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingang_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Eingang_Start = '1' then
        next_state <= S_EINGANG_LESEN;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_EINGANG_LESEN =>
      next_state <= S_FERTIG;
      
    when S_FERTIG =>
      if r_Eingang_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
    
    when S_RESET =>
      next_state <= S_WARTE_START;
      
  end case;
end process;

AUSGANG_SETZEN : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_EINGANG_LESEN =>
        r_Zwischenspeicher <= i_U;
      
      when S_RESET =>
        r_Zwischenspeicher <= to_sfixed(0,r_Zwischenspeicher);
      
      when others =>
        -- tue nichts
    end case;
  end if;
end process;


end Behavioral;
