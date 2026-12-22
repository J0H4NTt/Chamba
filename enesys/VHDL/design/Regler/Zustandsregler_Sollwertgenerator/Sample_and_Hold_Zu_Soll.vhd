----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.08.2025 11:23:00
-- Design Name: 
-- Module Name: Sample_and_Hold_Zu_Soll - Behavioral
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

entity Sample_and_Hold_Zu_Soll is
    Port ( 
            i_clk           : in std_logic;
            i_Reset         : in std_logic;
            i_Start         : in std_logic;
            
            
            i_I_PCC_ref_alpha_UN    : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            i_I_PCC_ref_beta_UN     : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13);  --Strom Wechselrichter       
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_theta_UN              : in sfixed (2 downto -21);     --Phasenwinkel des Netzes
            
            
            o_Fertig                : out std_logic;
            
            o_I_PCC_ref_alpha_UN    : out sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            o_I_PCC_ref_beta_UN     : out sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            o_I_WR_UN_alpha         : out sfixed (10 downto -13); --Strom Wechselrichter
            o_I_WR_UN_beta          : out sfixed (10 downto -13);  --Strom Wechselrichter       
            o_U_PLL_UN_alpha        : out sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            o_jU_PLL_UN_beta        : out sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            o_theta_UN              : out sfixed (2 downto -21)     --Phasenwinkel des Netzes


         );
end Sample_and_Hold_Zu_Soll;

architecture Behavioral of Sample_and_Hold_Zu_Soll is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LESE_WERTE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

signal r_I_PCC_ref_alpha_UN  : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Referenzgröße für die Vorseuerung
signal r_I_PCC_ref_beta_UN   : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Referenzgröße für die Vorseuerung
signal r_I_WR_UN_alpha       : sfixed (10 downto -13) := to_sfixed(0,10,-13); --Strom Wechselrichter
signal r_I_WR_UN_beta        : sfixed (10 downto -13) := to_sfixed(0,10,-13);  --Strom Wechselrichter    
signal r_U_PLL_UN_alpha      : sfixed (10 downto -7) := to_sfixed(0,10,-7);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_jU_PLL_UN_beta      : sfixed (10 downto -7) := to_sfixed(0,10,-7);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_theta_UN            : sfixed (2 downto -21) := to_sfixed(0,2,-21);     --Phasenwinkel des Netzes


begin

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Start <= '0';
    else
      state <= next_state;
      r_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start = '1' then
        next_state <= S_LESE_WERTE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LESE_WERTE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LESE_WERTE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LESE_WERTE =>
                r_I_PCC_ref_alpha_UN  <= i_I_PCC_ref_alpha_UN;
                r_I_PCC_ref_beta_UN   <= i_I_PCC_ref_beta_UN;
                r_I_WR_UN_alpha       <= i_I_WR_UN_alpha;
                r_I_WR_UN_beta        <= i_I_WR_UN_beta;
                r_U_PLL_UN_alpha      <= i_U_PLL_UN_alpha;
                r_jU_PLL_UN_beta      <= i_jU_PLL_UN_beta;
                r_theta_UN            <= i_theta_UN;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;

o_I_PCC_ref_alpha_UN    <= r_I_PCC_ref_alpha_UN;
o_I_PCC_ref_beta_UN     <= r_I_PCC_ref_beta_UN;
o_I_WR_UN_alpha         <= r_I_WR_UN_alpha;
o_I_WR_UN_beta          <= r_I_WR_UN_beta;
o_U_PLL_UN_alpha        <= r_U_PLL_UN_alpha;
o_jU_PLL_UN_beta        <= r_jU_PLL_UN_beta;
o_theta_UN              <= r_theta_UN;

o_Fertig <= r_Fertig;

end Behavioral;
