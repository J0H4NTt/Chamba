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

entity state_machine is
Port (
    i_clk   : in std_logic;
    -- Fehlereingaben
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
    
    o_state : out std_logic_vector (2 downto 0);
    o_freig_FPGA : out std_logic;
    o_freig_Reg_UN : out std_logic;
    o_freig_Reg_HN : out std_logic;
    o_quit : out std_logic;
    o_reset_PLL : out std_logic
);
end state_machine;

architecture Behavioral of state_machine is

signal clk   : std_logic;
signal failure_sum : std_logic;
signal freig_OPAL_Zusch_HN  : std_logic;
signal freig_OPAL_UN : std_logic;
signal freig_OPAL_HN : std_logic;
signal quit_OPAL : std_logic;
signal reset_PLL_OPAL : std_logic;

signal U_ZK : sfixed (10 downto -13);

type state_type is ( S_ZK_VORLADEN,
                     S_ZUSCHALTEN_UN_MANUELL,
                     S_WARTE_AUF_FREIGABE, -- Puffer
                     S_SICHERER_BETRIEB_UN,
                     S_SICHERER_BETRIEB_HN,
                     S_FEHLER 
                    );
signal state : state_type := S_ZK_VORLADEN;
    
signal freig_FPGA : std_logic := '0';
signal freig_Reg_UN : std_logic := '0';
signal freig_Reg_HN : std_logic := '0';
signal quit : std_logic := '0';
signal reset_PLL : std_logic := '0';
--signal counter_Reg_Akt : integer range 10 to 0; -- 10 Rechnzyklen zwischen Reset Regler und Freigabe

signal U_ZK_min_Zusch : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Minimale ZK-Spannung zum Zuschalten
signal U_ZK_min_ZK_Vorl : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Minimale ZK-Spannung zum Rückgang in ZK-Vorladen
signal U_ZK_min_UN_geschaltet : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- ZK-Spannung wo detektiert wird, dass HN zugeschaltet ist

--Abfragen Zustandswechsel
signal ueb_ZK_VORLADEN_zu_ZUSCHALTEN_HN : std_logic := '0';
signal ueb_WARTE_FREIGABE_zu_SICH_BETRIEB_UN : std_logic := '0';
signal ueb_zu_FEHLER : std_logic := '0';
signal ueb_FEHLER_zu_ZK_VORLADEN : std_logic := '0';
signal ueb_FEHLER_zu_WARTE_FREIGABE : std_logic := '0';

begin
clk <= i_clk;
failure_sum <= i_failure_sum;
freig_OPAL_Zusch_HN <= i_freig_OPAL_Zusch_HN;
freig_OPAL_UN <= i_freig_OPAL_UN;
freig_OPAL_HN <= i_freig_OPAL_HN;
quit_OPAL <= i_quit_OPAL;
reset_PLL_OPAL <= i_reset_PLL_OPAL;
--ZK Spannung
U_ZK <= i_U_ZK;
U_ZK_min_Zusch <= i_U_ZK_min_Zusch;
U_ZK_min_ZK_Vorl <= resize(U_ZK_min_Zusch - to_sfixed(30,10,-13), U_ZK_min_ZK_Vorl);
U_ZK_min_UN_geschaltet <= resize(U_ZK_min_Zusch + to_sfixed(50,10,-13), U_ZK_min_UN_geschaltet);

--Laengere Zustandswechsel die Vorverarbeitet werden muessen um in if nicht wegoptimiert zu werden
abfragen_zustandswechsel : process (clk)
begin
    if rising_edge (clk) then
       ueb_ZK_VORLADEN_zu_ZUSCHALTEN_HN <=  (not freig_OPAL_UN) and (not freig_OPAL_HN) and (not freig_OPAL_Zusch_HN);
       ueb_WARTE_FREIGABE_zu_SICH_BETRIEB_UN <= freig_OPAL_UN and (not freig_OPAL_HN) and (not failure_sum);
       ueb_zu_FEHLER <= failure_sum or (not i_no_failure_uC);
       ueb_FEHLER_zu_ZK_VORLADEN <= (not freig_OPAL_UN) and (not freig_OPAL_HN); --and i_no_failure_uC;
       ueb_FEHLER_zu_WARTE_FREIGABE <= (not failure_sum) and (not freig_OPAL_UN) and (not freig_OPAL_HN) and i_no_failure_uC;
       
    end if;
end process abfragen_zustandswechsel;

main_process : process (clk)
begin
    if rising_edge (clk) then 
        --case state is
        
        --state ZK_Vorladen
        case state is
        when S_ZK_VORLADEN =>
            --outputs
            freig_FPGA <= '0'; 
            freig_Reg_UN <= '0';
            freig_Reg_HN  <= '0';
            quit <= '0';
            reset_PLL <= '0';
            --change
            if U_ZK > U_ZK_min_Zusch and ueb_ZK_VORLADEN_zu_ZUSCHALTEN_HN = '1' then
                state <= S_ZUSCHALTEN_UN_MANUELL;
            end if;
            --Ausgabe Zustand
            o_state <= "000";

        --state ZUSCHALTEN_HN (Schuetz UN gesperrt)
        when S_ZUSCHALTEN_UN_MANUELL =>
            --output
            freig_FPGA <= '0'; 
            freig_Reg_UN <= '0';
            freig_Reg_HN  <= '0';
            quit <= '0';
            reset_PLL <= '0';
            --change
            if U_ZK < U_ZK_min_ZK_Vorl then --Netzschuetz schalten nicht gedrueckt
                state <= S_ZK_VORLADEN;
            elsif U_ZK > U_ZK_min_UN_geschaltet and freig_OPAL_Zusch_HN = '1' then --Netzschuetz schalten gedrueckt und ueber HN vorgeladen - Warte
                state <= S_WARTE_AUF_FREIGABE;
            end if;
            --Ausgabe Zustand
            o_state <= "001";
        
        --state WARTE_AUF_FREIGABE
        when S_WARTE_AUF_FREIGABE =>
            --output
            freig_FPGA <= '0'; 
            freig_Reg_UN <= '0';
            freig_Reg_HN <= '0';
            quit <= '0';
            reset_PLL <= reset_PLL_OPAL;
            --change
            if U_ZK < U_ZK_min_ZK_Vorl then
                state <= S_ZK_VORLADEN;
            elsif ueb_WARTE_FREIGABE_zu_SICH_BETRIEB_UN = '1' then
                state <= S_SICHERER_BETRIEB_UN;
            elsif ueb_zu_FEHLER = '1' then
                state <= S_FEHLER;
            end if;
            --Ausgabe Zustand
            o_state <= "010";
        
        --state SICHERER_BETRIEB_UN
        when S_SICHERER_BETRIEB_UN =>
            --output
            freig_FPGA <= '1'; 
            freig_Reg_UN <= '1';
            freig_Reg_HN  <= '0';
            quit <= '0';
            reset_PLL <= '0';
            --change
            if freig_OPAL_UN = '0' then
                state <= S_WARTE_AUF_FREIGABE;
            elsif ueb_zu_FEHLER = '1' then
                state <= S_FEHLER;
            elsif freig_OPAL_HN = '1' then
                state <= S_SICHERER_BETRIEB_HN;
            end if;
            --Ausgabe Zustand
            o_state <= "011";
        
        --state SICHERER_BETRIEB_Netz_und_Generator
        when S_SICHERER_BETRIEB_HN =>
            --output
            freig_FPGA <= '1'; 
            freig_Reg_UN <= '1';
            freig_Reg_HN <= '1';
            quit <= '0';
            reset_PLL <= '0';
            --change
            if freig_OPAL_UN = '0' then
                state <= S_WARTE_AUF_FREIGABE;
            elsif ueb_zu_FEHLER = '1' then
                state <= S_FEHLER;
            elsif freig_OPAL_HN = '0' then
                state <= S_SICHERER_BETRIEB_UN;
            end if;
            --Ausgabe Zustand
            o_state <= "100";
        
        --state Fehler
        when S_FEHLER =>
            --output
            freig_FPGA <= '0'; 
            freig_Reg_UN <= '0';
            freig_Reg_HN <= '0';
            quit <= quit_OPAL;
            reset_PLL <= reset_PLL_OPAL;
            --change
            if U_ZK < U_ZK_min_ZK_Vorl and ueb_FEHLER_zu_ZK_VORLADEN = '1' then
                state <= S_ZK_VORLADEN;
            elsif ueb_FEHLER_zu_WARTE_FREIGABE = '1' then
                state <= S_WARTE_AUF_FREIGABE;
            end if;
            --Ausgabe Zustand
            o_state <= "101";
            
        --Weitere Szenarien (Nicht benötigt)
        when others =>
            state <= S_FEHLER; --Übergang in Fehlerzustand

        end case;
        
    end if;
end process main_process;


o_freig_FPGA <= freig_FPGA;
o_freig_Reg_UN <= freig_Reg_UN;
o_freig_Reg_HN <= freig_Reg_HN;
o_quit <= quit;
o_reset_PLL <= reset_PLL;



end Behavioral;
