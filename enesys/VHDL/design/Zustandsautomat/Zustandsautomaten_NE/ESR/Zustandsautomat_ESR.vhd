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

entity Zustandsautomat_ESR is
Port ( 
    i_clk   : in std_logic;
    --Weitere Eingaben
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
	-- Eingaenge 
	-- Uebergaenge zu ZK-Laden 
	i_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN : in STD_LOGIC; 
	i_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN : in STD_LOGIC; 
    -- Uebergaenge ZK-Laden 
    i_ZK_VORLADEN_zu_ZUSCHALTEN_UN : in STD_LOGIC;  
    i_ZUSCHALTEN_UN_zu_ZK_VORLADEN : in STD_LOGIC; 
    -- Uebergaenge von ZK GELADEN 
    i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : in STD_LOGIC; 
    i_WARTE_FREIGABE_zu_ZK_VORLADEN : in STD_LOGIC;
    i_WARTE_FREIGABE_zu_BETRIEB_UN : in std_logic;
    -- Uebergaenge von Sicherer Betrieb 
    i_BETRIEB_UN_zu_WARTE_FREIGABE : in STD_LOGIC;  
    --Fehleruebergaenge
    i_WARTE_FREIGABE_zu_FEHLER : in STD_LOGIC; 
    i_BETRIEB_UN_zu_FEHLER : in STD_LOGIC; 
    -- Fehlerrueckgang
    i_FEHLER_zu_ZK_VORLADEN : in STD_LOGIC; 
    i_FEHLER_zu_WARTE_FREIGABE : in STD_LOGIC;    
    
    -- Ausgaben 
	o_state 				: out std_logic_vector (2 downto 0); 
    o_Reglerfreigabe_FPGA   : out STD_LOGIC; 
	o_Quit 					: out STD_LOGIC; 
	o_Reset_PLL				: out STD_LOGIC 

);
end Zustandsautomat_ESR;

architecture Behavioral of Zustandsautomat_ESR is
-- Zustandsautomat
type state_type is ( S_ZK_WARTE_VORLADEN,
                     S_ZK_VORLADEN,
                     S_ZUSCHALTEN_UN_MANUELL, 
                     S_WARTE_AUF_FREIGABE,
                     S_SICHERER_BETRIEB_UN,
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
	       if i_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN = '1' then 
	           r_next_state <= S_ZK_VORLADEN; 
	       else 
        	   r_next_state <= S_ZK_WARTE_VORLADEN; 
           end if;
             
		when S_ZK_VORLADEN =>
		  if i_ZK_VORLADEN_zu_ZUSCHALTEN_UN = '1' then
		      r_next_state <= S_ZUSCHALTEN_UN_MANUELL;
		  elsif i_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN = '1' then 
		      r_next_state <= S_ZK_WARTE_VORLADEN;
		  else 
		      r_next_state <= S_ZK_VORLADEN;
		  end if;
		  
        when S_ZUSCHALTEN_UN_MANUELL =>
          if i_ZUSCHALTEN_UN_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_VORLADEN;
		  elsif i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE = '1' then
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		  else
		      r_next_state <= S_ZUSCHALTEN_UN_MANUELL;
		  end if;
		   
        when S_WARTE_AUF_FREIGABE =>
          if i_WARTE_FREIGABE_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_VORLADEN;
		  elsif i_WARTE_FREIGABE_zu_BETRIEB_UN = '1' then -----------ok
		      r_next_state <= S_SICHERER_BETRIEB_UN;    -------
		  elsif i_WARTE_FREIGABE_zu_FEHLER = '1' then
		      r_next_state <= S_FEHLER;
		  else
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		  end if;
        
        when S_SICHERER_BETRIEB_UN =>   ----------------------------
          if i_BETRIEB_UN_zu_WARTE_FREIGABE = '1' then   ---------------------ok
		      r_next_state <= S_WARTE_AUF_FREIGABE;
		  elsif i_BETRIEB_UN_zu_FEHLER = '1' then         ------------------ok
		      r_next_state <= S_FEHLER;
		  else
		      r_next_state <= S_SICHERER_BETRIEB_UN;
		  end if;
        
        when S_FEHLER =>
          if i_FEHLER_zu_ZK_VORLADEN = '1' then
		      r_next_state <= S_ZK_VORLADEN;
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
        
		when S_ZK_VORLADEN =>
        --outputs
        o_Reglerfreigabe_FPGA <= '0'; 
        o_quit <= '0';
        o_reset_PLL <= i_reset_PLL_OPAL; -- In diesem Zustand darf die PLL zurückgesetzt werden
        --Ausgabe Zustand
        o_state <= "001";
        
        when S_ZUSCHALTEN_UN_MANUELL =>
        --outputs
        o_Reglerfreigabe_FPGA <= '0'; 
        o_quit <= i_quit_OPAL;
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "010";
		
		when S_WARTE_AUF_FREIGABE =>
		--outputs
        o_Reglerfreigabe_FPGA <= '0'; 
        o_quit <= '0';
        o_reset_PLL <= '0';
        --Ausgabe Zustand
        o_state <= "011";
	
		when S_SICHERER_BETRIEB_UN =>	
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
