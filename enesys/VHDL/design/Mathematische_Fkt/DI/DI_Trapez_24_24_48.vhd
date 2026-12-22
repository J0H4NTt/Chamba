----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 04.03.2022 11:49:29
-- Design Name: 
-- Module Name: DI_Trapez_24_24_48 - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: -- READ ME --
    -- Aktualisierung des diskreten Integrators
    -- Grundlage: Lauffaehiger Integrator aus der Masterarbeit von Lammersmann
    -- Pipeline-Struktur mit Start/Fertig-Impulsen
        -- Zustandsautomat ist durch SYNC-Prozess mit der Clk synchronisiert
        -- Zustandsautomat uebernimmt ausschließlich Zustandsuebergaenge
        -- Operationen erfolgen in eigenen Prozessen, die mit der Clk synchronisiert sind
    -- Addition und Multiplikationen sind durch IP-Cores (DSP-Elemente) optimal umgesetzt
    -- Eingangsgroesse ist das Argument des Integrators
        -- wurde als Generic definiert, wird aber intern auf 24 bit eingekuerzt
        -- d.h. Benutzer muss aufpassen, nicht mehr als 24 Vorkommastellen zu uebergeben
        -- groessere Ranges werden automatisch abgeschnitten (Nachkommastellen)
    -- Ergebnis kann bis zu 48 bit gross sein
        -- d.h. Benutzer muss nur sicherstellen, nicht zu grosse Ranges einzustellen
--
--
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 1.00 - Auslagerung in synchronisierte Prozesse
-- Revision 1.01 - Anpassung der Range von i_Ts (damit interner Ueberlaufgrenze erhoeht wird)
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

entity DI_Trapez_24_24_48 is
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
end DI_Trapez_24_24_48;

-- # COPY-PASTE fuer andere Entitaeten: #
-- constant c_Ts : sfixed (-10 downto -33) := to_sfixed(0.00001,-10,-33);

architecture Behavioral of DI_Trapez_24_24_48 is

--# Komponenten #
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
--signal MULT_Ergebnis : sfixed (L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT) := (others => '0');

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
--signal ADD_1_Ergebnis : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');
signal ADD_2_Ergebnis : sfixed ( L_I+i_Ts'LEFT+1 downto (L_I+1-24)+i_Ts'RIGHT ):= (others => '0');


--# Signale #

-- Entity Signale:
signal r_Eingabe_Start : STD_LOGIC := '0';
signal r_Fertig        : STD_LOGIC := '0';
signal r_Ts_SLV : STD_LOGIC_VECTOR (23 downto 0) := (others => '0');

-- Signal für nächsten Zyklus abspeichern
signal x1   : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal x2   : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal x1_d : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');
signal x2_d : STD_LOGIC_VECTOR (47 downto 0) := (others => '0');

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_MULT, -- Eingang * (Zyklusschrittweite / 2)
                     S_WARTE_MULT_1,
                     S_MULT_FERTIG,
                     S_STARTE_ADD, -- 
                     S_WARTE_ADD,
                     S_ADD_FERTIG,
                     S_STARTE_ADD_II,
                     S_WARTE_ADD_II,
                     S_ADD_II_FERTIG,
                     S_FERTIG,
                     S_RESET 
                    );
signal state      : state_type := S_WARTE_START;
signal next_state : state_type := S_WARTE_START;


begin

--# Instanzen #
MULT : mult_dsp_24_24_48
  PORT MAP (
    CLK  => i_Clk,
    A    => MULT_A,
    B    => MULT_B,
    CE   => MULT_CE,
    SCLR => MULT_SCLR,
    P    => MULT_P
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

--# Kombinatorik #
MULT_SCLR   <= i_Reset;
ADD_SCLR    <= i_Reset;
r_Ts_SLV    <= std_logic_vector(i_Ts); -- i_Ts muss zwingend 24 bit sein
MULT_A      <= (23 downto 23 => '0') & r_Ts_SLV(23 downto 1); -- Länge 24, -10. Nachkommastelle
               -- hier wird ein Bit-Shift nach rechts realisiert, 
               -- d.h. MULT_A ist effektiv die Haelfte von Ts als 24-bit Wort
o_Integral  <= resize(ADD_2_Ergebnis,L_O,R_O);
o_Fertig    <= r_Fertig;

--# Prozesse #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_RESET;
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
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingabe_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when S_RESET =>
      next_state <= S_WARTE_START;
      
  end case;
end process;


LOKALE_SPEICHERUNG_EINGAENGE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE => 
        MULT_B <= std_logic_vector(resize(i_Argument,L_I,(L_I+1-24))); 
        -- L_I von Relevanz
        -- d.h. ggf. werden hier Nachkommastellen gekuerzt
      when others => 
        -- tue nichts
    end case;
  end if;
end process;

STEUERUNG_MULTIPLIZIERER : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_MULT => 
        MULT_CE <= '1';
        
      when S_WARTE_MULT_1 => 
        -- tue nichts;
        
      when S_MULT_FERTIG => 
        MULT_CE <= '0';
--        MULT_Ergebnis <= to_sfixed(MULT_P,MULT_Ergebnis'LEFT,MULT_Ergebnis'RIGHT);
        
      when others => 
        -- tue nichts
        
    end case;
  end if;
end process;

STEUERUNG_ADDIERER : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_MULT_FERTIG => -- wenn Multiplikation fertig, bereite Addition vor
        ADD_CE <= '1';
        ADD_A <= MULT_P;
        ADD_B <= x1_d; -- initialisiert mit 0 und speichert x1 nach Addition
        
      when S_STARTE_ADD =>
        x1 <= ADD_A; -- greife x1 ab (Ausgang des Multiplizierers)
        
      when S_WARTE_ADD =>
        -- tue nichts
        
      when S_ADD_FERTIG =>
--        ADD_1_Ergebnis <= to_sfixed(ADD_S,ADD_1_Ergebnis'LEFT,ADD_1_Ergebnis'RIGHT);
        ADD_A <= ADD_S;
        ADD_B <= x2_d; -- initialisiert mit 0 und speichert x1 nach Addition
        
      when S_STARTE_ADD_II =>
        -- tue nichts
        
      when S_WARTE_ADD_II =>
        -- tue nichts
        
      when S_ADD_II_FERTIG =>
        ADD_CE <= '0';
        ADD_2_Ergebnis <= to_sfixed(ADD_S,ADD_2_Ergebnis'LEFT,ADD_2_Ergebnis'RIGHT);
        x2 <= ADD_S; -- greife x2 ab (Ausgang des Addierers nach zweitem Durchlauf)
        x1_d <= x1; -- Abspeichern für nächsten Zyklus
        x2_d <= ADD_S; -- Abspeichern für nächsten Zyklus
      
      when S_RESET =>
        x1   <= (others=>'0');
        x2   <= (others=>'0');
        x1_d <= (others=>'0');
        x2_d <= (others=>'0');
      
      when others => 
        -- tue nichts
        
    end case;
  end if;
end process;

ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;

end Behavioral;
