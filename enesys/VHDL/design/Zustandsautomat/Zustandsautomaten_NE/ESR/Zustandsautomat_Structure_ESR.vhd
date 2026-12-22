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

entity Zustandsautomat_Structure_ESR is
Port (
	-- 
	i_clk					: in STD_LOGIC; 
	i_Start                 : in STD_LOGIC; 
	-- Fehlereingabe 
	i_Failure_sum 			: in STD_LOGIC; 
	i_no_failure_uC			: in STD_LOGIC; 
	-- Freigaben Opal	
	i_Freig_Vorladen        : in STD_LOGIC; 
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
	o_ZK_Vorgeladen         : out STD_LOGIC;  
	o_Reset_PLL				: out STD_LOGIC 
);
end Zustandsautomat_Structure_ESR;

architecture STRUCTURE of Zustandsautomat_Structure_ESR is
-- Komponenten
component Vorverarb_ESR is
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
	
	-- Ausgaenge 
	o_Fertig                       : out STD_LOGIC; 
	-- Uebergaenge Warte_Vorladen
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
    
    o_ZK_Vorgeladen         : out STD_LOGIC     
    
    
);
end component;

component Zustandsautomat_ESR is
Port ( 
    i_clk   : in std_logic;
    --Weitere Eingaben
    i_quit_OPAL : in std_logic;
    i_reset_PLL_OPAL : in std_logic;
	-- Eingaenge 
	-- Uebergaenge Warte_Vorladen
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
end component;

component debug_ZA_DFIG_2L is
Port (
    i_clk : in std_Logic; 
	-- Eingaenge 
    i_Start                         : in std_logic; 
    i_Fertig                        : in std_logic; 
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
    
    i_U_ZK_ges				: in sfixed (10 downto -13);
	i_U_ZK_min_zuschalten	: in sfixed (10 downto -13)	  
    
); 
end component;

-- Signale fuer die Uebergaenge 
signal r_ZK_WARTE_VORLADEN_zu_ZK_VORLADEN   :  STD_LOGIC;
signal r_ZK_VORLADEN_zu_ZK_WARTE_VORLADEN   :  STD_LOGIC;  
    -- Uebergaenge Warte Vorladen 
signal r_ZK_VORLADEN_zu_ZUSCHALTEN_UN       :  STD_LOGIC; 
signal r_ZUSCHALTEN_UN_zu_ZK_VORLADEN       :  STD_LOGIC; 
    -- Uebergaenge von ZK GELADEN 
signal r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE    :  STD_LOGIC; 
signal r_WARTE_FREIGABE_zu_ZK_VORLADEN      :  STD_LOGIC;
signal r_WARTE_FREIGABE_zu_BETRIEB_UN       :  std_logic;
    -- Uebergaenge von Sicherer Betrieb 
signal r_BETRIEB_UN_zu_WARTE_FREIGABE       :  STD_LOGIC;  
    --Fehleruebergaenge
signal r_WARTE_FREIGABE_zu_FEHLER           :  STD_LOGIC; 
signal r_BETRIEB_UN_zu_FEHLER               :  STD_LOGIC; 
    -- Fehlerrueckgang
signal r_FEHLER_zu_ZK_VORLADEN              :  STD_LOGIC; 
signal r_FEHLER_zu_WARTE_FREIGABE           :  STD_LOGIC;  

signal r_Fertig                             : STD_LOGIC; 
begin


Vorverarbeitung : Vorverarb_ESR 
Port map( 
    -- 
	i_clk					              => i_clk,
	i_Start                               => i_Start,  
    -- Fehlereingabe 
	i_Failure_sum 			              => i_Failure_sum,
	i_no_failure_uC                       => i_no_failure_uC, 
	-- Freigaben Opal	
	i_Freig_Opal			              => i_Freig_Opal, 
	i_Freig_Vorladen                      => i_Freig_Vorladen,
	-- Messsignale 
	i_U_ZK_ges				              => i_U_ZK_ges,
	i_U_ZK_min_zuschalten	              => i_U_ZK_min_zuschalten,
	
	-- Ausgaenge 
	o_Fertig                              => r_Fertig, 
	-- Uebergaenge Warte_ZK_Vorladne
	o_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN    => r_ZK_WARTE_VORLADEN_zu_ZK_VORLADEN,
	o_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN    => r_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN,
    -- Uebergaenge zu ZK-Laden 
    o_ZK_VORLADEN_zu_ZUSCHALTEN_UN        => r_ZK_VORLADEN_zu_ZUSCHALTEN_UN,  
    o_ZUSCHALTEN_UN_zu_ZK_VORLADEN        => r_ZUSCHALTEN_UN_zu_ZK_VORLADEN,
    -- Uebergaenge von Warte Freigabe 
    o_ZUSCHALTEN_UN_zu_WARTE_FREIGABE     => r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE, 
    o_WARTE_FREIGABE_zu_ZK_VORLADEN       => r_WARTE_FREIGABE_zu_ZK_VORLADEN,
    o_WARTE_FREIGABE_zu_BETRIEB_UN        => r_WARTE_FREIGABE_zu_BETRIEB_UN,
    -- Uebergaenge von Sicherer Betrieb 
    o_BETRIEB_UN_zu_WARTE_FREIGABE        => r_BETRIEB_UN_zu_WARTE_FREIGABE,
    --Fehleruebergaenge
    o_WARTE_FREIGABE_zu_FEHLER            => r_WARTE_FREIGABE_zu_FEHLER,
    o_BETRIEB_UN_zu_FEHLER                => r_BETRIEB_UN_zu_FEHLER,
    
    o_FEHLER_zu_ZK_VORLADEN               => r_FEHLER_zu_ZK_VORLADEN,
    o_FEHLER_zu_WARTE_FREIGABE            => r_FEHLER_zu_WARTE_FREIGABE, 
    
    o_ZK_Vorgeladen                       => o_ZK_Vorgeladen     
    
    
);

Zustandsautomat :  Zustandsautomat_ESR 
Port map( 
    i_clk                               => i_clk,
    --Weitere Eingaben
    i_quit_OPAL                         => i_quit_OPAL,
    i_reset_PLL_OPAL                    => i_reset_PLL_OPAL, 
	-- Eingaenge 
	i_ZK_WARTE_VORLADEN_ZU_ZK_VORLADEN  => r_ZK_WARTE_VORLADEN_zu_ZK_VORLADEN, 
	i_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN  => r_ZK_VORLADEN_ZU_ZK_WARTE_VORLADEN, 
    -- Uebergaenge ZK-Laden 
    i_ZK_VORLADEN_zu_ZUSCHALTEN_UN      => r_ZK_VORLADEN_zu_ZUSCHALTEN_UN,
    i_ZUSCHALTEN_UN_zu_ZK_VORLADEN      => r_ZUSCHALTEN_UN_zu_ZK_VORLADEN, 
    -- Uebergaenge von ZK GELADEN 
    i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE   => r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE, 
    i_WARTE_FREIGABE_zu_ZK_VORLADEN     => r_WARTE_FREIGABE_zu_ZK_VORLADEN, 
    i_WARTE_FREIGABE_zu_BETRIEB_UN      => r_WARTE_FREIGABE_zu_BETRIEB_UN, 
    -- Uebergaenge von Sicherer Betrieb 
    i_BETRIEB_UN_zu_WARTE_FREIGABE      => r_BETRIEB_UN_zu_WARTE_FREIGABE, 
    --Fehleruebergaenge
    i_WARTE_FREIGABE_zu_FEHLER          => r_WARTE_FREIGABE_zu_FEHLER, 
    i_BETRIEB_UN_zu_FEHLER              => r_BETRIEB_UN_zu_FEHLER,
    -- Fehlerrueckgang
    i_FEHLER_zu_ZK_VORLADEN             => r_FEHLER_zu_ZK_VORLADEN, 
    i_FEHLER_zu_WARTE_FREIGABE          => r_FEHLER_zu_WARTE_FREIGABE,    
    
    -- Ausgaben 
    o_state 				            => o_state, 
    o_Reglerfreigabe_FPGA               => o_Freig_FPGA,
	o_Quit 					            => o_Quit, 
	o_Reset_PLL				            => o_Reset_PLL 

);

--d_ZA_Vorverab :  debug_ZA_DFIG_2L 
--Port map( 
--    i_clk                               => i_clk,
--    --Weitere Eingaben
--	-- Eingaenge 
--	i_Start                            => i_Start,
--	i_Fertig                           => r_Fertig,
--    -- Uebergaenge ZK-Laden 
--    i_ZK_VORLADEN_zu_ZUSCHALTEN_UN      => r_ZK_VORLADEN_zu_ZUSCHALTEN_UN,
--    i_ZUSCHALTEN_UN_zu_ZK_VORLADEN      => r_ZUSCHALTEN_UN_zu_ZK_VORLADEN, 
--    -- Uebergaenge von ZK GELADEN 
--    i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE   => r_ZUSCHALTEN_UN_zu_WARTE_FREIGABE, 
--    i_WARTE_FREIGABE_zu_ZK_VORLADEN     => r_WARTE_FREIGABE_zu_ZK_VORLADEN, 
--    i_WARTE_FREIGABE_zu_BETRIEB_UN      => r_WARTE_FREIGABE_zu_BETRIEB_UN, 
--    -- Uebergaenge von Sicherer Betrieb 
--    i_BETRIEB_UN_zu_WARTE_FREIGABE      => r_BETRIEB_UN_zu_WARTE_FREIGABE, 
--    --Fehleruebergaenge
--    i_WARTE_FREIGABE_zu_FEHLER          => r_WARTE_FREIGABE_zu_FEHLER, 
--    i_BETRIEB_UN_zu_FEHLER              => r_BETRIEB_UN_zu_FEHLER,
--    -- Fehlerrueckgang
--    i_FEHLER_zu_ZK_VORLADEN             => r_FEHLER_zu_ZK_VORLADEN, 
--    i_FEHLER_zu_WARTE_FREIGABE          => r_FEHLER_zu_WARTE_FREIGABE, 
--    i_U_ZK_ges				            => i_U_ZK_ges,
--	i_U_ZK_min_zuschalten	            => i_U_ZK_min_zuschalten  
--);


end STRUCTURE;
