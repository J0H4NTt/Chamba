----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke; Ueberarbeitet durch B. Spichartz am 31.08.2022
-- 
-- Create Date: 20.06.2020 09:25:31
-- Design Name: 
-- Module Name: PLL_locked_pipeline - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Feststelltn, ob PLL ringerastet ist oder nicht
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

--library ieee_proposed;
--use ieee_proposed.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PLL_locked_pipeline is
    generic (
        decimalBits_theta    : integer;
        fractionalBits_theta : integer;
        decimalBits_U_N_1    : integer;
        fractionalBits_U_N_1 : integer
        );
    Port (
        i_clk 		    : in STD_LOGIC;
	    i_PLL_theta     : in sfixed (decimalBits_theta downto fractionalBits_theta);
	    i_U_N           : in sfixed (decimalBits_U_N_1 downto fractionalBits_U_N_1);
	    i_threshold_U_N : in sfixed (10 downto 0);
	    i_start : in std_logic;
        o_PLL_is_locked : out STD_LOGIC;
        o_Fertig : out STD_LOGIC
    );
end PLL_locked_pipeline;

architecture Behavioral of PLL_locked_pipeline is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_NEGATIVER_THRESHHOLD,
                     S_ABFRAGE_U_N,
                     S_U_N_POS,
                     S_U_N_NEG,
                     S_U_THRESHHOLD,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;
signal r_Start : std_logic := '0';

signal r_PLL_theta     : sfixed (decimalBits_theta downto fractionalBits_theta);
signal r_U_N           : sfixed (10 downto 0);
signal r_threshold_U_N : sfixed (10 downto 0);
signal r_threshold_U_N_negativ : sfixed (10 downto 0);


-- ################################################################################################
-- signal declaration

constant c_pi       : sfixed (2 downto -21) := to_sfixed( 3.141592653589793, decimalBits_theta, fractionalBits_theta);
constant c_minus_pi : sfixed (2 downto -21) := to_sfixed(-3.141592653589793, decimalBits_theta, fractionalBits_theta);

constant c_pi_halbe       : sfixed (2 downto -21) := to_sfixed( 1.57079632679, decimalBits_theta, fractionalBits_theta);
constant c_minus_pi_halbe : sfixed (2 downto -21) := to_sfixed(-1.57079632679, decimalBits_theta, fractionalBits_theta);

signal r_PLL_is_locked : std_logic := '0';

-- ################################################################################################
-- signal debug

attribute mark_debug : string;
attribute mark_debug of r_PLL_is_locked : signal is "true";
attribute mark_debug of i_start : signal is "true";

begin

o_PLL_is_locked <= r_PLL_is_locked;

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
      state <= next_state;
      r_Start <= i_Start;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start, r_U_N, r_threshold_U_N, r_threshold_U_N_negativ)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_NEGATIVER_THRESHHOLD;
    
    when S_NEGATIVER_THRESHHOLD =>
      next_state <= S_ABFRAGE_U_N;
      
    when S_ABFRAGE_U_N =>
      if (r_U_N > r_threshold_U_N) then
        next_state <= S_U_N_POS;
      elsif (r_U_N < r_threshold_U_N_negativ) then
        next_state <= S_U_N_NEG;
      else
        next_state <= S_U_THRESHHOLD;
      end if;

    when S_U_N_POS =>
        next_state <= S_FERTIG;
    
    when S_U_N_NEG =>
        next_state <= S_FERTIG;
        
    when S_U_THRESHHOLD =>
        next_state <= S_FERTIG;
      
--    when S_WARTE =>
--      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

AKTIONEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_PLL_theta <= i_PLL_theta;
        r_U_N <= resize(i_U_N, 10, 0);
        r_threshold_U_N <= i_threshold_U_N;
      
      when S_NEGATIVER_THRESHHOLD =>
        r_threshold_U_N_negativ <= resize(-r_threshold_U_N, 10, 0);
      
      when S_ABFRAGE_U_N =>
        --do nothing
      
      when S_U_N_POS =>
        if ( (r_PLL_theta >= c_minus_pi_halbe) AND (r_PLL_theta <= c_pi_halbe) ) then
            r_PLL_is_locked <= '1';
        else
            r_PLL_is_locked <= '0';
        end if;
            
      when S_U_N_NEG =>
        if ( ( (r_PLL_theta >= c_pi_halbe) AND (r_PLL_theta <= c_pi) ) OR ( (r_PLL_theta >= c_minus_pi) AND (r_PLL_theta <= c_minus_pi_halbe) ) ) then
            r_PLL_is_locked <= '1';
        else
            r_PLL_is_locked <= '0';
        end if;
      
      when S_U_THRESHHOLD =>
        -- tue nichts;
       
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => o_Fertig <= '1';
      when others => o_Fertig <= '0';
    end case;
  end if;
end process;


  

end Behavioral;
