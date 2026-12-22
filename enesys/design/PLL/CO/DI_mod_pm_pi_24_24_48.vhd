----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 05.03.2022 15:17:49
-- Design Name: 
-- Module Name: DI_mod_pm_pi_24_24_48 - Behavioral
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

entity DI_mod_pm_pi_24_24_48 is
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
end DI_mod_pm_pi_24_24_48;

architecture Behavioral of DI_mod_pm_pi_24_24_48 is

--# COMPONENT #
--  i.d.F. inkl. zugehoerender Signale der Ueberschaubarkeit halber

COMPONENT mult_dsp_24_24_48
  PORT (
    CLK : IN STD_LOGIC;
    A : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    CE : IN STD_LOGIC;
    SCLR : IN STD_LOGIC;
    P : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
  );
END COMPONENT;

signal MULT_A : STD_LOGIC_VECTOR (23 downto 0) := (others => '0');
signal MULT_B : STD_LOGIC_VECTOR (23 downto 0) := (others => '0');
signal MULT_P : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal MULT_CE, MULT_SCLR : STD_LOGIC := '0';
signal MULT_Ergebnis : sfixed (L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT) := (others => '0');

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

signal ADD_A : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal ADD_B : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal ADD_S : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal ADD_CE, ADD_SCLR : STD_LOGIC := '0';
signal ADD_1_Ergebnis : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');
signal ADD_2_Ergebnis : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');

signal ADD_2_Ergebnis_mod : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');
signal Ausgang : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_MULT, -- Eingang * (Zyklusschrittweite / 2)
                     S_WARTE_MULT_1,
                     S_MULT_FERTIG,
                     S_STARTE_ADD,
                     S_WARTE_ADD,
                     S_ADD_FERTIG,
                     S_STARTE_ADD_II,
                     S_WARTE_ADD_II,
                     S_ADD_II_FERTIG,
                     S_CHECK_INTEGRAL,
                     S_CHECK_INTEGRAL_II,
                     S_XI_OK,
                     S_XI_GROESSER_PI,
                     S_XI_KLEINER_MINUS_PI,
                     S_VORBEREITE_KOMP,
                     S_STARTE_KOMP,
                     S_WARTE_KOMP_FERTIG,
                     S_KOMP_FERTIG,
                     S_SETZE_SIGNALE,
                     S_FERTIG 
                    );
signal state      : state_type := S_WARTE_START;
signal next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal r_Ts_SLV : STD_LOGIC_VECTOR (23 downto 0) := (others => '0');

-- Signal für naechsten Zyklus abspeichern
signal x1   : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal x2   : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal x1_d : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal x2_d : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');

-- Signale fuer die Modulus Operationen
constant c_pi_half   : sfixed (3 downto -44) := to_sfixed( 1.570796326794897,3,-44);
constant c_pi        : sfixed (3 downto -44) := to_sfixed( 3.141592653589793,3,-44);
constant c_minus_pi  : sfixed (3 downto -44) := to_sfixed(-3.141592653589793,3,-44);
constant c_2pi       : sfixed (3 downto -44) := to_sfixed( 6.283185307179586,3,-44);
constant c_minus_2pi : sfixed (3 downto -44) := to_sfixed(-6.283185307179586,3,-44);
signal theta_komp    : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');


begin --# BEGIN #

--# INSTANZEN #

MULT : mult_dsp_24_24_48
  PORT MAP (
    CLK => i_Clk,
    A => MULT_A,
    B => MULT_B,
    CE => MULT_CE,
    SCLR => MULT_SCLR,
    P => MULT_P
  );
  
ADD : add_dsp_48_48_48
  PORT MAP (
    A     => ADD_A,
    B     => ADD_B,
    CLK   => i_Clk,
    CE    => ADD_CE,
    SCLR  => ADD_SCLR,
    S     => ADD_S
  );

--# KOMBINATORIK #

MULT_SCLR   <= i_Reset;
ADD_SCLR    <= i_Reset;
r_Ts_SLV    <= std_logic_vector(i_Ts); -- i_Ts muss zwingend 24 bit sein
MULT_A      <= (23 downto 23 => '0') & r_Ts_SLV(23 downto 1); -- Länge 24, -10. Nachkommastelle
               -- hier wird ein Bit-Shift nach rechts realisiert, 
               -- d.h. MULT_A ist effektiv die Haelfte von Ts als 24-bit Wort
o_Integral  <= resize(ADD_2_Ergebnis,L_O,R_O);
o_Fertig    <= r_Fertig;

--# PROZESSE #

SYNC_PROZESS : process(i_Clk)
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
      if (r_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_MULT;
      
    when S_STARTE_MULT =>
      next_state <= S_WARTE_MULT_1;
      
    when S_WARTE_MULT_1 =>
      next_state <= S_MULT_FERTIG;
      
    when S_MULT_FERTIG =>
      next_state <= S_STARTE_ADD;
      
    when S_STARTE_ADD =>
      next_state <= S_WARTE_ADD;
      
    when S_WARTE_ADD =>
      next_state <= S_ADD_FERTIG;
      
    when S_ADD_FERTIG =>
      next_state <= S_STARTE_ADD_II;
      
    when S_STARTE_ADD_II =>
      next_state <= S_WARTE_ADD_II;
      
    when S_WARTE_ADD_II =>
      next_state <= S_ADD_II_FERTIG;
      
    when S_ADD_II_FERTIG =>
      next_state <= S_CHECK_INTEGRAL;
      
    when S_CHECK_INTEGRAL =>
      if (ADD_2_Ergebnis < c_pi) then
        next_state <= S_CHECK_INTEGRAL_II;
      else
        next_state <= S_XI_GROESSER_PI;
      end if;
      
    when S_CHECK_INTEGRAL_II =>
      if (ADD_2_Ergebnis > c_minus_pi) then
        -- ja, innerhalb von -pi und pi
        next_state <= S_XI_OK;
      else
        next_state <= S_XI_KLEINER_MINUS_PI;
      end if;
      
    when S_XI_OK =>
      next_state <= S_SETZE_SIGNALE;
      
    when S_XI_GROESSER_PI =>
      next_state <= S_VORBEREITE_KOMP;
      
    when S_XI_KLEINER_MINUS_PI =>
      next_state <= S_VORBEREITE_KOMP;
      
    when S_VORBEREITE_KOMP =>
      next_state <= S_STARTE_KOMP;
      
    when S_STARTE_KOMP =>
      next_state <= S_WARTE_KOMP_FERTIG;
      
    when S_WARTE_KOMP_FERTIG =>
      next_state <= S_KOMP_FERTIG;
      
    when S_KOMP_FERTIG =>
      next_state <= S_SETZE_SIGNALE;
      
    when S_SETZE_SIGNALE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STEUERUNG_MULTIPLIZIERER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE => 
        MULT_B <= std_logic_vector(resize(i_Argument,L_I,(L_I+1-24)));
        
      when S_STARTE_MULT => 
        MULT_CE <= '1';
        
      when S_MULT_FERTIG => 
        MULT_CE <= '0';
        MULT_Ergebnis <= to_sfixed(MULT_P,MULT_Ergebnis'LEFT,MULT_Ergebnis'RIGHT);
        
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;

STEUERUNG_ADDIERER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_MULT_FERTIG => 
        ADD_A <= MULT_P;
        ADD_B <= x1_d; -- initialisiert mit 0 und speichert x1 nach Addition
        ADD_CE <= '1';
        
      when S_STARTE_ADD =>
        x1 <= MULT_P;
        
      when S_ADD_FERTIG =>
        ADD_1_Ergebnis <= to_sfixed(ADD_S,ADD_1_Ergebnis'LEFT,ADD_1_Ergebnis'RIGHT);
        ADD_A <= ADD_S;
        ADD_B <= x2_d; -- initialisiert mit 0 und speichert x1 nach Addition
        
      when S_ADD_II_FERTIG =>
        ADD_CE <= '0';
        ADD_2_Ergebnis <= to_sfixed(ADD_S,ADD_2_Ergebnis);
        
      when S_XI_OK =>
        ADD_2_Ergebnis_mod <= ADD_2_Ergebnis;
        x2 <= ADD_S;
        
      when S_XI_GROESSER_PI =>
        theta_komp <= resize(c_minus_2pi,theta_komp);
        x2 <= ADD_S;
        
      when S_XI_KLEINER_MINUS_PI =>
        theta_komp <= resize(c_2pi,theta_komp);
        
      when S_VORBEREITE_KOMP =>
        ADD_A <= ADD_S;
        ADD_B <= std_logic_vector(theta_komp);
        ADD_CE <= '1';
        
      when S_KOMP_FERTIG =>
        ADD_CE <= '0';
        ADD_2_Ergebnis_mod <= to_sfixed(ADD_S,ADD_2_Ergebnis_mod);
        x2 <= ADD_S;
        
      when S_SETZE_SIGNALE =>
        Ausgang <= ADD_2_Ergebnis_mod;
        x1_d <= x1; -- Abspeichern für nächsten Zyklus
        x2_d <= x2; -- Abspeichern für nächsten Zyklus
        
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
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
