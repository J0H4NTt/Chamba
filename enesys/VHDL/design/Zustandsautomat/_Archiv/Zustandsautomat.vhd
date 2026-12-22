----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 24.09.2021 15:10:48
-- Design Name: 
-- Module Name: state_machine - Behavioral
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

entity Zustandsautomat is
Port (
    i_clk   : in std_logic;
    --Weitere Eingaben
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
    --Uebergaenge von ZK_VORLADEN
	i_ZK_VORLADEN_zu_ZUSCHALTEN_UN : in std_logic;
	--Uebergaenge von ZUSCHALTEN_UN
	i_ZUSCHALTEN_UN_zu_ZK_VORLADEN : in std_logic;
	i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : in std_logic;
	--Uebergaenge von WARTE_FREIGABE
	i_WARTE_FREIGABE_zu_ZK_VORLADEN : in std_logic;
	i_WARTE_FREIGABE_zu_BETRIEB_UN : in std_logic;
	i_WARTE_FREIGABE_zu_FEHLER : in std_logic;
	--Uebergaenge von BETRIEB_UN
	i_BETRIEB_UN_zu_WARTE_FREIGABE : in std_logic;
	i_BETRIEB_UN_zu_FEHLER : in std_logic;
	i_BETRIEB_UN_zu_BETRIEB_HN : in std_logic;
	--Uebergaenge von BETRIEB_HN
	i_BETRIEB_HN_zu_WARTE_FREIGABE : in std_logic;
	i_BETRIEB_HN_zu_FEHLER : in std_logic;
	i_BETRIEB_HN_zu_BETRIEB_UN : in std_logic;
	--Uebergaenge von FEHLER
	i_FEHLER_zu_ZK_VORLADEN : in std_logic;
	i_FEHLER_zu_WARTE_FREIGABE : in std_logic;
	-- Startsignal
	i_Start : in std_logic;
    
    --Ausgaben
    o_state : out std_logic_vector (2 downto 0);
    o_freig_FPGA : out std_logic;
    o_freig_Reg_UN : out std_logic;
    o_freig_Reg_HN : out std_logic;
    o_quit : out std_logic;
    o_reset_PLL : out std_logic;
    -- Fertigsignal
	o_Fertig : out std_logic
);
end Zustandsautomat;

architecture Behavioral of Zustandsautomat is

-- Zustandsautomat

type state_type is (S_WARTE_START,
                     S_ZK_VORLADEN,
                     S_ZUSCHALTEN_UN_MANUELL,
                     S_ZUSCHALTEN_UN_MANUELL_ABFR_2,
                     S_WARTE_AUF_FREIGABE,
                     S_WARTE_AUF_FREIGABE_ABFR_2,
                     S_WARTE_AUF_FREIGABE_ABFR_3,
                     S_SICHERER_BETRIEB_UN,
                     S_SICHERER_BETRIEB_UN_ABFR_2,
                     S_SICHERER_BETRIEB_UN_ABFR_3,
                     S_SICHERER_BETRIEB_HN,
                     S_SICHERER_BETRIEB_HN_ABFR_2,
                     S_SICHERER_BETRIEB_HN_ABFR_3,
                     S_FEHLER,
                     S_FEHLER_ABFR_2,
                     S_WARTE,
                     S_FERTIG);
--Zustand der volle Ablaufzustaende nutzt
signal r_ablauf, r_next_ablauf : state_type := S_WARTE_START;
--Zustandsspeicher der nur die Zustaende nutzt
signal r_state, r_next_state : state_type := S_ZK_VORLADEN;

--type state_type is ( S_ZK_VORLADEN,
--                     S_ZUSCHALTEN_UN_MANUELL,
--                     S_WARTE_AUF_FREIGABE, -- Puffer
--                     S_SICHERER_BETRIEB_UN,
--                     S_SICHERER_BETRIEB_HN,
--                     S_FEHLER 
--                    );
--signal r_state, r_next_state : state_type   := S_ZK_VORLADEN;

--Startsignal
signal r_Start : std_logic := '0';

-- Eingaben
signal r_failure_sum : std_logic;
signal r_no_failure_uC : std_logic;
signal r_freig_OPAL_Zusch_HN  : std_logic;
signal r_freig_OPAL_UN : std_logic;
signal r_freig_OPAL_HN : std_logic;
signal r_quit_OPAL : std_logic;
signal r_reset_PLL_OPAL : std_logic;
signal r_U_ZK : sfixed (10 downto -13);
signal r_U_ZK_min_Zusch : sfixed (10 downto -13);

--Berechnete Grenzwerte fuer ZK-Spannung
signal r_U_ZK_min_ZK_Vorl : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Minimale ZK-Spannung zum Rückgang in ZK-Vorladen
signal r_U_ZK_min_UN_geschaltet : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- ZK-Spannung wo detektiert wird, dass HN zugeschaltet ist

--Abfragen Zustandswechsel Zwischenergebnisse
signal r_ZEG_ZK_VORLADEN_zu_ZUSCHALTEN_HN : std_logic := '0';
signal r_ZEG_WARTE_FREIGABE_zu_SICH_BETRIEB_UN : std_logic := '0';
signal r_ZEG_zu_FEHLER : std_logic := '0';
signal r_ZEG_FEHLER_zu_ZK_VORLADEN : std_logic := '0';
signal r_ZEG_FEHLER_zu_WARTE_FREIGABE : std_logic := '0';

begin

SYNC_PROZESS : process (i_clk)
begin
	if rising_edge(i_clk) then
		r_Start	<= i_Start; -- Start-Signal weiterleiten
		r_state	<= r_next_state; -- naechsten Zustand setzen
		r_ablauf <= r_next_ablauf; -- naechsten Zustand setzen
	end if;
end process;


NEXT_STATE_DECODE : process(r_ablauf, r_Start, r_state) -- Ablauf steuern
begin
	case (r_ablauf) is
		when S_WARTE_START => -- wenn auf Start wartend
			if r_Start = '1' then -- wenn Start-Signal kommt
				r_next_ablauf <= r_state;
			else
				r_next_ablauf <= S_WARTE_START; -- sonst in S_WARTE_START bleiben
			end if;
		
		when S_ZK_VORLADEN =>
		  if i_ZK_VORLADEN_zu_ZUSCHALTEN_UN = '1' then
		      r_next_state <= S_ZUSCHALTEN_UN_MANUELL;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_ZK_VORLADEN;
		      r_next_ablauf <= S_WARTE;
		  end if;
		  
		
        when S_ZUSCHALTEN_UN_MANUELL =>
          if i_ZUSCHALTEN_UN_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_VORLADEN;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_ZUSCHALTEN_UN_MANUELL_ABFR_2;
		  end if;
		  
		  
		when S_ZUSCHALTEN_UN_MANUELL_ABFR_2 =>
		  if i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_ZUSCHALTEN_UN_MANUELL;
		      r_next_ablauf <= S_WARTE;
		  end if;
		  
        
        when S_WARTE_AUF_FREIGABE =>
          if i_WARTE_FREIGABE_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_VORLADEN;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_WARTE_AUF_FREIGABE_ABFR_2;
		  end if;
		  
		  
		when S_WARTE_AUF_FREIGABE_ABFR_2 =>
		  if i_WARTE_FREIGABE_zu_BETRIEB_UN = '1' then
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_WARTE_AUF_FREIGABE_ABFR_3;
		  end if;
		
		when S_WARTE_AUF_FREIGABE_ABFR_3 =>
		  if i_WARTE_FREIGABE_zu_FEHLER = '1' then
		      r_next_state <= S_FEHLER;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		      r_next_ablauf <= S_WARTE;
		  end if;
		  
        
        when S_SICHERER_BETRIEB_UN =>
          if i_BETRIEB_UN_zu_WARTE_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		      r_next_ablauf <= S_SICHERER_BETRIEB_UN_ABFR_2;
		  end if;
		  
		when S_SICHERER_BETRIEB_UN_ABFR_2 =>
		  if i_BETRIEB_UN_zu_FEHLER = '1' then
		      r_next_state <= S_FEHLER;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_SICHERER_BETRIEB_UN_ABFR_3;
		  end if;
		
		when S_SICHERER_BETRIEB_UN_ABFR_3 =>
		  if i_BETRIEB_UN_zu_BETRIEB_HN = '1' then
		      r_next_state <= S_SICHERER_BETRIEB_HN;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		      r_next_ablauf <= S_WARTE;
		  end if;

        
        when S_SICHERER_BETRIEB_HN =>
          if i_BETRIEB_HN_zu_WARTE_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_SICHERER_BETRIEB_HN_ABFR_2;
		  end if;
		  
		  
		when S_SICHERER_BETRIEB_HN_ABFR_2 =>
		  if i_BETRIEB_HN_zu_FEHLER = '1' then
		      r_next_state <= S_FEHLER;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_SICHERER_BETRIEB_HN_ABFR_3;
		  end if;
		
		when S_SICHERER_BETRIEB_HN_ABFR_3 =>
		  if i_BETRIEB_HN_zu_BETRIEB_UN = '1' then
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_SICHERER_BETRIEB_HN;
		      r_next_ablauf <= S_WARTE;
		  end if;
		  
        
        when S_FEHLER =>
          if i_FEHLER_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_VORLADEN;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_ablauf <= S_FEHLER_ABFR_2;
		  end if;
		  
		
		when S_FEHLER_ABFR_2 =>
		  if i_FEHLER_zu_WARTE_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		      r_next_ablauf <= S_WARTE;
		  else
		      r_next_state <= S_FEHLER;
		      r_next_ablauf <= S_WARTE;
		  end if;
		
	    when S_WARTE =>
	       r_next_ablauf <= S_FERTIG;

		when S_FERTIG =>
			if r_Start = '0' then -- wenn Start-Signal mittlerweile auf 0 ist => S_WARTE_START
				r_next_ablauf	<= S_WARTE_START; 
			else
				r_next_ablauf	<= S_FERTIG; -- wenn Start-Signal noch HIGH ist => in S_FERTIG bleiben
			end if;
		
	end case;
end process;

Aktionen_Zustand : process(i_clk)
begin
if rising_edge(i_clk) then
	case (r_state) is
		when S_ZK_VORLADEN =>
        --outputs
        o_freig_FPGA <= '0'; 
        o_freig_Reg_UN <= '0';
        o_freig_Reg_HN  <= '0';
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "000";
				
		when S_ZUSCHALTEN_UN_MANUELL =>
        --outputs
        o_freig_FPGA <= '0'; 
        o_freig_Reg_UN <= '0';
        o_freig_Reg_HN  <= '0';
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "001";
		
		when S_WARTE_AUF_FREIGABE =>
		--outputs
        o_freig_FPGA <= '0'; 
        o_freig_Reg_UN <= '0';
        o_freig_Reg_HN  <= '0';
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "010";
	
		when S_SICHERER_BETRIEB_UN =>
		--outputs
        o_freig_FPGA <= '1'; 
        o_freig_Reg_UN <= '1';
        o_freig_Reg_HN  <= '0';
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "011";

		when S_SICHERER_BETRIEB_HN =>	
		--outputs
        o_freig_FPGA <= '1'; 
        o_freig_Reg_UN <= '1';
        o_freig_Reg_HN  <= '1';
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "100";
		
		when S_FEHLER =>
		--outputs
        o_freig_FPGA <= '0'; 
        o_freig_Reg_UN <= '0';
        o_freig_Reg_HN  <= '0';
        o_quit <= i_quit_OPAL;
        o_reset_PLL <= i_reset_PLL_OPAL;
        --Ausgabe Zustand
        o_state <= "101";
			
		when others =>
		--Andere Zustaend sollten nicht auftreten
		
	end case;
end if;
end process;

Aktionen_Ablauf : process(i_clk)
begin
if rising_edge(i_clk) then
	case (r_ablauf) is
		when S_FERTIG =>
			o_Fertig <= '1';
			
		when others =>
			o_Fertig <= '0';
		
	end case;
end if;
end process;


end Behavioral;
