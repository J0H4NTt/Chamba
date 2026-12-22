----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 22.04.2022
-- Design Name: 
-- Module Name: Debug_Zustandsautomat - Behavioral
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

entity Debug_Zustandsautomat is
    Port (
        i_clk : in STD_LOGIC;
		i_failure_sum : in std_logic;
        i_no_failure_uC : in std_logic;
        -- Freigaben OPAL
        i_freig_OPAL_Zusch_HN : in std_logic;
        i_freig_OPAL_UN : in std_logic;
        i_freig_OPAL_HN : in std_logic;
        i_quit_OPAL : in std_logic;
        i_reset_PLL_OPAL : in std_logic;
        -- ZK Spannung
        i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
        -- Grenzwerte
        i_U_ZK_min_Zusch : in sfixed (10 downto -13);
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
        i_state : in std_logic_vector (2 downto 0);
        i_freig_FPGA : in std_logic;
        i_freig_Reg_UN : in std_logic;
        i_freig_Reg_HN : in std_logic;
        i_quit : in std_logic;
        i_reset_PLL : in std_logic
    );
end Debug_Zustandsautomat;

architecture Debug of Debug_Zustandsautomat is

-- ################################################################################################
-- signal declaration

-- Debug-Signals

signal d_failure_sum :  std_logic;
signal d_no_failure_uC :  std_logic;
-- Freigaben OPAL
signal d_freig_OPAL_Zusch_HN :  std_logic;
signal d_freig_OPAL_UN :  std_logic;
signal d_freig_OPAL_HN :  std_logic;
signal d_quit_OPAL :  std_logic;
signal d_reset_PLL_OPAL :  std_logic;
-- ZK Spannung
signal d_U_ZK : signed(13 downto 0); -- Gemessene Spannungen in (V)
-- Grenzwerte
signal d_U_ZK_min_Zusch : signed(13 downto 0);
--Uebergaenge von ZK_VORLADEN
signal d_ZK_VORLADEN_zu_ZUSCHALTEN_UN :  std_logic;
--Uebergaenge von ZUSCHALTEN_UN
signal d_ZUSCHALTEN_UN_zu_ZK_VORLADEN :  std_logic;
signal d_ZUSCHALTEN_UN_zu_WARTE_FREIGABE :  std_logic;
--Uebergaenge von WARTE_FREIGABE
signal d_WARTE_FREIGABE_zu_ZK_VORLADEN :  std_logic;
signal d_WARTE_FREIGABE_zu_BETRIEB_UN :  std_logic;
signal d_WARTE_FREIGABE_zu_FEHLER :  std_logic;
--Uebergaenge von BETRIEB_UN
signal d_BETRIEB_UN_zu_WARTE_FREIGABE :  std_logic;
signal d_BETRIEB_UN_zu_FEHLER :  std_logic;
signal d_BETRIEB_UN_zu_BETRIEB_HN :  std_logic;
--Uebergaenge von BETRIEB_HN
signal d_BETRIEB_HN_zu_WARTE_FREIGABE :  std_logic;
signal d_BETRIEB_HN_zu_FEHLER :  std_logic;
signal d_BETRIEB_HN_zu_BETRIEB_UN :  std_logic;
--Uebergaenge von FEHLER
signal d_FEHLER_zu_ZK_VORLADEN :  std_logic;
signal d_FEHLER_zu_WARTE_FREIGABE :  std_logic;
signal d_state :  std_logic_vector (2 downto 0);
signal d_freig_FPGA :  std_logic;
signal d_freig_Reg_UN :  std_logic;
signal d_freig_Reg_HN :  std_logic;
signal d_quit :  std_logic;
signal d_reset_PLL :  std_logic;


--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

attribute mark_debug : string;
attribute mark_debug of d_failure_sum : signal is "true";
attribute mark_debug of d_no_failure_uC : signal is "true";
attribute mark_debug of d_freig_OPAL_Zusch_HN : signal is "true";
attribute mark_debug of d_freig_OPAL_UN : signal is "true";
attribute mark_debug of d_freig_OPAL_HN : signal is "true";
attribute mark_debug of d_quit_OPAL : signal is "true";
attribute mark_debug of d_reset_PLL_OPAL : signal is "true";
attribute mark_debug of d_U_ZK : signal is "true";
attribute mark_debug of d_U_ZK_min_Zusch : signal is "true";
attribute mark_debug of d_ZK_VORLADEN_zu_ZUSCHALTEN_UN : signal is "true";
attribute mark_debug of d_ZUSCHALTEN_UN_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of d_ZUSCHALTEN_UN_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of d_WARTE_FREIGABE_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of d_WARTE_FREIGABE_zu_BETRIEB_UN : signal is "true";
attribute mark_debug of d_WARTE_FREIGABE_zu_FEHLER : signal is "true";
attribute mark_debug of d_BETRIEB_UN_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of d_BETRIEB_UN_zu_FEHLER : signal is "true";
attribute mark_debug of d_BETRIEB_UN_zu_BETRIEB_HN : signal is "true";
attribute mark_debug of d_BETRIEB_HN_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of d_BETRIEB_HN_zu_FEHLER : signal is "true";
attribute mark_debug of d_BETRIEB_HN_zu_BETRIEB_UN : signal is "true";
attribute mark_debug of d_FEHLER_zu_ZK_VORLADEN : signal is "true";
attribute mark_debug of d_FEHLER_zu_WARTE_FREIGABE : signal is "true";
attribute mark_debug of d_state : signal is "true";
attribute mark_debug of d_freig_FPGA : signal is "true";
attribute mark_debug of d_freig_Reg_UN : signal is "true";
attribute mark_debug of d_freig_Reg_HN : signal is "true";
attribute mark_debug of d_quit : signal is "true";
attribute mark_debug of d_reset_PLL : signal is "true";



--attribute mark_debug of d_timer_Durchlauf_Ende : signal is "true";

--attribute mark_debug of d_Regelungszyklus_Trigger : signal is "true";

begin                 
 -- ################################################################################################
-- signal assignment


 -- ################################################################################################
 -- process

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then      
        d_failure_sum <= i_failure_sum;
        d_no_failure_uC <= i_no_failure_uC;
        -- Freigaben OPAL
        d_freig_OPAL_Zusch_HN <= i_freig_OPAL_Zusch_HN;
        d_freig_OPAL_UN <= i_freig_OPAL_UN;
        d_freig_OPAL_HN <= i_freig_OPAL_HN;
        d_quit_OPAL <= i_quit_OPAL;
        d_reset_PLL_OPAL <= i_reset_PLL_OPAL;
        -- ZK Spannung
        d_U_ZK  <= to_signed( resize(i_U_ZK*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK);
        -- Grenzwerte
        d_U_ZK_min_Zusch  <= to_signed( resize(i_U_ZK_min_Zusch*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK_min_Zusch);
        --Uebergaenge von ZK_VORLADEN
        d_ZK_VORLADEN_zu_ZUSCHALTEN_UN <= i_ZK_VORLADEN_zu_ZUSCHALTEN_UN;
        --Uebergaenge von ZUSCHALTEN_UN
        d_ZUSCHALTEN_UN_zu_ZK_VORLADEN <= i_ZUSCHALTEN_UN_zu_ZK_VORLADEN;
        d_ZUSCHALTEN_UN_zu_WARTE_FREIGABE <= i_ZUSCHALTEN_UN_zu_WARTE_FREIGABE;
        --Uebergaenge von WARTE_FREIGABE
        d_WARTE_FREIGABE_zu_ZK_VORLADEN <= i_WARTE_FREIGABE_zu_ZK_VORLADEN;
        d_WARTE_FREIGABE_zu_BETRIEB_UN <= i_WARTE_FREIGABE_zu_BETRIEB_UN;
        d_WARTE_FREIGABE_zu_FEHLER <= i_WARTE_FREIGABE_zu_FEHLER;
        --Uebergaenge von BETRIEB_UN
        d_BETRIEB_UN_zu_WARTE_FREIGABE <= i_BETRIEB_UN_zu_WARTE_FREIGABE;
        d_BETRIEB_UN_zu_FEHLER <= i_BETRIEB_UN_zu_FEHLER;
        d_BETRIEB_UN_zu_BETRIEB_HN <= i_BETRIEB_UN_zu_BETRIEB_HN;
        --Uebergaenge von BETRIEB_HN
        d_BETRIEB_HN_zu_WARTE_FREIGABE <= i_BETRIEB_HN_zu_WARTE_FREIGABE;
        d_BETRIEB_HN_zu_FEHLER <= i_BETRIEB_HN_zu_FEHLER;
        d_BETRIEB_HN_zu_BETRIEB_UN <= i_BETRIEB_HN_zu_BETRIEB_UN;
        --Uebergaenge von FEHLER
        d_FEHLER_zu_ZK_VORLADEN <= i_FEHLER_zu_ZK_VORLADEN;
        d_FEHLER_zu_WARTE_FREIGABE <= i_FEHLER_zu_WARTE_FREIGABE;
        d_state <= i_state;
        d_freig_FPGA <= i_freig_FPGA;
        d_freig_Reg_UN <= i_freig_Reg_UN;
        d_freig_Reg_HN <= i_freig_Reg_HN;
        d_quit <= i_quit;
        d_reset_PLL <= i_reset_PLL; 
    end if;
end process resize_process;
 
end Debug;
