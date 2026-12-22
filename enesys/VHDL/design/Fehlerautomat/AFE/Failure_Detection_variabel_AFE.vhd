----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz & Niklas John
-- 
-- Create Date: 23.09.2021 17:31:03
-- Design Name: 
-- Module Name: Failure_Detection - Behavioral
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

entity Failure_Detection_variabel_AFE is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;
--i_quit   : in std_logic;
--Grid Side elements
i_I_HN_1, i_I_HN_2, i_I_HN_3, i_I_C_HN_12, i_I_C_HN_23, i_I_C_HN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
i_U_HN_1, i_U_HN_2, i_U_HN_3: in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--DC Link
i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--UN Side elements
i_I_UN_1, i_I_UN_2, i_I_UN_3, i_I_C_UN_12, i_I_C_UN_23, i_I_C_UN_31 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
i_U_UN_1, i_U_UN_2, i_U_UN_3 : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
--Failure from Power Converter (/FE_LWL)
i_FE_LWL : in std_logic;
--Grenzwerte
i_I_UN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_UN_min : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_U_UN_max : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_I_C_UN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_ZK_min : in sfixed (10 downto -13);  -- DC-Wert
i_U_ZK_max : in sfixed (10 downto -13);  -- DC-Wert
i_I_HN_max : in sfixed (10 downto -13); -- Amplitudenwert
i_U_HN_min : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_U_HN_max : in sfixed (10 downto -13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
i_I_C_HN_max : in sfixed (10 downto -13); -- Amplitudenwert
--Output sind die Fehlerbits
-- 0 -> Netzspannung HN zu klein
-- 1 -> Netzspannung HN zu groß
-- 2 -> Überstrom Umrichter HN
-- 3 -> Überstrom Filter HN
-- 4 -> ZK Spannung zu niedrig
-- 5 -> ZK Spannung zu hoch
-- 6 -> Netzspannung UN zu klein
-- 7 -> Netzspannung UN zu groß
-- 8 -> Überstrom Umrichter UN
-- 9 -> Überstrom Filter UN
-- 10 -> Failure from Power Converter FE_LWL
-- 11 -> PLL nicht eingerastet HN (Bisher nicht implementiert)
-- 12 -> PLL nicht eingerastet UN (Bisher nicht implementiert)
o_failure : out std_logic_vector (10 downto 0);
o_Fertig  : out STD_LOGIC
--o_failure_sum : out std_logic
);
end Failure_Detection_variabel_AFE;

architecture Behavioral of Failure_Detection_variabel_AFE is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_BERECHNE_BETRAEGE,
                     S_FEHLERABFRAGE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;


signal clk  : std_logic;
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
--signal quit  : std_logic;
signal I_HN_1, I_HN_2, I_HN_3, I_C_HN_12, I_C_HN_23, I_C_HN_31, U_HN_1, U_HN_2, U_HN_3, U_ZK : sfixed (10 downto -13) := (others => '0'); -- BS 20210910
signal I_UN_1, I_UN_2, I_UN_3, I_C_UN_12, I_C_UN_23, I_C_UN_31, U_UN_1, U_UN_2, U_UN_3: sfixed (10 downto -13) := (others => '0'); -- BS 20210910
signal FE_LWL : std_logic := '1';
signal failure : std_logic_vector (10 downto 0) := (others=>'0');
--signal failure_sum : std_logic := '0';

--Grenzwerte festlegen
signal I_HN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13); -- Amplitudenwert
signal U_HN_max : sfixed (10 downto -13) := to_sfixed(400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal U_HN_min : sfixed (10 downto -13) := to_sfixed(-400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal I_C_HN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13);   -- Amplitudenwert
signal U_ZK_min : sfixed (10 downto -13) := to_sfixed(10,10,-13);  -- DC-Wert
signal U_ZK_max : sfixed (10 downto -13) := to_sfixed(60,10,-13);  -- DC-Wert
signal I_UN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13); -- Amplitudenwert
signal U_UN_min : sfixed (10 downto -13) := to_sfixed(-400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal U_UN_max : sfixed (10 downto -13) := to_sfixed(400,10,-13); -- Amplitudenwert*0.866 (Grund Faktor: 0.866 -> In symm. Dreiphasensystem ist stets eine Spannung >= 0.866*Amplitude; Unterschreiten alle Drei den Wert = Fehler)
signal I_C_UN_max : sfixed (10 downto -13) := to_sfixed(50,10,-13);   -- Amplitudenwert

--signal U_Netz_1_Betr, U_Netz_2_Betr, U_Netz_3_Betr : sfixed (10 downto -13);     -- Absolutwert
--Absolutwerte
signal I_HN_1_Betr, I_HN_2_Betr, I_Hn_3_Betr, I_C_HN_12_Betr, I_C_HN_23_Betr, I_C_HN_31_Betr, U_HN_1_Betr, U_HN_2_Betr, U_HN_3_Betr : sfixed (10 downto -13) := (others => '0');
signal I_UN_1_Betr, I_UN_2_Betr, I_UN_3_Betr, I_C_UN_12_Betr, I_C_UN_23_Betr, I_C_UN_31_Betr, U_UN_1_Betr, U_UN_2_Betr, U_UN_3_Betr : sfixed (10 downto -13) := (others => '0');

begin
--Clock
clk <= i_clk;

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
      next_state <= S_BERECHNE_BETRAEGE;
      
    when S_BERECHNE_BETRAEGE =>
      next_state <= S_FEHLERABFRAGE;
      
    when S_FEHLERABFRAGE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
            -- Netzumrichterströme HN
			I_HN_1 <= i_I_HN_1;
			I_HN_2 <= i_I_HN_2;
			I_HN_3 <= i_I_HN_3;
			--Netzspannungen HN
			U_HN_1 <= i_U_HN_1;
			U_HN_2 <= i_U_HN_2;
			U_HN_3 <= i_U_HN_3;
			--Netzfilterströme HN
			I_C_HN_12 <= i_I_C_HN_12;
			I_C_HN_23 <= i_I_C_HN_23;
			I_C_HN_31 <= i_I_C_HN_31;
			--ZK Spannung
			U_ZK <= i_U_ZK;
			-- Netzumrichterströme UN
			I_UN_1 <= i_I_UN_1;
			I_UN_2 <= i_I_UN_2;
			I_UN_3 <= i_I_UN_3;
			--Netzspannungen UN
			U_UN_1 <= i_U_UN_1;
			U_UN_2 <= i_U_UN_2;
			U_UN_3 <= i_U_UN_3;
			--Netzfilterströme UN
			I_C_UN_12 <= i_I_C_UN_12;
			I_C_UN_23 <= i_I_C_UN_23;
			I_C_UN_31 <= i_I_C_UN_31;
			--Failure from LWL (Power Converter)
			FE_LWL <= i_FE_LWL;
			
			--Maximalwerte
            I_HN_max <= i_I_HN_max;
            U_HN_max <= i_U_HN_max;
            U_HN_min <= i_U_HN_min;
            I_C_HN_max <= i_I_C_HN_max;
            U_ZK_min <= i_U_ZK_min;
            U_ZK_max <= i_U_ZK_max;
            I_UN_max <= i_I_UN_max;
            U_UN_max <= i_U_UN_max;
			U_UN_min <= i_U_UN_min;
            I_C_UN_max <= i_I_C_UN_max;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

BERECHNE_BETRAEGE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_BERECHNE_BETRAEGE =>
            if U_HN_1 > 0 then
                U_HN_1_Betr <= U_HN_1;
            else
                U_HN_1_Betr <= resize(-U_HN_1,10,-13);
            end if;
            if U_HN_2 > 0 then
                U_HN_2_Betr <= U_HN_2;
            else
                U_HN_2_Betr <= resize(-U_HN_2,10,-13);
            end if;
            if U_HN_3 > 0 then
                U_HN_3_Betr <= U_HN_3;
            else
                U_HN_3_Betr <= resize(-U_HN_3,10,-13);
            end if;
            
            if U_UN_1 > 0 then
                U_UN_1_Betr <= U_UN_1;
            else
                U_UN_1_Betr <= resize(-U_UN_1,10,-13);
            end if;
            if U_UN_2 > 0 then
                U_UN_2_Betr <= U_UN_2;
            else
                U_UN_2_Betr <= resize(-U_UN_2,10,-13);
            end if;
            if U_UN_3 > 0 then
                U_UN_3_Betr <= U_UN_3;
            else
                U_UN_3_Betr <= resize(-U_UN_3,10,-13);
            end if;
            
            if I_HN_1 > 0 then
                I_HN_1_Betr <= I_HN_1;
            else
                I_HN_1_Betr <= resize(-I_HN_1,10,-13);
            end if;
            if I_HN_2 > 0 then
                I_HN_2_Betr <= I_HN_2;
            else
                I_HN_2_Betr <= resize(-I_HN_2,10,-13);
            end if;
            if I_HN_3 > 0 then
                I_HN_3_Betr <= I_HN_3;
            else
                I_HN_3_Betr <= resize(-I_HN_3,10,-13);
            end if;
            
            if I_UN_1 > 0 then
                I_UN_1_Betr <= I_UN_1;
            else
                I_UN_1_Betr <= resize(-I_UN_1,10,-13);
            end if;
            if I_UN_2 > 0 then
                I_UN_2_Betr <= I_UN_2;
            else
                I_UN_2_Betr <= resize(-I_UN_2,10,-13);
            end if;
            if I_UN_3 > 0 then
                I_UN_3_Betr <= I_UN_3;
            else
                I_UN_3_Betr <= resize(-I_UN_3,10,-13);
            end if;
            
            if I_C_HN_12 > 0 then
                I_C_HN_12_Betr <= I_C_HN_12;
            else
                I_C_HN_12_Betr <= resize(-I_C_HN_12,10,-13);
            end if;
            if I_C_HN_23 > 0 then
                I_C_HN_23_Betr <= I_C_HN_23;
            else
                I_C_HN_23_Betr <= resize(-I_C_HN_23,10,-13);
            end if;
            if I_C_HN_31 > 0 then
                I_C_HN_31_Betr <= I_C_HN_31;
            else
                I_C_HN_31_Betr <= resize(-I_C_HN_31,10,-13);
            end if;
            
            if I_C_UN_12 > 0 then
                I_C_UN_12_Betr <= I_C_UN_12;
            else
                I_C_UN_12_Betr <= resize(-I_C_UN_12,10,-13);
            end if;
            if I_C_UN_23 > 0 then
                I_C_UN_23_Betr <= I_C_UN_23;
            else
                I_C_UN_23_Betr <= resize(-I_C_UN_23,10,-13);
            end if;
            if I_C_UN_31 > 0 then
                I_C_UN_31_Betr <= I_C_UN_31;
            else
                I_C_UN_31_Betr <= resize(-I_C_UN_31,10,-13);
            end if;
            
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

FEHLERABFRAGE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FEHLERABFRAGE =>
            --Hilfsnetzspannungsbetrag auf Unterschreitung prüfen
            if U_HN_1_Betr < U_HN_min and U_HN_2_Betr < U_HN_min and U_HN_3_Betr < U_HN_min then
                failure(0) <= '1';
            else 
                failure(0) <= '0';
            end if;
            
            -- Hilfsnetzspannung zu groß
            if U_HN_1_Betr > U_HN_max or U_HN_2_Betr > U_HN_max or U_HN_3_Betr > U_HN_max then
                failure(1) <= '1';
            else 
                failure(1) <= '0';
            end if;
            -- Überstrom Umrichter Hilfsnetzseite
            if I_HN_1_Betr > I_HN_max or I_HN_2_Betr > I_HN_max or I_HN_3_Betr > I_HN_max then
                failure(2) <= '1';
            else 
                failure(2) <= '0';
            end if;
            -- Überstrom Filter Hilfsnetzseite
            if I_C_HN_12_Betr > I_C_HN_max or I_C_HN_23_Betr > I_C_HN_max or I_C_HN_31_Betr > I_C_HN_max then
                failure(3) <= '1';
            else 
                failure(3) <= '0';
            end if;
            -- ZK Spannung zu niedrig
            if U_ZK < U_ZK_min then
                failure(4) <= '1';
            else 
                failure(4) <= '0';
            end if;
            -- ZK Spannung zu hoch
            if U_ZK > U_ZK_max then
                failure(5) <= '1';
            else 
                failure(5) <= '0';
            end if;
            --Untersuchungsnetzspannungsbetrag auf Unterschreitung prüfen
            if U_UN_1_Betr < U_UN_min and U_UN_2_Betr < U_UN_min and U_UN_3_Betr < U_UN_min then
                failure(6) <= '1';
            else 
                failure(6) <= '0';
            end if;
            -- Untersuchungsnetzspannung zu hoch
            if U_UN_1_Betr > U_UN_max or U_UN_2_Betr > U_UN_max or U_UN_3_Betr > U_UN_max then
                failure(7) <= '1';
            else 
                failure(7) <= '0';
            end if;
            -- Überstrom Umrichter Untersuchungsnetzseite
            if I_UN_1_Betr > I_UN_max or I_UN_2_Betr > I_UN_max or I_UN_3_Betr > I_UN_max then
                failure(8) <= '1';
            else 
                failure(8) <= '0';
            end if;
            -- Überstrom Filter Untersuchungsnetzseite
            if I_C_UN_12_Betr > I_C_UN_max or I_C_UN_23_Betr > I_C_UN_max or I_C_UN_31_Betr > I_C_UN_max then
                failure(9) <= '1';
            else 
                failure(9) <= '0';
            end if;
            -- Failure from LWL
            if (FE_LWL = '0') then
                failure(10) <= '1';
            else
                failure(10) <= '0';
            end if;
            --failure(10) <= '0';
            
            
            -- Fehler Watchdog FPGA -> Failure(11) Extern
            -- PLL nicht eingerastet HN (Bisher nicht implementiert) -> Failure(12) Extern
            -- PLL nicht eingerastet UN (Bisher nicht implementiert) -> Failure(13) Extern
            
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;


ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;


o_failure <= failure;
o_Fertig <= r_Fertig;

end Behavioral;
