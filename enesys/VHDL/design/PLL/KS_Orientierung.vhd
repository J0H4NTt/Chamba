----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 09.12.2021 09:35:09
-- Design Name: 
-- Module Name: KS_Orientierung - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 1.00 - Auslagerung in synchronisierten Prozess
--               - Ergaenzung um weitere Zustaende fuer den Automaten !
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

entity KS_Orientierung is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- 100 MHz
    i_Clk_Regelung  : in  STD_LOGIC; -- 20us = 50kHz !!
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    i_Phasenoffset  : in  sfixed (2 downto -21);
    i_theta_PSE     : in  sfixed (2 downto -21);
    o_Phasenwinkel  : out sfixed (2 downto -21);
    o_Fertig        : out STD_LOGIC
  );
end KS_Orientierung;

architecture Behavioral of KS_Orientierung is

--# COMPONENT #

COMPONENT add_dsp_48_48_48
  PORT (
    A : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
    CLK : IN STD_LOGIC;
    CE : IN STD_LOGIC;
    SCLR : IN STD_LOGIC;
    S : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
  );
END COMPONENT;
signal ADD_A : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal ADD_B : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0'); 
signal ADD_S : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0'); 
signal ADD_CE, Aktiviere_ADD : STD_LOGIC := '0';
signal r_Ergebnis_ADD       : sfixed (4 downto -43) := (others => '0');
signal r_Ergebnis_ADD_final : sfixed (4 downto -43) := (others => '0');


--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_ADD,
                     S_WARTE,
                     S_SETZE_ERGEBNIS,
                     S_PRUEFE_ERGEBNIS,
                     S_PRUEFE_ERGEBNIS_II,
                     S_THETA_OK,
                     S_THETA_GROESSER_PI,
                     S_THETA_KLEINER_MINUS_PI,
                     S_STARTE_KOMP,
                     S_WARTE_KOMP_1,
                     S_WARTE_KOMP_2,
                     S_SETZE_ERGEBNIS_FINAL,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal r_Phasenwinkel : sfixed (2 downto -21) := (others=>'0');

--constant c_pi_half  : sfixed (4 downto -43) := to_sfixed( 1.570796326794897,4,-43); -- wird nicht benoetigt an dieser Stelle...
constant c_pi        : sfixed (4 downto -43) := to_sfixed( 3.141592653589793,4,-43);
constant c_minus_pi  : sfixed (4 downto -43) := to_sfixed(-3.141592653589793,4,-43);
constant c_2pi       : sfixed (4 downto -43) := to_sfixed( 6.283185307179586,4,-43);
constant c_minus_2pi : sfixed (4 downto -43) := to_sfixed(-6.283185307179586,4,-43);


begin

--# INSTANZEN #

ADD : add_dsp_48_48_48
  PORT MAP (
    A    => ADD_A,
    B    => ADD_B,
    CLK  => i_Clk,
    CE   => ADD_CE,
    SCLR => i_Reset,
    S    => ADD_S
  );


--# KOMBINATORIK #

ADD_CE <= Aktiviere_ADD;

o_Phasenwinkel <= r_Phasenwinkel;
o_Fertig       <= r_Fertig;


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
      next_state <= S_STARTE_ADD;
      
    when S_STARTE_ADD =>
      next_state <= S_WARTE;
      
    when S_WARTE =>
      next_state <= S_SETZE_ERGEBNIS;
      
    when S_SETZE_ERGEBNIS =>
      next_state <= S_PRUEFE_ERGEBNIS;
      
    when S_PRUEFE_ERGEBNIS =>
      if r_Ergebnis_ADD < c_pi then
        next_state <= S_PRUEFE_ERGEBNIS_II;
      else
        next_state <= S_THETA_GROESSER_PI;
      end if;     
      
    when S_PRUEFE_ERGEBNIS_II =>
      if r_Ergebnis_ADD >= c_minus_pi then
        next_state <= S_THETA_OK;
      else
        next_state <= S_THETA_KLEINER_MINUS_PI;
      end if;
      
    when S_THETA_OK =>
      next_state <= S_STARTE_KOMP;
      
    when S_THETA_GROESSER_PI =>
      next_state <= S_STARTE_KOMP;
      
    when S_THETA_KLEINER_MINUS_PI =>
      next_state <= S_STARTE_KOMP;
      
    when S_STARTE_KOMP =>
      next_state <= S_WARTE_KOMP_1;
      
    when S_WARTE_KOMP_1 =>
      next_state <= S_WARTE_KOMP_2; 
      
    when S_WARTE_KOMP_2 =>
      next_state <= S_SETZE_ERGEBNIS_FINAL; 
      
    when S_SETZE_ERGEBNIS_FINAL =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STEUERUNG_ADDIERER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        -- anstatt resize: - Erweiterung des 24 bit Eingangs auf 48
        --                 - zusaetzlich werden 2 weitere VZ-Bits spendiert (hier MSB beruecksichtigen!)
        ADD_A <= (47 downto 46 => i_Phasenoffset(i_Phasenoffset'LEFT)) & to_stdlogicvector(i_Phasenoffset) & ( 21 downto 0 => '0');
        ADD_B <= (47 downto 46 =>    i_theta_PSE(   i_theta_PSE'LEFT)) & to_stdlogicvector(i_theta_PSE   ) & ( 21 downto 0 => '0');
        Aktiviere_ADD <= '1';
        
      when S_SETZE_ERGEBNIS =>
        Aktiviere_ADD <= '0';
        r_Ergebnis_ADD <= to_sfixed(ADD_S,r_Ergebnis_ADD); 
        
      when S_THETA_OK =>
        ADD_A <= (47 downto 0 => '0'); -- NULL, keine Kompensation
        ADD_B <= ADD_S;
        
      when S_THETA_GROESSER_PI =>
        -- Ergebnis größer als pi, subtrahiere 2*pi
        ADD_A <= std_logic_vector(c_minus_2pi); 
        ADD_B <= ADD_S;
        
      when S_THETA_KLEINER_MINUS_PI =>
        -- Ergebnis kleiner als -pi, addiere 2*pi
        ADD_A <= std_logic_vector(c_2pi); 
        ADD_B <= ADD_S;
        
      when S_STARTE_KOMP =>
        Aktiviere_ADD <= '1';
        
      when S_SETZE_ERGEBNIS_FINAL =>
        Aktiviere_ADD <= '0';
        r_Ergebnis_ADD_final <= to_sfixed(ADD_S,r_Ergebnis_ADD_final); 
        r_Phasenwinkel       <= to_sfixed(ADD_S(45 downto 22),r_Phasenwinkel);
        -- kein resize an dieser Stelle: - Phasenwinkel hat 24 bit
        --                               - Stelle 47 und 46 des 48-bit Wortes nicht erforderlich
        --                               - Beachte "Kommastelle" innerhalb des 48-bit Wortes!
        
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
