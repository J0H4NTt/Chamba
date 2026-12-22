----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 21:28:28
-- Design Name: 
-- Module Name: Rueckkopplung_cos_sin - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- Verzoegert den Eingang (cos_phi und sin_phi) fuer den naechsten Zyklus
    -- Es handelt sich hierbei um eine Rueckfuehrung (Feedback), sodass hiermit eine
    -- algebraische Schleife vermieden wird.
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
    -- Bug report #1:
    -- Eingang wird auf Ausgang nicht gesetzt!
-- Revision 1.00 - Update 04.03.2022
-- Additional Comments:
    -- man koennte noch die Anfangswerte fuer den Cosinus zu 1 setzen!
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

entity Rueckkopplung_cos_sin is
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Speichern : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_cos       : in  sfixed (2 downto -21);
    i_sin       : in  sfixed (2 downto -21);
    o_cos_d     : out sfixed (2 downto -21);
    o_sin_d     : out sfixed (2 downto -21)
  );
end Rueckkopplung_cos_sin;

architecture Behavioral of Rueckkopplung_cos_sin is

signal Eingang_Start : STD_LOGIC := '0';
signal Zwischenspeicher_cos : sfixed (2 downto -21) := to_sfixed(0,2,-21);
signal Zwischenspeicher_sin : sfixed (2 downto -21) := to_sfixed(0,2,-21);

type state_type is ( S_WARTE_START,
                     S_EINGANG_LESEN,
                     S_FERTIG,
                     S_RESET
                    );
signal state      : state_type := S_WARTE_START;
signal next_state : state_type := S_WARTE_START;

begin

--# Kombinatorik #
o_cos_d <= Zwischenspeicher_cos;
o_sin_d <= Zwischenspeicher_sin;

--# Prozesse #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if (i_Reset = '1') then
      state <= S_RESET;
      Eingang_Start <= '0';
    else
      state <= next_state;
      Eingang_Start <= i_Speichern;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, Eingang_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if Eingang_Start = '1' then
        next_state <= S_EINGANG_LESEN;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_EINGANG_LESEN =>
      next_state <= S_FERTIG;
      
    when S_FERTIG =>
      if Eingang_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when S_RESET =>
      next_state <= S_WARTE_START;
      
  end case;
end process;

EINGANG_LESEN : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_EINGANG_LESEN =>
        Zwischenspeicher_cos <= i_cos;
        Zwischenspeicher_sin <= i_sin;
        
      when S_RESET =>
        Zwischenspeicher_cos <= to_sfixed(0,Zwischenspeicher_cos);
        Zwischenspeicher_sin <= to_sfixed(0,Zwischenspeicher_sin);
        
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;


end Behavioral;
