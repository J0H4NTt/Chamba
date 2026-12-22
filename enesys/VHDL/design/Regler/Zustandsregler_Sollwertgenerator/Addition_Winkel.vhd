----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.08.2025 14:25:29
-- Design Name: 
-- Module Name: Sollwertgenerator_main - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Addiert den Phasenwinkel der Spannung theta und die Phasenverschiebung pi/2 
-- um die DGl für den Strom in die Condensatoren zu lösen. Für die Weiterverarbeitung mit den CORDIC 
-- Blöcken (Rücktranformation in den Kartesischen ) musss der Winkel zwischen - pi und pi liegen,
-- diese Begrenzung wird im anschluss durchgeführt.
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

entity Addition_Winkel is
    Port (  --Steuersignale
            i_CLK           : in std_logic; 
            i_start         : in std_logic; 
            i_Reset         : in std_logic;
            o_fertig        : out std_logic; 
            
            --Daten in
			i_winkel_1 		: in sfixed (2 downto -21);
            i_winkel_2		: in sfixed (2 downto -21);
            
            --Daten out
            o_theta_Un_Rot  : out sfixed (2 downto -21)
         );
end Addition_Winkel;

architecture Behavioral of Addition_Winkel is

-- ################################################################################################
-- component declaration







-- ##################################################################################################################################
-- signal declaration
signal r_Start  : std_logic := '0';
signal r_Fertig : std_logic := '0';
signal r_Eingabe_Start : STD_LOGIC := '0';
signal r_begrenze_nach_oben : std_logic := '0';
signal r_begrenze_nach_unten :std_logic := '0';



constant pi_halbeconst      : sfixed (2 downto -21) :=to_sfixed(1.570796327,2,-21);
constant zwei_pi            : sfixed (3 downto -21) := to_sfixed(6.283185307,3,-21);
constant pi_vergleich       : sfixed (3 downto -21) := to_sfixed(3.141592654,3,-21);
constant pi_vergleich_neg   : sfixed (3 downto -21) := to_sfixed(-3.141592654,3,-21);

signal r_winkel_1 			: sfixed (2 downto -21);
signal r_winkel_2 			: sfixed (2 downto -21);
signal r_pi_nach_addition   : sfixed (3 downto -21);
signal r_theta_un           : sfixed (2 downto -21);
signal r_theta_nach_unten_kor   : sfixed (2 downto -21);
signal r_theta_nach_oben_kor    : sfixed (2 downto -21);
signal r_theta_fertig       : sfixed (2 downto -21);

type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_ADDITION,
                     S_WARTE_ADDITION,
                     S_UEBERPRUEFE_OB_IN_GRENZEN,
                     S_AUSWAHL_WEITERE_BERECHNUNGEN,
                     S_MINUS_ZWEI_PI,
                     S_PLUS_ZWEI_PI,
                     S_WARTE_ADD_SUB_BEGRENZUNG,
                     S_SPEICHERE_AUSGABE,
                     S_SPEICHERE_AUSGABE_IN_RANGE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;
begin
-- ################################################################################################
-- component instantiation



-- ################################################################################################
-- Prozesse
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


NEXT_STATE_DECODE : process(state,r_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        next_state <= S_STARTE_ADDITION;
      
   when S_STARTE_ADDITION =>
        next_state <= S_WARTE_ADDITION;
      
    when S_WARTE_ADDITION =>
        next_state <= S_UEBERPRUEFE_OB_IN_GRENZEN;
    
    when S_UEBERPRUEFE_OB_IN_GRENZEN =>
        next_state <= S_AUSWAHL_WEITERE_BERECHNUNGEN;
        
    when S_AUSWAHL_WEITERE_BERECHNUNGEN =>
      if (r_begrenze_nach_oben = '1') then -- minus 2 pi
        next_state <= S_MINUS_ZWEI_PI;
      elsif (r_begrenze_nach_unten = '1') then--Begrenzung q-Anteil moeglich, q-Anteil Null
        next_state <= S_PLUS_ZWEI_PI;
      else 
        next_state <= S_SPEICHERE_AUSGABE_IN_RANGE;
      end if;
    
    when S_SPEICHERE_AUSGABE_IN_RANGE =>
        next_state <= S_FERTIG; 
    
    when S_MINUS_ZWEI_PI =>
        next_state <= S_WARTE_ADD_SUB_BEGRENZUNG;

    when S_PLUS_ZWEI_PI =>
      next_state <= S_WARTE_ADD_SUB_BEGRENZUNG;
      
    when S_WARTE_ADD_SUB_BEGRENZUNG =>
      next_state <= S_SPEICHERE_AUSGABE;
      
    when S_SPEICHERE_AUSGABE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when others =>
    --Do nothing  
     
  end case;
end process;



BRECHNE_Winkel_und_Begrennze_pi : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
    
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
			r_winkel_1 <= i_winkel_1;
			r_winkel_2 <= i_winkel_2;
     when S_STARTE_ADDITION =>
            r_pi_nach_addition <= resize(r_winkel_1 + r_winkel_2,3,-21);
        
      when S_UEBERPRUEFE_OB_IN_GRENZEN =>
        if (r_pi_nach_addition > pi_vergleich) then -- Muss innerhalb von - pi bis pi liegen
            r_begrenze_nach_oben <= '1';
            r_begrenze_nach_unten <= '0';
        elsif (r_pi_nach_addition < pi_vergleich_neg) then
            r_begrenze_nach_unten <= '1';
            r_begrenze_nach_oben <= '0';
        else
            r_begrenze_nach_unten <= '0';
            r_begrenze_nach_oben <= '0';
        end if;
        
      when S_MINUS_ZWEI_PI =>
        r_theta_nach_unten_kor <= resize(r_pi_nach_addition - zwei_pi,2,-21);
      
      when S_PLUS_ZWEI_PI =>
        r_theta_nach_unten_kor <= resize(r_pi_nach_addition + zwei_pi,2,-21);
        
      when S_SPEICHERE_AUSGABE =>
        r_theta_fertig <= r_theta_nach_unten_kor;
      
      when S_SPEICHERE_AUSGABE_IN_RANGE =>
        r_theta_fertig <= resize (r_pi_nach_addition,2,-21);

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
-- ################################################################################################
--# combinational assignments
o_fertig <= r_Fertig;
o_theta_Un_Rot <= r_theta_fertig;
end Behavioral;
