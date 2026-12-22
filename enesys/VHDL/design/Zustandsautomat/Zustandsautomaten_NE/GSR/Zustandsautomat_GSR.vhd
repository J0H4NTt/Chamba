----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer 
-- 
-- Create Date: 06.05.2026 12:00:22
-- Design Name: 
-- Module Name: Zustandsautomat_DFIG_2L - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: Zustandsautomat fuer die Regelung einer Zwischenkreisspannung auf einem FPGA 
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsautomat_GSR is
Port ( 
        i_clk   : in std_logic;
        --Weitere Eingaben
        i_quit_OPAL : in std_logic;
        i_reset_PLL_OPAL : in std_logic;
        -- Eingaenge 
        -- Uebergaenge zu ZK-Laden 
        i_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN : in std_logic; 
        -- Uebergaenge zu Warte_Freigabe 
        i_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE : in std_logic; 
        i_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE : in std_logic; 
        -- Uebergaenge zu Sicherer Betrieb UN 
        i_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN : in std_logic; 
        i_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN : in std_logic; 
        i_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN : in std_logic; 
        -- Uebergaenge zu K4-Zuschalten 
        i_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN : in std_logic;
        -- Uebergeange zu K4-Zugeschaltet 
        i_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET : in std_logic;  
        -- Fehleruebergaenge
        i_K4_ZUGESCHALTET_zu_FEHLER : in std_logic; 
        i_K4_ZUSCHALTEN_zu_FEHLER : in std_logic;
        i_SICHERER_BETRIEB_UN_zu_FEHLER : in std_logic;  
        i_WARTE_AUF_FREIGABE_zu_FEHLER : in std_logic; 
        -- FehlerRueckgaenge
        i_FEHLER_zu_ZK_VORLADEN : in std_logic; 
        i_FEHLER_zu_WARTE_FREIGABE : in std_logic; 
        -- Ausgaben 
        o_state 				: out std_logic_vector (2 downto 0); 
        o_Reglerfreigabe_FPGA   : out STD_LOGIC; 
        o_Quit 					: out STD_LOGIC; 
        o_Reset_PLL				: out STD_LOGIC 

);
end Zustandsautomat_GSR;

architecture Behavioral of Zustandsautomat_GSR is
-- Zustandsautomat
type state_type is ( S_ZK_WARTE_VORLADEN,
                     S_WARTE_AUF_FREIGABE,
                     S_SICHERER_BETRIEB_UN,
                     S_K4_ZUSCHALTEN, 
                     S_K4_ZUGESCHALTET, 
                     S_FEHLER
                    );
--Zustandsspeicher der nur die Zustaende nutzt                  
signal r_state, r_next_state : state_type   := S_ZK_WARTE_VORLADEN;


begin

SYNC_PROZESS : process (i_clk)
begin
	if rising_edge(i_clk) then
		r_state	<= r_next_state; -- naechsten Zustand setzen
	end if;
end process;

NEXT_STATE_DECODE : process(i_clk) -- Ablauf steuern
begin
	case (r_state) is	
	    when S_ZK_WARTE_VORLADEN => 
	       if i_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE = '1' then 
	           r_next_state <= S_WARTE_AUF_FREIGABE; 
	       else 
        	   r_next_state <= S_ZK_WARTE_VORLADEN; 
           end if;
             
		when S_WARTE_AUF_FREIGABE =>
		  if i_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN = '1' then
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		  elsif i_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN = '1' then 
		      r_next_state <= S_ZK_WARTE_VORLADEN;
          elsif i_WARTE_AUF_FREIGABE_zu_FEHLER = '1' then 
		      r_next_state <= S_FEHLER;
		  else 
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		  end if;
		  
        when S_SICHERER_BETRIEB_UN =>
          if i_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN = '1' then
		      r_next_state <= S_K4_ZUSCHALTEN;
		  elsif i_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		  elsif i_SICHERER_BETRIEB_UN_zu_FEHLER = '1' then 
		      r_next_state <= S_FEHLER;
          else 
              r_next_state <= S_SICHERER_BETRIEB_UN;
		  end if;
		  
        when S_K4_ZUSCHALTEN =>
          if i_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET = '1' then
		      r_next_state <= S_K4_ZUGESCHALTET;
		  elsif i_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN = '1' then
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		  elsif i_K4_ZUSCHALTEN_zu_FEHLER = '1' then 
		      r_next_state <= S_FEHLER; 
		  else
		      r_next_state <= S_K4_ZUSCHALTEN;
		  end if;
		   
        when S_K4_ZUGESCHALTET =>
          if i_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN = '1' then
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		  elsif i_K4_ZUGESCHALTET_zu_FEHLER = '1' then
		      r_next_state <= S_FEHLER;
		  else
		      r_next_state <= S_K4_ZUGESCHALTET;
		  end if;
     
        when S_FEHLER =>
          if i_FEHLER_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_WARTE_VORLADEN;
		  elsif i_FEHLER_zu_WARTE_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		  else
		      r_next_state <= S_FEHLER;
		  end if;
		
	end case;
end process;

Aktionen_Zustand : process(i_clk)
begin
if rising_edge(i_clk) then
	case (r_state) is
	    when S_ZK_WARTE_VORLADEN => 
	    
	    o_Reglerfreigabe_FPGA <= '0'; 
        o_quit <= '0';
        o_reset_PLL <= i_reset_PLL_OPAL; -- In diesem Zustand darf die PLL zurückgesetzt werden
        --Ausgabe Zustand
        o_state <= "000";
		
		when S_WARTE_AUF_FREIGABE =>
		--outputs
        o_Reglerfreigabe_FPGA <= '0'; 
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "001";
	
		when S_SICHERER_BETRIEB_UN =>	
		--outputs
        o_Reglerfreigabe_FPGA <= '1'; 
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "010";
        
        when S_K4_ZUSCHALTEN =>	
		--outputs
        o_Reglerfreigabe_FPGA <= '1'; 
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "011";
    
        when S_K4_ZUGESCHALTET =>	
		--outputs
        o_Reglerfreigabe_FPGA <= '1'; 
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "100";
		
		when S_FEHLER =>
		--outputs
        o_Reglerfreigabe_FPGA <= '0'; 
        o_quit <= i_quit_OPAL;
        o_reset_PLL <= i_reset_PLL_OPAL;
        --Ausgabe Zustand
        o_state <= "111";
			
		when others =>
		--Andere Zustaend sollten nicht auftreten
		
	end case;
end if;
end process;


end Behavioral;
