----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 22:53:41
-- Design Name: 
-- Module Name: Frequenzabweichung - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: Additional Pipelining imbedded Lars Siepelmeyer -> 15.09.2025 Multiplikation der Normierung in zwei Schritte aufgeteilt 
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

entity Frequenzabweichung is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_u_LF    : in  sfixed (20 downto -27);
    i_omega_0 : in  sfixed (10 downto -7);
    --i_Wahl_Spannung : in std_logic_vector(2 downto 0);
    o_Delta_w : out sfixed (16 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end Frequenzabweichung;

architecture Behavioral of Frequenzabweichung is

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
signal ADD_A  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others=>'0');
signal ADD_B  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others=>'0');
signal ADD_CE : STD_LOGIC := '0';
signal ADD_S  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others=>'0');

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     --S_LESE_KEHRWEHRT,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_RESIZING,
                     S_VORBEREITE_ADD,
                     S_STARTE_ADD,
                     S_WARTE,
                     S_ERGEBNIS_SETZEN,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;
signal Aktiviere_DSP : STD_LOGIC := '0';

-- Entity Signale
signal r_Eingang_Start, r_Fertig : STD_LOGIC := '0';

-- Eingangssignal 
signal r_u_LF_norm : sfixed (13 downto -34) := (others => '0');
signal r_u_LF_norm_raw : sfixed (20 downto -55) := (others => '0'); -- Wert für Multiplikation der Normierung 

constant c_Kehrwert_von_325 : sfixed (-4 downto -31) := to_sfixed(0.003076923076923,-4,-31);
--constant c_Kehrwert_von_300 : sfixed (-4 downto -31) := to_sfixed(0.003333333333333,-4,-31); -- 300V Amplitude
--constant c_Kehrwert_von_250 : sfixed (-4 downto -31) := to_sfixed(0.004,-4,-31); -- 250V Amplitude
--constant c_Kehrwert_von_200 : sfixed (-4 downto -31) := to_sfixed(0.005,-4,-31); -- 200V Amplitude
--constant c_Kehrwert_von_150 : sfixed (-4 downto -31) := to_sfixed(0.006666666666666,-4,-31); -- 250V Amplitude
--constant c_Kehrwert_von_100 : sfixed (-4 downto -31) := to_sfixed(0.01,-4,-31); -- 100V Amplitude
--constant c_Kehrwert_von_50 : sfixed (-4 downto -31) := to_sfixed(0.02,-4,-31); -- 50V Amplitude
--constant c_Kehrwert_von_25 : sfixed (-4 downto -31) := to_sfixed(0.04,-4,-31); -- 25V Amplitude

signal r_Kehrwert : sfixed(-4 downto -31) := to_sfixed(0.003076923076923,-4,-31);


-- Ausgangssignal
signal r_Delta_w : sfixed (16 downto -7) := (others => '0');


begin

--# INSTANZEN #

ADD_FREQ : add_dsp_48_48_48
  PORT MAP (
    A     => ADD_A,
    B     => ADD_B,
    CLK   => i_Clk,
    CE    => ADD_CE,
    SCLR  => i_Reset,
    S     => ADD_S
  );
    

--# KOMBINATORIK #

ADD_CE <= Aktiviere_DSP;
o_Delta_w <= r_Delta_w;
o_Fertig  <= r_Fertig;

--# PROZESSE #

SYNC_PROZESS : process(i_Clk)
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

NEXT_STATE_DECODE : process(state, r_Eingang_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Eingang_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    --when S_LESE_KEHRWEHRT =>
      --next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_RESIZING;
      
    when S_RESIZING =>
      next_state <= S_VORBEREITE_ADD;
      
    when S_VORBEREITE_ADD =>
      next_state <= S_STARTE_ADD;
      
    when S_STARTE_ADD =>
      next_state <= S_WARTE;
      
    when S_WARTE =>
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

STEUERUNG_ADDIERER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
--      when S_LESE_KEHRWEHRT =>
--        case (i_Wahl_Spannung) is
--          when "000" => r_Kehrwert <= c_Kehrwert_von_25;
--          when "001" => r_Kehrwert <= c_Kehrwert_von_50;
--          when "010" => r_Kehrwert <= c_Kehrwert_von_100;
--          when "011" => r_Kehrwert <= c_Kehrwert_von_150;
--          when "100" => r_Kehrwert <= c_Kehrwert_von_200;
--          when "101" => r_Kehrwert <= c_Kehrwert_von_250;
--          when "110" => r_Kehrwert <= c_Kehrwert_von_300;
--          when "111" => r_Kehrwert <= c_Kehrwert_von_325;
--        end case;


      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        --r_u_LF_norm <= resize( i_u_LF * c_Kehrwert_von_325 , r_u_LF_norm );
        r_u_LF_norm_raw <= i_u_LF * c_Kehrwert_von_325; 
        
      when S_RESIZING => 
        r_u_LF_norm <= resize(r_u_LF_norm_raw, 13, -34); 
        
      when S_VORBEREITE_ADD =>
        Aktiviere_DSP <= '1';
        ADD_A <= std_logic_vector( r_u_LF_norm );
        ADD_B <= std_logic_vector( resize( i_omega_0 , r_u_LF_norm ) );
        
      when S_ERGEBNIS_SETZEN =>
        r_Delta_w <= resize( to_sfixed( ADD_S , r_u_LF_norm ) , r_Delta_w );
        
      when S_FERTIG =>
        Aktiviere_DSP <= '0';
      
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
