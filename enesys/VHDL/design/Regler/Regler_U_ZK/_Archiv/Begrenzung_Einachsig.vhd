----------------------------------------------------------------------------------
-- Company: 
-- Engineer: B. Spichartz
-- 
-- Create Date: 29.03.2022
-- Design Name: 
-- Module Name: Begrenzung_Einachsig
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- - Vorgabe des Sollwerts i_x_Soll und betragsmaessige Begrenzung des Ausgabewerts o_x_lim auf i_x_max.
-- - Wenn Begrenzung erreicht wird Flag o_lim_flag auf Eins gesetzt. Ansonsten bleibt es bei Null.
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

entity Begrenzung_Einachsig is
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
end Begrenzung_Einachsig;

architecture Behavioral of Begrenzung_Einachsig is

--# COMPONENT #

--# SIGNALE #
signal r_x_max : sfixed(10 downto -13) := (others => '0');
signal r_x_Soll  : sfixed(10 downto -13) := (others => '0');
signal r_x_Soll_Betr  : sfixed(10 downto -13) := (others => '0');
signal r_x_lim      : sfixed (10 downto -13) := (others => '0');
signal r_lim_flag    : STD_LOGIC := '0';
signal r_Vz : STD_LOGIC := '0';

-- Entity Signale
signal r_Eingabe_Start, r_Fertig : STD_LOGIC := '0';

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_BILDE_BETRAEGE,
                     S_PRUEFE_BEGRENZUNG,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

begin

--# INSTANZEN #

--# KOMBINATORIK #

o_x_lim <= r_x_lim;
o_lim_flag <= r_lim_flag;
o_Fertig <= r_Fertig;


--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Eingabe_Start <= '0';
    else
      state <= next_state;
      r_Eingabe_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingabe_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Eingabe_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_BILDE_BETRAEGE;
      
   when S_BILDE_BETRAEGE =>
      next_state <= S_PRUEFE_BEGRENZUNG;
      
    when S_PRUEFE_BEGRENZUNG =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingabe_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when others =>
    --Do nothing  
     
  end case;
end process;


BRECHNE_I_MAX : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
    
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_x_max <= i_x_max;
        r_x_Soll <= i_x_Soll;
        
     when S_BILDE_BETRAEGE =>
        if (r_x_Soll > to_sfixed(0,10,-13)) then
            r_x_Soll_Betr <= r_x_Soll;
            r_Vz <= '0';
        else
            r_x_Soll_Betr <= resize(-r_x_Soll, 10,-13);
            r_Vz <= '1';
        end if;
        
      when S_PRUEFE_BEGRENZUNG =>
        if (r_x_Soll_Betr > r_x_max) then --Begrenzung fuer d-Anteil erreicht
            if (r_Vz = '0') then
                r_x_lim <= r_x_max;
            else
                r_x_lim <= resize(-r_x_max,10,-13);
            end if;
            r_lim_flag <= '1';
        else
            r_x_lim <= r_x_Soll;
            r_lim_flag <= '0';
        end if;
        
      -- Abfrage ob i_q > r_max_q, wenn ja auf Maximalwert begrenzen
      
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;

ENTITY_FERTIG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
