----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer  
-- 
-- Create Date: 31.08.2026 16:30:08
-- Design Name: 
-- Module Name: debug_3L_DC_Control - Behavioral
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

entity debug_3L_DC_Control is
    Port ( 
    
        i_clk : in STD_LOGIC;
        i_I_Netz_d : in sfixed(10 downto -13); 
        i_I_Netz_q : in sfixed(10 downto -13); 
        i_U_Netz_d : in sfixed(10 downto -13); 
        i_U_Netz_q : in sfixed(10 downto -13); 
        i_Theta    : in sfixed( 2 downto -21);
        i_UZK_Top  : in sfixed(10 downto -13); 
        i_UZK_Bot  : in sfixed(10 downto -13); 
        i_U_PWM    : in sfixed(10 downto -13); 
        i_V_PWM    : in sfixed(10 downto -13);
        i_W_PWM    : in sfixed(10 downto -13);
        i_U_Soll_d : in sfixed(10 downto -13);
        i_U_Soll_q : in sfixed(10 downto -13);
        i_I_d_Soll : in sfixed(10 downto -13)
    );
end debug_3L_DC_Control;

architecture Behavioral of debug_3L_DC_Control is

        signal d_I_Netz_d, d_I_Netz_q, d_U_Netz_d, d_U_Netz_q : signed(13 downto 0);
        signal d_UZK_Top, d_UZK_Bot : signed(13 downto 0);
        signal d_U_PWM, d_V_PWM, d_W_PWM : signed(13 downto 0);
        signal d_theta             : signed(13 downto 0);
        signal d_U_Soll_d, d_U_Soll_q : signed(13 downto 0);
        signal d_I_d_Soll             : signed(13 downto 0);

        attribute mark_debug : string;

        attribute mark_debug of d_I_Netz_d           : signal is "true";
        attribute mark_debug of d_I_Netz_q           : signal is "true";
        attribute mark_debug of d_U_Netz_d           : signal is "true";
        attribute mark_debug of d_U_Netz_q           : signal is "true";
        
        attribute mark_debug of d_UZK_Top           : signal is "true";
        attribute mark_debug of d_UZK_Bot           : signal is "true";

        attribute mark_debug of d_U_PWM           : signal is "true";
        attribute mark_debug of d_V_PWM           : signal is "true";
        attribute mark_debug of d_W_PWM           : signal is "true";

        attribute mark_debug of d_theta           : signal is "true";

        attribute mark_debug of d_U_Soll_d           : signal is "true";
        attribute mark_debug of d_U_Soll_q           : signal is "true";

        attribute mark_debug of d_I_d_Soll           : signal is "true";

begin

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    
        d_I_Netz_d     <= to_signed( resize(i_I_Netz_d*to_sfixed( 10, 4,0), 14, 0) , d_I_Netz_d);
        d_I_Netz_q     <= to_signed( resize(i_I_Netz_q*to_sfixed( 10, 4,0), 14, 0) , d_I_Netz_q);
        d_U_Netz_d     <= to_signed( resize(i_U_Netz_d*to_sfixed( 10, 4,0), 14, 0) , d_U_Netz_d);
        d_U_Netz_q     <= to_signed( resize(i_U_Netz_q*to_sfixed( 10, 4,0), 14, 0) , d_U_Netz_q);
        
        d_UZK_Top     <= to_signed( resize(i_UZK_Top*to_sfixed( 10, 4,0), 14, 0) , d_UZK_Top);
        d_UZK_Bot     <= to_signed( resize(i_UZK_Bot*to_sfixed( 10, 4,0), 14, 0) , d_UZK_Bot);

        d_U_PWM     <= to_signed( resize(i_U_PWM*to_sfixed( 10, 4,0), 14, 0) , d_U_PWM);
        d_V_PWM     <= to_signed( resize(i_V_PWM*to_sfixed( 10, 4,0), 14, 0) , d_V_PWM);
        d_W_PWM     <= to_signed( resize(i_W_PWM*to_sfixed( 10, 4,0), 14, 0) , d_W_PWM);

        d_theta     <= to_signed( resize(i_theta*to_sfixed(1000, 10,0), 14, 0) , d_theta);

        d_U_Soll_d     <= to_signed( resize(i_U_Soll_d*to_sfixed( 10, 4,0), 14, 0) , d_U_Soll_d);
        d_U_Soll_q     <= to_signed( resize(i_U_Soll_q*to_sfixed( 10, 4,0), 14, 0) , d_U_Soll_q);

        d_I_d_Soll     <= to_signed( resize(i_I_d_Soll*to_sfixed( 10, 4,0), 14, 0) , d_I_d_Soll);
        
    end if;
end process resize_process;


end Behavioral;
