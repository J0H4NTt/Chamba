----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.05.2026 13:32:33
-- Design Name: 
-- Module Name: Debug_ZA_and_Triggersignals - Behavioral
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

entity debug_ZA_DFIG_2L is
Port (
    i_clk : in std_Logic; 
	-- Eingaenge 
    -- Uebergaenge ZK-Laden 
    i_Start                         : in std_logic; 
    i_Fertig                        : in std_logic; 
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
    
    i_U_ZK_ges				: in sfixed (10 downto -13);
	i_U_ZK_min_zuschalten	: in sfixed (10 downto -13)	
    
); 
end debug_ZA_DFIG_2L;

architecture Debug of debug_ZA_DFIG_2L is

signal D_ZK_VORLADEN_zu_ZUSCHALTEN_UN :  std_logic; 
signal D_ZUSCHALTEN_UN_zu_ZK_VORLADEN :  std_logic;
signal D_ZUSCHALTEN_UN_zu_WARTE_FREIGABE :  std_logic;  
signal D_WARTE_FREIGABE_zu_ZK_VORLADEN :  std_logic;  
signal D_WARTE_FREIGABE_zu_BETRIEB_UN :  std_logic; 
signal D_BETRIEB_UN_zu_WARTE_FREIGABE :  std_logic; 
signal D_WARTE_FREIGABE_zu_FEHLER :  std_logic; 
signal D_BETRIEB_UN_zu_FEHLER :  std_logic;
signal D_FEHLER_zu_ZK_VORLADEN :  std_logic; 
signal D_FEHLER_zu_WARTE_FREIGABE :  std_logic;  

signal d_ZA_start               : std_logic; 
signal d_ZA_Fertig                 : std_logic; 

signal d_U_ZK_ges       : integer range -8192 to 8191 := 0;
signal d_U_ZK_min_zuschalten       : integer range -8192 to 8191 := 0;    

signal mult_10  : sfixed (5 downto 0) := to_sfixed(10, 5, 0);


attribute mark_debug : string;  
attribute mark_debug of D_ZK_VORLADEN_zu_ZUSCHALTEN_UN : signal is "true";
attribute mark_debug of D_ZUSCHALTEN_UN_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of D_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of D_WARTE_FREIGABE_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of D_WARTE_FREIGABE_zu_BETRIEB_UN : signal is "true";
attribute mark_debug of D_BETRIEB_UN_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of D_WARTE_FREIGABE_zu_FEHLER : signal is "true";
attribute mark_debug of D_BETRIEB_UN_zu_FEHLER : signal is "true";
attribute mark_debug of D_FEHLER_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of D_FEHLER_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of d_ZA_start : signal is "true";
attribute mark_debug of d_ZA_Fertig : signal is "true";

attribute mark_debug of d_U_ZK_ges : signal is "true";
attribute mark_debug of d_U_ZK_min_zuschalten : signal is "true";






begin

debug_process : process (i_clk)
begin 
    if rising_edge(i_clk) then 
        D_ZK_VORLADEN_zu_ZUSCHALTEN_UN <= i_ZK_VORLADEN_zu_ZUSCHALTEN_UN; 
        D_ZUSCHALTEN_UN_zu_ZK_VORLADEN <= i_ZUSCHALTEN_UN_zu_ZK_VORLADEN; 
        D_ZUSCHALTEN_UN_zu_WARTE_FREIGABE <= i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE; 
        D_WARTE_FREIGABE_zu_ZK_VORLADEN <= i_WARTE_FREIGABE_zu_ZK_VORLADEN;  
        D_WARTE_FREIGABE_zu_BETRIEB_UN <= i_WARTE_FREIGABE_zu_BETRIEB_UN;  
        D_BETRIEB_UN_zu_WARTE_FREIGABE <= i_BETRIEB_UN_zu_WARTE_FREIGABE;  
        D_WARTE_FREIGABE_zu_FEHLER <= i_WARTE_FREIGABE_zu_FEHLER; 
        D_BETRIEB_UN_zu_FEHLER <= i_BETRIEB_UN_zu_FEHLER;
        D_FEHLER_zu_ZK_VORLADEN <= i_FEHLER_zu_ZK_VORLADEN; 
        D_FEHLER_zu_WARTE_FREIGABE <= i_FEHLER_zu_WARTE_FREIGABE; 
        
        d_ZA_start <= i_Start; 
        d_ZA_Fertig <= i_Fertig; 
        
        d_U_ZK_ges              <= to_integer( resize( mult_10 * i_U_ZK_ges              , 14, 0));
        d_U_ZK_min_zuschalten   <= to_integer( resize( mult_10 * i_U_ZK_min_zuschalten              , 14, 0));
    end if; 
end process debug_process; 
end Debug;