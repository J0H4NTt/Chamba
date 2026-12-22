----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 05.12.2021 15:24:34
-- Design Name: 
-- Module Name: Differenz_ANF - Behavioral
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
use work.EigeneTypen_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Differenz_ANF is
  Port ( 
    i_Clk     : in STD_LOGIC;
    i_Reset   : in STD_LOGIC;
    i_Start   : in STD_LOGIC;
    i_A       : in sfixed (10 downto -7);
    i_B       : in sfixed (10 downto -7);
    o_Y       : out sfixed (11 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end Differenz_ANF;

architecture Behavioral of Differenz_ANF is

--# COMPONENT #

-- DSP
COMPONENT sub_dsp48_18_18_19
  PORT (
    A : IN STD_LOGIC_VECTOR(17 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(17 DOWNTO 0);
    CLK : IN STD_LOGIC;
    CE : IN STD_LOGIC;
    S : OUT STD_LOGIC_VECTOR(18 DOWNTO 0)
  );
END COMPONENT;
signal A, B : STD_LOGIC_VECTOR (17 downto 0) := (others => '0');
signal S : STD_LOGIC_VECTOR (18 downto 0) := (others => '0');
signal CE : STD_LOGIC := '0';

--# SIGNALE #

signal r_Eingang_A : sfixed (10 downto -7) := (others => '0');
signal r_Eingang_B : sfixed (10 downto -7) := (others => '0');
signal r_Ausgang   : sfixed (11 downto -7) := (others => '0');
signal Aktiviere_DSP : STD_LOGIC := '0';

type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_SUBTRAKTION,
                     S_WARTE_1,
                     S_ERGEBNIS_SETZEN,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

signal r_Eingang_Start : STD_LOGIC := '0';
signal r_Fertig        : STD_LOGIC := '0';


begin

--# INSTANZEN #

SUBTR : sub_dsp48_18_18_19
  PORT MAP (
    A => A,
    B => B,
    CLK => i_Clk,
    CE => CE,
    S => S
  );

--# KOMBINATORIK #

A <= to_stdlogicvector(r_Eingang_A);
B <= to_stdlogicvector(r_Eingang_B);
CE <= Aktiviere_DSP;
o_Y <= r_Ausgang;
o_Fertig <= r_Fertig;

--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START; -- RESET Zustand hier nicht erforderlich -- DSP bekommt i_Reset direkt
      r_Eingang_Start <= '0';
    else
      state <= next_state;
      r_Eingang_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingang_Start)
begin
  case(state) is
    when S_WARTE_START =>
      if (r_Eingang_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_SUBTRAKTION;
      
    when S_STARTE_SUBTRAKTION =>
      next_state <= S_WARTE_1;
      
    when S_WARTE_1 =>
      next_state <= S_ERGEBNIS_SETZEN;
      
    when S_ERGEBNIS_SETZEN =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingang_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

--STARTE_SUBTRAKTION : process(i_Clk)
--begin
--  if rising_edge(i_Clk) then
--    case(state) is
--      when S_STARTE_SUBTRAKTION =>
--        CE <= '1';

--      when others =>
--        -- tue nichts.

--    end case;
--  end if;
--end process;

LOKALE_SPEICHERUNG_EINGAENGE : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_Eingang_A <= i_A;
        r_Eingang_B <= i_B;

      when others =>
        -- tue nichts.

    end case;
  end if;
end process;

ERGEBNIS_SETZEN : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_ERGEBNIS_SETZEN =>
        r_Ausgang <= to_sfixed(S, r_Ausgang);

      when others =>
        -- tue nichts.

    end case;
  end if;
end process;

STEUERUNG_DSP : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        Aktiviere_DSP <= '1';
        
      when S_FERTIG =>
        Aktiviere_DSP <= '0';
        
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;

OUTPUT_FERTIG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
