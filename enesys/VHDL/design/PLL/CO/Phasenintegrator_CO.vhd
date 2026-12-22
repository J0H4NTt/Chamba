----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 07.12.2021 09:40:38
-- Design Name: 
-- Module Name: Phasenintegrator_CO - Behavioral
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

entity Phasenintegrator_CO is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_Ts      : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_Delta_w : in  sfixed (16 downto -7);
    o_theta   : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
  );
end Phasenintegrator_CO;

architecture Behavioral of Phasenintegrator_CO is

--# COMPONENT #

COMPONENT DI_mod_pm_pi_24_24_48 is
  Generic(
    L_I : integer; -- max. 24 Vorkommastellen 
    R_I : integer;
    L_O : integer; -- max. L_O bis R_O 48-bit Wort
    R_O : integer
  );
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_Ts        : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_Argument  : in  sfixed (L_I downto R_I);
    o_Integral  : out sfixed (L_O downto R_O);
    o_Fertig    : out STD_LOGIC
  );
end COMPONENT;

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_DI,
                     S_WARTE_DI_FERTIG,
                     S_DI_FERTIG,
                     S_ERGEBNIS_ABSPEICHERN,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Eingang_Start, r_Fertig : STD_LOGIC := '0';
signal r_theta : sfixed (2 downto -21) := (others => '0');

-- DI_Trapez
--constant c_Ts_half : sfixed (-10 downto -33) := to_sfixed(0.00001,-10,-33); -- 24 bit Breit
-- Ts wird nun von außen "zentral" auf der SVEPLL-Ebene vorgegeben!
signal r_Delta_w : sfixed (16 downto -7) := (others => '0');
signal r_theta_DI : sfixed (2 downto -21) := (others => '0');
signal r_Starte_DI, r_Fertig_DI : STD_LOGIC := '0';

begin

--# INSTANZEN #

Integrator : DI_mod_pm_pi_24_24_48 -- DI_Trapez_mod_pm_pi 
  Generic map(
    L_I => i_Delta_w'LEFT  , 
    R_I => i_Delta_w'RIGHT , 
    L_O => r_theta_DI'LEFT , 
    R_O => r_theta_DI'RIGHT
  )
  Port map( 
    i_Clk       => i_Clk,
    i_Reset     => i_Reset,
    i_Start     => r_Starte_DI,
    i_Ts        => i_Ts,
    i_Argument  => r_Delta_w,
    o_Integral  => r_theta_DI,
    o_Fertig    => r_Fertig_DI
  );

--# KOMBINATORIK #

o_theta  <= r_theta;
o_Fertig <= r_Fertig;

--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Eingang_Start <= '0';
    else
      state <= next_state;
      r_Eingang_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingang_Start, r_Fertig_DI)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Eingang_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_DI;
      
    when S_STARTE_DI =>
      next_state <= S_WARTE_DI_FERTIG;
      
    when S_WARTE_DI_FERTIG =>
      if r_Fertig_DI = '1' then
        next_state <= S_DI_FERTIG;
      else
        next_state <= S_WARTE_DI_FERTIG;
      end if;
      
    when S_DI_FERTIG =>
      next_state <= S_ERGEBNIS_ABSPEICHERN;
      
    when S_ERGEBNIS_ABSPEICHERN =>
      next_state <= S_FERTIG;
      
    when S_FERTIG =>
      if r_Eingang_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STEUERUNG_DI : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE => 
        r_Delta_w <= i_Delta_w;
      
      when S_STARTE_DI => 
        r_Starte_DI <= '1';
      
      when S_ERGEBNIS_ABSPEICHERN => 
        r_theta <= r_theta_DI;
        
      when others => 
        r_Starte_DI <= '0';
        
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
