----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer 
-- 
-- Create Date: 06.05.2026 10:50:03
-- Design Name: 
-- Module Name: Vorverarb_DFIG_2L - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: Berechnung der Uebergaenge der Zustaende des Systems 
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

entity Vorverarb_ESR is
Port ( 
    -- 
	i_clk					: in STD_LOGIC; 
	i_Start                 : in STD_LOGIC; 
    -- Fehlereingabe 
	i_Failure_sum 			: in STD_LOGIC; 
	i_no_failure_uC			: in STD_LOGIC; 
	-- Freigaben Opal	
	i_Freig_Opal			: in STD_LOGIC; 
	i_Freig_Vorladen        : in STD_LOGIC; 
	-- Messsignale 
	i_U_ZK_ges				: in sfixed (10 downto -13);
	i_U_ZK_min_zuschalten	: in sfixed (10 downto -13);
	o_Fertig                : out STD_LOGIC; 
	
	-- Ausgaenge 
	o_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN : out STD_LOGIC; 
	o_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN : out STD_LOGIC; 
    -- Uebergaenge zu ZK-Laden 
    o_ZK_VORLADEN_zu_ZUSCHALTEN_UN : out STD_LOGIC;  
    o_ZUSCHALTEN_UN_zu_ZK_VORLADEN : out STD_LOGIC; 
    -- Uebergaenge von Warte Freigabe 
    o_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : out STD_LOGIC; 
    o_WARTE_FREIGABE_zu_ZK_VORLADEN : out STD_LOGIC; 
    o_WARTE_FREIGABE_zu_BETRIEB_UN : out std_logic;
    -- Uebergaenge von Sicherer Betrieb 
    o_BETRIEB_UN_zu_WARTE_FREIGABE : out STD_LOGIC; 
    --Fehleruebergaenge
    o_WARTE_FREIGABE_zu_FEHLER : out STD_LOGIC; 
    o_BETRIEB_UN_zu_FEHLER : out STD_LOGIC; 
    
    o_FEHLER_zu_ZK_VORLADEN : out STD_LOGIC; 
    o_FEHLER_zu_WARTE_FREIGABE : out STD_LOGIC; 
    
    o_ZK_Vorgeladen             : out STD_LOGIC   
    
    
);
end Vorverarb_ESR;

architecture Behavioral of Vorverarb_ESR is
-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_SPEICHERUNG_EINGAENGE,
					 S_BRECHNE_SPANNUNGSGRENZWERTE,
					 S_VERHINDERE_NEG_SPANNUNG,
                     S_BERECHNE_UEBERGAENGE_ZEG,
					 S_BERECHNE_UEBERGAENGE, 
					 S_FERTIG 
                    );
signal r_state, r_next_state : state_type   := S_WARTE_START;

--Startsignal
signal r_Start : std_logic := '0';
signal r_Fertig : std_logic := '0'; 

-- Eingaben
signal r_failure_sum : std_logic;
signal r_no_failure_uC : std_logic;
signal r_freig_OPAL : std_logic;
-- Messsignale 
signal r_U_ZK : sfixed (10 downto -13);
signal r_U_ZK_min_Zusch : sfixed (10 downto -13);
--Berechnete Grenzwerte fuer ZK-Spannung
signal r_U_ZK_min_ZK_Vorl : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Minimale ZK-Spannung zum Rückgang in ZK-Vorladen
signal r_U_ZK_min_UN_geschaltet : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- ZK-Spannung wo detektiert wird, dass HN zugeschaltet ist

--Betrag der ZK-Spannung
signal r_U_ZK_Betr : sfixed (10 downto -13);

--Abfragen Zustandswechsel Zwischenergebnisse
signal r_ZEG_ZK_VORLADEN_zu_ZUSCHALTEN_UN : std_logic := '0';
signal r_ZEG_WARTE_FREIGABE_zu_SICH_BETRIEB : std_logic := '0';
signal r_ZEG_zu_FEHLER : std_logic := '0';
signal r_ZEG_FEHLER_zu_ZK_VORLADEN : std_logic := '0';
signal r_ZEG_FEHLER_zu_WARTE_FREIGABE : std_logic := '0';

begin

SYNC_PROZESS : process (i_clk)
begin
	if rising_edge(i_clk) then
		r_state	<= r_next_state; -- naechsten Zustand setzen
		r_Start	<= i_Start; -- Start-Signal weiterleiten
		o_Fertig <= r_Fertig; 
	end if;
end process;

NEXT_STATE_DECODE : process(r_state, r_Start) -- Ablauf steuern
begin
	case (r_state) is
		when S_WARTE_START => -- wenn auf Start wartend
			if r_Start = '1' then -- wenn Start-Signal kommt
				r_next_state <= S_SPEICHERUNG_EINGAENGE;
			else
				r_next_state <= S_WARTE_START; -- sonst in S_WARTE_START bleiben
			end if;
			
		when S_SPEICHERUNG_EINGAENGE => 
			r_next_state <= S_BRECHNE_SPANNUNGSGRENZWERTE;
			
		when S_BRECHNE_SPANNUNGSGRENZWERTE => 
			r_next_state <= S_VERHINDERE_NEG_SPANNUNG;
			
	    when S_VERHINDERE_NEG_SPANNUNG =>
	        r_next_state <= S_BERECHNE_UEBERGAENGE_ZEG;
			
		when S_BERECHNE_UEBERGAENGE_ZEG => 
			r_next_state <= S_BERECHNE_UEBERGAENGE;
			
		when S_BERECHNE_UEBERGAENGE => 
			r_next_state <= S_FERTIG;

		when S_FERTIG =>
			if r_Start = '0' then -- wenn Start-Signal mittlerweile auf 0 ist => S_WARTE_START
				r_next_state	<= S_WARTE_START; 
			else
				r_next_state	<= S_FERTIG; -- wenn Start-Signal noch HIGH ist => in S_FERTIG bleiben
			end if;
		
	end case;
end process;

Aktionen : process(i_clk)
begin
if rising_edge(i_clk) then
	case (r_state) is
		when S_SPEICHERUNG_EINGAENGE =>
			r_failure_sum <= i_failure_sum;
			r_no_failure_uC <= i_no_failure_uC;
			r_freig_OPAL <= i_freig_OPAL;
			--r_quit_OPAL <= i_quit_OPAL;
			--r_reset_PLL_OPAL <= i_reset_PLL_OPAL;
			r_U_ZK <= i_U_ZK_ges;
			r_U_ZK_min_Zusch <= i_U_ZK_min_zuschalten;
				
		when S_BRECHNE_SPANNUNGSGRENZWERTE =>
			r_U_ZK_min_ZK_Vorl <= resize(r_U_ZK_min_Zusch - to_sfixed(50,10,-13), r_U_ZK_min_ZK_Vorl);               -- Spannungsband wann zurück zu ZK-Vorladen gesprungen wird 
			r_U_ZK_min_UN_geschaltet <= resize(r_U_ZK_min_Zusch + to_sfixed(50,10,-13), r_U_ZK_min_UN_geschaltet);   -- Spannung steigt an, wenn der Schütz schließt 
		
		when S_VERHINDERE_NEG_SPANNUNG =>
		    if r_U_ZK > 0 then
                r_U_ZK_Betr <= r_U_ZK;
            else
                r_U_ZK_Betr <= to_sfixed(0, r_U_ZK_Betr);
            end if;
		
		when S_BERECHNE_UEBERGAENGE_ZEG =>
		    r_ZEG_ZK_VORLADEN_zu_ZUSCHALTEN_UN <= not r_freig_OPAL; 
			r_ZEG_WARTE_FREIGABE_zu_SICH_BETRIEB <= r_freig_OPAL and (not r_failure_sum);
			r_ZEG_zu_FEHLER <= r_failure_sum or (not r_no_failure_uC);
			r_ZEG_FEHLER_zu_ZK_VORLADEN <= not r_freig_OPAL; --and i_no_failure_uC;
			r_ZEG_FEHLER_zu_WARTE_FREIGABE <= (not r_failure_sum) and (not r_freig_OPAL) and r_no_failure_uC;
			
		when S_BERECHNE_UEBERGAENGE =>
		    -- Uebergaenge von WARTE_VORLADEN
		    if i_Freig_Vorladen = '1' then 
		          o_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN <= '1'; 
		          o_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN <= '0'; 
		    elsif i_Freig_Vorladen = '0' then 
                  o_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN <= '0'; 
		          o_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN <= '1'; 
		    end if;   
		    
			--Uebergaenge von ZK_VORLADEN
			if ((r_U_ZK_Betr > r_U_ZK_min_Zusch) and (r_ZEG_ZK_VORLADEN_zu_ZUSCHALTEN_UN = '1')) then
                o_ZK_VORLADEN_zu_ZUSCHALTEN_UN <= '1';
			else
				o_ZK_VORLADEN_zu_ZUSCHALTEN_UN <= '0';
            end if;
			
			--Uebergaenge von ZUSCHALTEN_UN
			if (r_U_ZK_Betr < r_U_ZK_min_ZK_Vorl) then
				o_ZUSCHALTEN_UN_zu_ZK_VORLADEN <= '1';
			else
                o_ZUSCHALTEN_UN_zu_ZK_VORLADEN <= '0';
            end if;
			
            if (r_U_ZK_Betr > r_U_ZK_min_UN_geschaltet) then
				o_ZUSCHALTEN_UN_zu_WARTE_FREIGABE <= '1';
			else
				o_ZUSCHALTEN_UN_zu_WARTE_FREIGABE <= '0';
            end if;
			
			--Uebergaenge von WARTE_FREIGABE
			if (r_U_ZK_Betr < r_U_ZK_min_ZK_Vorl) then
				o_WARTE_FREIGABE_zu_ZK_VORLADEN <= '1';
			else
				o_WARTE_FREIGABE_zu_ZK_VORLADEN <= '0';
			end if;
			
		    --Uebergaenge von BETRIEB_UN
            o_WARTE_FREIGABE_zu_BETRIEB_UN <= r_ZEG_WARTE_FREIGABE_zu_SICH_BETRIEB;

			if r_freig_OPAL = '0' then
				o_BETRIEB_UN_zu_WARTE_FREIGABE <= '1';
			else
				o_BETRIEB_UN_zu_WARTE_FREIGABE <= '0';
			end if;
			
					
			o_WARTE_FREIGABE_zu_FEHLER <= r_ZEG_zu_FEHLER;
						
			o_BETRIEB_UN_zu_FEHLER <= r_ZEG_zu_FEHLER;
			
			--Uebergaenge von FEHLER
			if ((r_U_ZK_Betr < r_U_ZK_min_ZK_Vorl) and (r_ZEG_FEHLER_zu_ZK_VORLADEN = '1')) then
				o_FEHLER_zu_ZK_VORLADEN <= '1';
			else
				o_FEHLER_zu_ZK_VORLADEN <= '0';
			end if;
			
			o_FEHLER_zu_WARTE_FREIGABE <= r_ZEG_FEHLER_zu_WARTE_FREIGABE;
			
			-- Ausgabe ZK-Vorgeladen  
			
		when S_FERTIG =>  r_Fertig <= '1'; 	
		     
        when others => r_Fertig <= '0'; 

			     -- do nothing 
	
		
	end case;
end if;
end process;



end Behavioral;
