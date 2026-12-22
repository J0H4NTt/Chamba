----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05.10.2022 13:26:04
-- Design Name: 
-- Module Name: debug_PWM_Comparator - Behavioral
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

entity debug_PWM_Comparator_3L is
  Port ( 
    i_clk                       : in STD_LOGIC;
    i_u_des                     : in sfixed (10 downto -13); -- Soll-Spannung
    i_I_WR                      : in sfixed (10 downto -13); -- Wechselrichterstrom Messwert
    i_WR_threshold              : in sfixed (10 downto -5);
    i_delta_u_set_pos_sampled   : in sfixed (10 downto -5);
    i_delta_u_set_neg_sampled   : in sfixed (10 downto -5);    
    i_u_des_mod                 : in sfixed (10 downto -13);
    i_Schaltsignale             : in STD_LOGIC_VECTOR (3 downto 0)
    ); 
end debug_PWM_Comparator_3L;

architecture Behavioral of debug_PWM_Comparator_3L is              

-- sfixed Multiplikatoren mit : Vorkomma=integer-range; Nachkomma: 0
signal mult_1k  : sfixed (14 downto 0) := to_sfixed(1000, 14, 0);
signal mult_10  : sfixed (5 downto 0) := to_sfixed(10, 5, 0); 



signal d_U_ZK_1_TP                : integer range -8192 to 8191 := 0;
signal d_u_des                   : integer range -8192 to 8191 := 0;
--signal d_I_WR                     : integer range -8192 to 8191 := 0;
--signal d_WR_threshold             : integer range -8192 to 8191 := 0;
signal d_delta_u_set_pos_sampled  : integer range -8192 to 8191 := 0;
signal d_delta_u_set_neg_sampled  : integer range -8192 to 8191 := 0;
signal d_u_des_mod                : integer range -8192 to 8191 := 0;
signal d_Schaltsignale            : STD_LOGIC_VECTOR (3 downto 0):= (others => '0');


attribute mark_debug : string;
attribute mark_debug of d_u_des                   : signal is "true";
--attribute mark_debug of d_I_WR                     : signal is "true";
--attribute mark_debug of d_WR_threshold             : signal is "true";
attribute mark_debug of d_delta_u_set_pos_sampled  : signal is "true"; 
attribute mark_debug of d_delta_u_set_neg_sampled  : signal is "true";
--attribute mark_debug of d_u_des_mod                : signal is "true";
attribute mark_debug of d_Schaltsignale            : signal is "true";





begin


p_debug : process(i_clk)
    begin
        if rising_edge(i_clk) then
            d_u_des                    <= to_integer( i_u_des );
--            d_I_WR                      <= to_integer( resize( mult_10 * i_I_WR  , 14, 0));
--            d_WR_threshold              <= to_integer( resize( mult_10 * i_WR_threshold  , 14, 0));
            d_delta_u_set_pos_sampled   <= to_integer( resize( mult_10 * i_delta_u_set_pos_sampled  , 14, 0));
            d_delta_u_set_neg_sampled   <= to_integer( resize( mult_10 * i_delta_u_set_neg_sampled  , 14, 0));
            --d_u_des_mod                 <= to_integer( resize( mult_10 * i_u_des_mod  , 14, 0));            
            d_Schaltsignale             <= i_Schaltsignale;
        end if;
    
end process;

end Behavioral;
