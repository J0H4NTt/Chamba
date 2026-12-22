----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 06.05.2026 10:19:36
-- Design Name: 
-- Module Name: Zustandsautomat_Structure_DFIG - Behavioral
-- Project Name: DFIG 2L Control 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: -- Gesamtstruktur des Zustandsautomaten der Netzseite einer DFIG mit einem 2L Umrichter 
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

entity Zustandsautomat_Structure_GSR is
Port (
	-- 
	i_clk					: in STD_LOGIC; 
	i_Start                 : in STD_LOGIC; 
	-- Fehlereingabe 
	i_Failure_sum 			: in STD_LOGIC; 
	i_no_failure_uC			: in STD_LOGIC; 
	-- Freigaben Opal	
	i_K4_Schalten           : in STD_LOGIC; 
	i_Freig_Opal			: in STD_LOGIC; 
	i_quit_Opal				: in STD_LOGIC; 
	i_Reset_PLL_Opal		: in STD_LOGIC; 
	-- Messsignale 
	i_U_ZK_ges				: in sfixed (10 downto -13);
	i_U_ZK_min_zuschalten	: in sfixed (10 downto -13);	
	-- Ausgaben 
	o_state 				: out std_logic_vector (2 downto 0); 
	o_Freig_FPGA			: out STD_LOGIC; 
	o_Quit 					: out STD_LOGIC;
	o_GS_Schuetz_Schalten   : out STD_LOGIC;  
	o_Reset_PLL				: out STD_LOGIC 
);
end Zustandsautomat_Structure_GSR;

architecture STRUCTURE of Zustandsautomat_Structure_GSR is
-- Komponenten
component Vorverarb_GSR is
Port ( 
    -- 
	i_clk					: in STD_LOGIC; 
	i_Start                 : in STD_LOGIC; 
    -- Fehlereingabe 
	i_Failure_sum 			: in STD_LOGIC; 
	i_no_failure_uC			: in STD_LOGIC; 
	-- Freigaben Opal	
	i_Freig_Opal			: in STD_LOGIC; 
	i_K4_Schalten           : in STD_LOGIC; 
	-- Messsignale 
	i_U_ZK_ges				: in sfixed (10 downto -13);
	i_U_ZK_min_zuschalten	: in sfixed (10 downto -13);
	o_Fertig                : out STD_LOGIC; 
	
	-- Ausgaenge 
    -- Uebergaenge zu ZK-Laden 
    o_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN : out std_logic; 
    -- Uebergaenge zu Warte_Freigabe 
    o_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE : out std_logic; 
    o_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE : out std_logic; 
    -- Uebergaenge zu Sicherer Betrieb UN 
    o_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN : out std_logic; 
    o_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN : out std_logic; 
    o_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN : out std_logic; 
    -- Uebergaenge zu K4-Zuschalten 
    o_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN : out std_logic;
    -- Uebergeange zu K4-Zugeschaltet 
    o_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET : out std_logic;  
    -- Fehleruebergaenge
    o_K4_ZUGESCHALTET_zu_FEHLER : out std_logic;
    o_K4_ZUSCHALTEN_zu_FEHLER : out std_logic;
    o_SICHERER_BETRIEB_UN_zu_FEHLER : out std_logic;
    o_WARTE_AUF_FREIGABE_zu_FEHLER : out std_logic; 
    -- FehlerRueckgaenge
    o_FEHLER_zu_ZK_VORLADEN : out std_logic; 
    o_FEHLER_zu_WARTE_FREIGABE : out std_logic      
);
end component;

component Zustandsautomat_GSR is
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
end component;

component debug_ZA_GSR is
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
end component;

-- Signale fuer die Uebergaenge 
-- Warte_Vorladen 
signal r_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN   :  STD_LOGIC;
-- Warte_auf_Freigabe
signal r_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE   :  STD_LOGIC;
signal r_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE : STD_LOGIC;
    -- Uebergaenge zu Sicherer Betrieb UN 
signal r_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN : STD_LOGIC; 
signal r_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN   : STD_LOGIC; 
signal r_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN : STD_LOGIC; 
    -- Uebergaenge zu K4-Zuschalten 
signal r_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN : STD_LOGIC; 
    -- Uebergeange zu K4-Zugeschaltet 
signal r_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET : STD_LOGIC; 
    -- Fehleruebergaenge
signal r_K4_ZUGESCHALTET_zu_FEHLER : STD_LOGIC;
signal r_K4_ZUSCHALTEN_zu_FEHLER : STD_LOGIC; 
signal r_SICHERER_BETRIEB_UN_zu_FEHLER : STD_LOGIC;
signal r_WARTE_AUF_FREIGABE_zu_FEHLER : STD_LOGIC; 
 
    -- FehlerRueckgaenge
signal r_FEHLER_zu_ZK_VORLADEN : STD_LOGIC; 
signal r_FEHLER_zu_WARTE_FREIGABE : STD_LOGIC;     

signal r_Fertig                             : STD_LOGIC; 
begin


Vorverarbeitung :  Vorverarb_GSR 
Port map( 
    -- 
	i_clk					=> i_clk,
	i_Start                 => i_Start,
    -- Fehlereingabe 
	i_Failure_sum 			=> i_Failure_sum,
	i_no_failure_uC			=> i_no_failure_uC, 
	-- Freigaben Opal	
	i_Freig_Opal			=> i_Freig_Opal,
	i_K4_Schalten           => i_K4_Schalten,
	-- Messsignale 
	i_U_ZK_ges				=> i_U_ZK_ges,
	i_U_ZK_min_zuschalten	=> i_U_ZK_min_zuschalten,
	o_Fertig                => r_Fertig,
	
	-- Ausgaenge 
    -- Uebergaenge zu ZK-Laden 
    o_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN => r_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN, 
    -- Uebergaenge zu Warte_Freigabe 
    o_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE => r_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE,
    o_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE => r_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE,
    -- Uebergaenge zu Sicherer Betrieb UN 
    o_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN => r_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN,
    o_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN => r_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN,
    o_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN => r_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN,
    -- Uebergaenge zu K4-Zuschalten 
    o_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN => r_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN,
    -- Uebergeange zu K4-Zugeschaltet 
    o_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET => r_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET,
    -- Fehleruebergaenge
    o_K4_ZUGESCHALTET_zu_FEHLER => r_K4_ZUGESCHALTET_zu_FEHLER,
    o_K4_ZUSCHALTEN_zu_FEHLER => r_K4_ZUSCHALTEN_zu_FEHLER,
    o_SICHERER_BETRIEB_UN_zu_FEHLER => r_SICHERER_BETRIEB_UN_zu_FEHLER,
    o_WARTE_AUF_FREIGABE_zu_FEHLER => r_WARTE_AUF_FREIGABE_zu_FEHLER,
    -- FehlerRueckgaenge
    o_FEHLER_zu_ZK_VORLADEN => r_FEHLER_zu_ZK_VORLADEN,
    o_FEHLER_zu_WARTE_FREIGABE => r_FEHLER_zu_WARTE_FREIGABE      
);

ZA_Grundschwingungsumrichter :  Zustandsautomat_GSR 
Port map( 
        i_clk  => i_clk, 
        --Weitere Eingaben
        i_quit_OPAL => i_quit_OPAL,
        i_reset_PLL_OPAL => i_reset_PLL_OPAL, 
        -- Eingaenge 
        -- Uebergaenge zu ZK-Laden 
        i_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN => r_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN, 
        -- Uebergaenge zu Warte_Freigabe 
        i_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE => r_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE,
        i_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE => r_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE,
        -- Uebergaenge zu Sicherer Betrieb UN 
        i_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN => r_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN,
        i_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN => r_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN,
        i_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN => r_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN,
        -- Uebergaenge zu K4-Zuschalten 
        i_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN => r_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN,
        -- Uebergeange zu K4-Zugeschaltet 
        i_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET => r_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET,
        -- Fehleruebergaenge
        i_K4_ZUGESCHALTET_zu_FEHLER => r_K4_ZUGESCHALTET_zu_FEHLER,
        i_K4_ZUSCHALTEN_zu_FEHLER => r_K4_ZUSCHALTEN_zu_FEHLER,
        i_SICHERER_BETRIEB_UN_zu_FEHLER => r_SICHERER_BETRIEB_UN_zu_FEHLER,
        i_WARTE_AUF_FREIGABE_zu_FEHLER => r_WARTE_AUF_FREIGABE_zu_FEHLER, 
        -- FehlerRueckgaenge
        i_FEHLER_zu_ZK_VORLADEN => r_FEHLER_zu_ZK_VORLADEN,
        i_FEHLER_zu_WARTE_FREIGABE => r_FEHLER_zu_WARTE_FREIGABE, 
        -- Ausgaben 
        o_state 				=> o_state,
        o_Reglerfreigabe_FPGA   => o_Freig_FPGA,
        o_Quit 					=> o_Quit,
        o_Reset_PLL				=> o_Reset_PLL

);


DebugCore_ZA_GSR :  debug_ZA_GSR 
Port map(
    i_clk => i_clk, 
	-- Eingaenge 
    -- Uebergaenge ZK-Laden 
    i_Start                         => i_Start, 
    i_Fertig                        => r_Fertig, 
     -- Eingaenge 
    -- Uebergaenge zu ZK-Laden 
        i_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN =>  r_WARTE_AUF_FREIGABE_zu_S_ZK_WARTE_VORLADEN,
        -- Uebergaenge zu Warte_Freigabe 
        i_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE => r_ZK_WARTE_VORLADEN_zu_WARTE_AUF_FREIGABE, 
        i_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE => r_SICHERER_BETRIEB_UN_zu_WARTE_AUF_FREIGABE, 
        -- Uebergaenge zu Sicherer Betrieb UN 
        i_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN => r_WARTE_AUF_FREIGABE_zu_SICHERER_BETRIEB_UN, 
        i_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN => r_K4_ZUSCHALTEN_zu_SICHERER_BETRIEB_UN, 
        i_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN => r_K4_ZUGESCHALTET_zu_SICHERER_BETRIEB_UN, 
        -- Uebergaenge zu K4-Zuschalten 
        i_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN => r_SICHERER_BETRIEB_UN_zu_SK4_ZUSCHALTEN, 
        -- Uebergeange zu K4-Zugeschaltet 
        i_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET => r_K4_ZUSCHALTEN_zu_K4_ZUGESCHALTET, 
        -- Fehleruebergaenge
        i_K4_ZUGESCHALTET_zu_FEHLER => r_K4_ZUGESCHALTET_zu_FEHLER, 
        i_K4_ZUSCHALTEN_zu_FEHLER => r_K4_ZUSCHALTEN_zu_FEHLER, 
        i_SICHERER_BETRIEB_UN_zu_FEHLER => r_SICHERER_BETRIEB_UN_zu_FEHLER, 
        -- FehlerRueckgaenge
        i_FEHLER_zu_ZK_VORLADEN => r_FEHLER_zu_ZK_VORLADEN, 
        i_FEHLER_zu_WARTE_FREIGABE => r_FEHLER_zu_WARTE_FREIGABE 
    
); 


end STRUCTURE;
