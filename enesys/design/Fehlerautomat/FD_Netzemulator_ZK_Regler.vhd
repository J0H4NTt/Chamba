----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 23.09.2021 17:31:03
-- Design Name: 
-- Module Name: Fault_Detection - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity FD_Netzemulator_ZK_Regler is
Port ( 
    i_clk               : in std_logic;
    i_start             : in std_logic;
    i_reset             : in std_logic;
    i_quit              : in std_logic; -- Fehler quittieren. Fehlersignal geht erst auf 0, wenn keine Fehler mehr anliegen UND i_quit='1' ist
    i_Zustand_FPGA      : in STD_LOGIC_VECTOR(2 downto 0); -- Zustand des Zustandsautomaten einlesen
    i_I_RN_max          : in sfixed (10 downto -13);
    i_I_C_max           : in sfixed (10 downto -13);
    i_U_N_max           : in sfixed (10 downto -13);
    i_U_ZK_min          : in sfixed (10 downto -13);
    i_U_ZK_max          : in sfixed (10 downto -13);
    i_U_S_max           : in sfixed (10 downto -13);
    i_I_RN_1            : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_RN_2            : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_RN_3            : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_C_1             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_C_2             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_I_C_3             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_U_N_1             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_U_N_2             : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
    i_U_N_3             : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_ZK_1            : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_ZK_2            : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_U_S_12            : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
    i_PLL_not_locked    : in std_logic;
    
    -- Output sind die Fehlerbits
    -- 0 -> frei
    -- 1 -> Netzspannung zu groß
    -- 2 -> Wechselrichterstrom zu groß
    -- 3 -> Kondensatorstrom zu groß
    -- 4 -> ZK 1 Spannung zu niedrig
    -- 5 -> ZK 1 Spannung zu hoch
    -- 6 -> ZK 2 Spannung zu niedrig
    -- 7 -> ZK 2 Spannung zu hoch
    -- 8 -> Statorspannung zu hoch
    -- 9 -> PLL nicht eingerastet (Bisher nicht implementiert)
    o_fault             : out std_logic_vector (9 downto 0); -- nicht binär kodiert, da mehrere Fehler gleichzeitig auftreten können
    o_collective_fault  : out std_logic
);
end FD_Netzemulator_ZK_Regler;

architecture Behavioral of FD_Netzemulator_ZK_Regler is





-- ################################################################################################
-- Signale

-- Eingangssignale
signal r_clk                            : std_logic :='0';
signal r_quit                           : std_logic :='0';
signal r_reset                          : std_logic :='0';
signal r_start                          : std_logic :='0';
signal r_Zustand_FPGA                   : STD_LOGIC_VECTOR(2 downto 0) := (others => '0');

signal r_I_RN_1, r_I_RN_2, r_I_RN_3     : sfixed (10 downto -13) := to_sfixed(0,10,-13); 
signal r_I_C_1, r_I_C_2, r_I_C_3        : sfixed (10 downto -13) := to_sfixed(0,10,-13); 
signal r_U_N_1, r_U_N_2, r_U_N_3        : sfixed (10 downto -13) := to_sfixed(0,10,-13); 
signal r_U_ZK_1, r_U_ZK_2               : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_U_S_12                         : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_PLL_not_locked                 : std_logic :='0';
-- Ausgangssignale
signal r_fault                          : std_logic_vector (9 downto 0) := (others => '0');
signal r_fault_sum                      : std_logic:='0';

-- Maximalwerte
signal r_I_RN_max   : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- := to_sfixed(60,10,-13);
signal r_I_C_max    : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- := to_sfixed(20,10,-13);
signal r_U_N_max    : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- := to_sfixed(200,10,-13); -- to do: Strang oder Leiter-Leiter?
signal r_U_ZK_min   : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- := to_sfixed(-2,10,-13); -- geteilter Spannungszwischenkreis! ==> Dieser Wert gilt für einen Kondensator
signal r_U_ZK_max   : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- := to_sfixed(15,10,-13); -- geteilter Spannungszwischenkreis! ==> Dieser Wert gilt für einen Kondensator
signal r_U_S_max    : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- := to_sfixed(200,10,-13); -- max. Statorspannung. to do: Strang oder Leiter-Leiter?

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_BERECHNUNGEN,
                     S_WARTE,
                     S_FERTIG 
                    );
signal r_state, r_next_state : state_type   := S_WARTE_START;
signal r_Eingang_Start, r_Fertig            : STD_LOGIC := '0';


---- debug
--attribute mark_debug : string;
--attribute mark_debug of r_state, r_next_state : signal is "true"; -- Zustand
--attribute mark_debug of r_I_RN_max, r_I_C_max, r_U_N_max, r_U_ZK_min, r_U_ZK_max, r_U_S_max : signal is "true"; -- Grenzwerte
--attribute mark_debug of r_start, r_reset, r_quit, r_fault, r_fault_sum : signal is "true"; -- Steuersignale

---- Messwerte
--attribute mark_debug of r_I_RN_1, r_I_RN_2, r_I_RN_3  : signal is "true";
--attribute mark_debug of r_I_C_1, r_I_C_2, r_I_C_3     : signal is "true";
--attribute mark_debug of r_U_N_1, r_U_N_2, r_U_N_3     : signal is "true";
--attribute mark_debug of r_U_ZK_1, r_U_ZK_2            : signal is "true";
--attribute mark_debug of r_U_S_12                      : signal is "true";
--attribute mark_debug of r_PLL_not_locked              : signal is "true";
-- ################################################################################################


begin


  

--# KOMBINATORIK #

-- Eingänge
r_clk       <= i_clk;
r_quit      <= i_quit;
r_reset     <= i_reset;
r_start     <= i_start;
r_Zustand_FPGA <= i_Zustand_FPGA;

-- Maximalwerte einlesen
r_I_RN_max  <= i_I_RN_max;
r_I_C_max   <= i_I_C_max;  
r_U_N_max   <= i_U_N_max; 
r_U_ZK_min  <= i_U_ZK_min; 
r_U_ZK_max  <= i_U_ZK_max; 
r_U_S_max   <= i_U_S_max;


-- Sammelfehler
r_fault_sum <= r_fault(0) or r_fault(1) or r_fault(2) or r_fault(3) or r_fault(4) or r_fault(5) or r_fault(6) or r_fault(7) or r_fault(8) or r_fault(9);

-- Ausgänge
o_fault             <= r_fault;
o_collective_fault  <= r_fault_sum;

-- ################################################################################################
--# PROZESSE #

SYNC_PROZESS : process (r_clk)
begin
  if rising_edge(r_clk) then
    if r_reset = '1' then
      r_state <= S_WARTE_START; -- reset aktiv => in "Warte auf Start" versetzen
      r_Eingang_Start <= '0'; -- r_Eingang_Start durch Reset überschreiben
    else
      r_state <= r_next_state; -- nächsten Zustand setzen
      r_Eingang_Start <= r_start; -- Start-Signal weiterleiten
    end if;
  end if;
end process;



NEXT_STATE_DECODE : process(r_state, r_Eingang_Start) -- Zustandsautomaten steuern
begin
      case (r_state) is
        when S_WARTE_START => -- wenn auf Start wartend
          if r_Eingang_Start = '1' then -- wenn Start-Signal kommt
            r_next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE; -- Zustand S_LOKALE_SPEICHERUNG_EINGAENGE setzen
          else
            r_next_state <= S_WARTE_START; -- sonst in S_WARTE_START bleiben
          end if;
          
        when S_LOKALE_SPEICHERUNG_EINGAENGE =>
          -- alle Signale der ADCs lesen und abspeichern      
          r_next_state <= S_STARTE_BERECHNUNGEN;
          
        when S_STARTE_BERECHNUNGEN =>
          -- alle Überprüfungen starten      
          r_next_state <= S_WARTE; -- immer einen Schritt warten, bis Komponenten fertig sind mit ihren Berechnungen
          
        when S_WARTE =>
          r_next_state <= S_FERTIG; -- nun sind alle Berechnungen abgeschlossen
    
        when S_FERTIG =>
          if r_Eingang_Start = '0' then -- wenn Start-Signal mittlerweile auf 0 ist => S_WARTE_START
            r_next_state <= S_WARTE_START; 
          else
            r_next_state <= S_FERTIG; -- wenn Start-Signal noch HIGH ist => in S_FERTIG bleiben
          end if;
          
      end case;
end process;



tasks : process(r_clk) -- zustandsabhängige tasks
begin
    if rising_edge(r_clk) then
        case (r_state) is
            when S_LOKALE_SPEICHERUNG_EINGAENGE =>
              -- alle Signale der ADCs lesen und abspeichern
              -- "i_Start   => r_ADC_fertig" => beginnen, sobald ADC fertig ist
                r_I_RN_1    <= i_I_RN_1;
                r_I_RN_2    <= i_I_RN_2;
                r_I_RN_3    <= i_I_RN_3;
                r_I_C_1     <= i_I_C_1;
                r_I_C_2     <= i_I_C_2;
                r_I_C_3     <= i_I_C_3;  
                r_U_N_1     <= i_U_N_1;
                r_U_N_2     <= i_U_N_2;
                r_U_N_3     <= i_U_N_3;
                r_U_ZK_1    <= i_U_ZK_1;
                r_U_ZK_2    <= i_U_ZK_2;         
                r_U_S_12    <= i_U_S_12;
                r_PLL_not_locked <= i_PLL_not_locked;
                
                
            when S_STARTE_BERECHNUNGEN =>        
                -- Output sind die Fehlerbits
                -- 0 -> frei
                -- 1 -> Netzspannung zu groß
                -- 2 -> Wechselrichterstrom zu groß
                -- 3 -> Kondensatorstrom zu groß
                -- 4 -> ZK 1 Spannung zu niedrig
                -- 5 -> ZK 1 Spannung zu hoch
                -- 6 -> ZK 2 Spannung zu niedrig
                -- 7 -> ZK 2 Spannung zu hoch
                -- 8 -> Statorspannung zu hoch
                -- 9 -> PLL nicht eingerastet
            
                -- Quittieren der Fehler. Falls Fehler noch nicht behoben ist, wird r_fault erneut =1 gesetzt. Somit geht o_fault nicht zwischendurch auf 0
                if r_quit = '1' then
                    r_fault <= (others => '0');            
                end if;
                            
                -- Netzspannung zu groß?
                if (r_U_N_1 > r_U_N_max) or (r_U_N_2 > r_U_N_max) or (r_U_N_3 > r_U_N_max) or (r_U_N_1 < -r_U_N_max) or (r_U_N_2 < -r_U_N_max) or (r_U_N_3 < -r_U_N_max) then
                    r_fault(1) <= '1';
                end if;
                
                -- Wechselrichterströme zu groß?
                if (r_I_RN_1 > r_I_RN_max) or (r_I_RN_2 > r_I_RN_max) or (r_I_RN_3 > r_I_RN_max) or (r_I_RN_1 < -r_I_RN_max) or (r_I_RN_2 < -r_I_RN_max) or (r_I_RN_3 < -r_I_RN_max) then
                    r_fault(2) <= '1';
                end if;
                
                -- Kondensatorströme zu groß?
                if (r_I_C_1 > r_I_C_max) or (r_I_C_2 > r_I_C_max) or (r_I_C_3 > r_I_C_max) or (r_I_C_1 < -r_I_C_max) or (r_I_C_2 < -r_I_C_max) or (r_I_C_3 < -r_I_C_max) then
                    r_fault(3) <= '1';
                end if;
                
                -- UZK 1 zu klein?
                if (r_Zustand_FPGA = "010") and (r_U_ZK_1 < r_U_ZK_min) then -- nur Unterspannung prüfen, wenn r_Zustand_FPGA = im Betrieb ist. In Warten auf Vorladen und Warte Freigabe ist UZK eh geringer
                    r_fault(4) <= '1';
                end if;
                
                -- UZK 1 zu groß?
                if (r_U_ZK_1 > r_U_ZK_max) then
                    r_fault(5) <= '1';
                end if;
                
                -- UZK 2 zu klein?
                if (r_Zustand_FPGA = "010") and (r_U_ZK_2 < r_U_ZK_min) then
                    r_fault(6) <= '1';
                end if;
                
                -- UZK 2 zu groß?
                if (r_U_ZK_2 > r_U_ZK_max) then
                    r_fault(7) <= '1';
                end if;
                
                -- Statorspannung zu groß?
                if (r_U_S_12 > r_U_S_max) or (r_U_S_12 < -r_U_S_max) then
                    r_fault(8) <= '1';
                end if;
                    
                -- PLL nicht eingerastet?
                if (r_PLL_not_locked = '1') then
                    r_fault(9) <= '1';
                end if;
                
                      
            when S_FERTIG =>
                r_Fertig <= '1'; -- wird hier eigentlich nicht benötigt
                
            when others =>
                r_Fertig <= '0'; -- wird hier eigentlich nicht benötigt
         
        end case;
    end if;
end process;


end Behavioral;
