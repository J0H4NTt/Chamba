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

entity debug_ZA_GSR is
Port (
    i_clk : in std_Logic; 
	-- Eingaenge 
    -- Uebergaenge ZK-Laden 
    i_Start                         : in std_logic; 
    i_Fertig                        : in std_logic; 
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
        -- FehlerRueckgaenge
        i_FEHLER_zu_ZK_VORLADEN : in std_logic; 
        i_FEHLER_zu_WARTE_FREIGABE : in std_logic 
    
); 
end debug_ZA_GSR;

architecture Debug of debug_ZA_GSR is

-- Signale fuer die Uebergaenge 
-- Warte_Vorladen 
signal D_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN   :  STD_LOGIC;
-- Warte_auf_Freigabe
signal D_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE   :  STD_LOGIC;
signal D_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE : STD_LOGIC;
    -- Uebergaenge zu Sicherer Betrieb UN 
signal D_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN : STD_LOGIC; 
signal D_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN   : STD_LOGIC; 
signal D_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN : STD_LOGIC; 
    -- Uebergaenge zu K4-Zuschalten 
signal D_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN : STD_LOGIC; 
    -- Uebergeange zu K4-Zugeschaltet 
signal D_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET : STD_LOGIC; 
    -- Fehleruebergaenge
signal D_K4_ZUGESCHALTET_zu_FEHLER : STD_LOGIC;
signal D_K4_ZUSCHALTEN_zu_FEHLER : STD_LOGIC; 
signal D_SICHERER_BETRIEB_UN_zu_FEHLER : STD_LOGIC; 
    -- FehlerRueckgaenge
signal D_FEHLER_zu_ZK_VORLADEN : STD_LOGIC; 
signal D_FEHLER_zu_WARTE_FREIGABE : STD_LOGIC;   

signal d_ZA_start               : std_logic; 
signal d_ZA_Fertig                 : std_logic; 

signal d_U_ZK_ges       : integer range -8192 to 8191 := 0;
signal d_U_ZK_min_zuschalten       : integer range -8192 to 8191 := 0;    

signal mult_10  : sfixed (5 downto 0) := to_sfixed(10, 5, 0);


attribute mark_debug : string;  
attribute mark_debug of D_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN : signal is "true";
attribute mark_debug of D_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE : signal is "true";
attribute mark_debug of D_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE : signal is "true";
attribute mark_debug of D_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN : signal is "true";
attribute mark_debug of D_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN : signal is "true";
attribute mark_debug of D_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN : signal is "true";
attribute mark_debug of D_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN : signal is "true";
attribute mark_debug of D_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET : signal is "true";
attribute mark_debug of D_K4_ZUGESCHALTET_zu_FEHLER : signal is "true";
attribute mark_debug of D_K4_ZUSCHALTEN_zu_FEHLER : signal is "true";
attribute mark_debug of D_SICHERER_BETRIEB_UN_zu_FEHLER : signal is "true";


attribute mark_debug of D_FEHLER_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of D_FEHLER_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of d_ZA_start : signal is "true";
attribute mark_debug of d_ZA_Fertig : signal is "true";





begin

debug_process : process (i_clk)
begin 
    if rising_edge(i_clk) then 
    
    D_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN <= i_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN;
    D_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE <= i_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE;
    D_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE <= i_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE;
    D_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN <= i_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN;
    D_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN <= i_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN;
    D_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN <= i_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN;
    D_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN <= i_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN;
    D_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET <= i_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET;
    D_K4_ZUGESCHALTET_zu_FEHLER <= i_K4_ZUGESCHALTET_zu_FEHLER;
    D_K4_ZUSCHALTEN_zu_FEHLER <= i_K4_ZUSCHALTEN_zu_FEHLER;
    D_SICHERER_BETRIEB_UN_zu_FEHLER <= i_SICHERER_BETRIEB_UN_zu_FEHLER; 
    D_FEHLER_zu_ZK_VORLADEN <= i_FEHLER_zu_ZK_VORLADEN; 
    D_FEHLER_zu_WARTE_FREIGABE <= i_FEHLER_zu_WARTE_FREIGABE; 
    
    
    d_ZA_start <= i_Start; 
    d_ZA_Fertig <= i_Fertig; 
   end if; 
end process debug_process; 
end Debug;