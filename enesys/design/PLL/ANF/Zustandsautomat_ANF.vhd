----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05.12.2021 17:40:26
-- Design Name: 
-- Module Name: Zustandsautomat_ANF - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsautomat_ANF is
  Port ( 
    i_Clk               : in  STD_LOGIC;
    i_Reset             : in  STD_LOGIC;
    i_Start_ANF         : in  STD_LOGIC;
    o_Fertig_ANF        : out STD_LOGIC;
    o_Start_Differenz   : out STD_LOGIC;
    i_Fertig_Differenz  : in  STD_LOGIC;
    o_Start_Mischer     : out STD_LOGIC;
    i_Fertig_Mischer    : in  STD_LOGIC;
    o_Start_DI          : out STD_LOGIC;
    i_Fertig_DI         : in  STD_LOGIC;
    o_Start_AUS         : out STD_LOGIC;
    i_Fertig_AUS        : in  STD_LOGIC
  );
end Zustandsautomat_ANF;

architecture Behavioral of Zustandsautomat_ANF is

--# Signale #
-- Zustandsautomat:
-- Signale, die den Zustandsautomtaten beschreiben:
--   state: 		  Aktueller Zustand des Automaten
-- 	 next_state: 	Nachfolgezustand bei der naechsten Taktflanke; wird im
--			          kombinatorischen Prozess NEXT_STATE_DECODE ermittelt.
-- Eigene Typen deklarieren:
--   state_type:  Zustand des Automatens
type state_type is ( S_WARTE_START,
                     S_STARTE_DIFFERENZ,
                     S_WARTE_DIFFERENZ_FERTIG,
                     S_DIFFERENZ_FERTIG,
                     S_STARTE_MISCHER, -- Mischer um einen Takt entzerren, ggf. nicht notwendig!
                     S_WARTE_MISCHER_FERTIG,
                     S_MISCHER_FERTIG,
                     S_STARTE_DI, -- DI um einen Takt entzerren
                     S_WARTE_DI_FERTIG,
                     S_DI_FERTIG,
                     S_STARTE_AUSGANG, -- AUSGANG um einen Takt entzerren
                     S_WARTE_AUSGANG_FERTIG,
                     S_AUSGANG_FERTIG,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

signal Eingangsstartsignal : STD_LOGIC := '0';
signal Fertig_ANF : STD_LOGIC := '0';

-- Eingangsdifferenz berechnen:
signal  Start_Differenz : STD_LOGIC := '0';
signal Fertig_Differenz : STD_LOGIC := '0';

-- Erste Mischerstufe im ANF:
signal  Start_Mischer : STD_LOGIC := '0';
signal Fertig_Mischer : STD_LOGIC := '0';

-- Diskreter Integrator:
signal  Start_DI : STD_LOGIC := '0';
signal Fertig_DI : STD_LOGIC := '0';

-- Ausgang:
signal  Start_AUS : STD_LOGIC := '0';
signal Fertig_AUS : STD_LOGIC := '0';



begin

--# Kombinatorik #
o_Start_Differenz <=    Start_Differenz;
 Fertig_Differenz <= i_Fertig_Differenz;

o_Start_Mischer <=    Start_Mischer;
 Fertig_Mischer <= i_Fertig_Mischer;

o_Start_DI <=    Start_Di;
 Fertig_DI <= i_Fertig_DI;

o_Start_AUS <=    Start_AUS;
 Fertig_AUS <= i_Fertig_AUS;

o_FERTIG_ANF <= Fertig_ANF;

--# Prozesse #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if (i_Reset = '1') then
      state <= S_WARTE_START;
      Eingangsstartsignal <= '0';
    else
      state <= next_state;
      Eingangsstartsignal <= i_START_ANF;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, Eingangsstartsignal, Fertig_Differenz, Fertig_Mischer, Fertig_DI, Fertig_AUS)
begin
  case (state) is
    when S_WARTE_START =>
      if (Eingangsstartsignal = '1') then
        next_state <= S_STARTE_DIFFERENZ;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_STARTE_DIFFERENZ =>
      next_state <= S_WARTE_DIFFERENZ_FERTIG;

    when S_WARTE_DIFFERENZ_FERTIG =>
      if Fertig_Differenz = '1' then
        next_state <= S_DIFFERENZ_FERTIG; 
      else
        next_state <= S_WARTE_DIFFERENZ_FERTIG;
      end if;

    when S_DIFFERENZ_FERTIG =>
      next_state <= S_STARTE_MISCHER;
      
    when S_STARTE_MISCHER =>
      next_state <= S_WARTE_MISCHER_FERTIG;

    when S_WARTE_MISCHER_FERTIG =>
      if Fertig_Mischer = '1' then
        next_state <= S_MISCHER_FERTIG; 
      else
        next_state <= S_WARTE_MISCHER_FERTIG;
      end if;

    when S_MISCHER_FERTIG =>
      next_state <= S_STARTE_DI;
      
    when S_STARTE_DI =>
      next_state <= S_WARTE_DI_FERTIG;

    when S_WARTE_DI_FERTIG =>
      if Fertig_DI = '1' then
        next_state <= S_DI_FERTIG; 
      else
        next_state <= S_WARTE_DI_FERTIG;
      end if;

    when S_DI_FERTIG =>
      next_state <= S_STARTE_AUSGANG;
      
    when S_STARTE_AUSGANG =>
      next_state <= S_WARTE_AUSGANG_FERTIG;

    when S_WARTE_AUSGANG_FERTIG =>
      if Fertig_AUS = '1' then
        next_state <= S_AUSGANG_FERTIG; 
      else
        next_state <= S_WARTE_AUSGANG_FERTIG;
      end if;

    when S_AUSGANG_FERTIG =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if Eingangsstartsignal = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STARTE_DIFFERENZ : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_DIFFERENZ =>
        Start_Differenz <= '1';

      when others =>
        Start_Differenz <= '0';

    end case;
  end if;
end process;

STARTE_MISCHER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_MISCHER =>
        Start_Mischer <= '1';

      when others =>
        Start_Mischer <= '0';

    end case;
  end if;
end process;

STARTE_DI : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_DI =>
        Start_DI <= '1';

      when others =>
        Start_DI <= '0';

    end case;
  end if;
end process;

STARTE_AUSGANG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_AUSGANG =>
        Start_AUS <= '1';

      when others =>
        Start_AUS <= '0';

    end case;
  end if;
end process;

ANF_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG =>
        Fertig_ANF <= '1';

      when others =>
        Fertig_ANF <= '0';

    end case;
  end if;
end process;

end Behavioral;
