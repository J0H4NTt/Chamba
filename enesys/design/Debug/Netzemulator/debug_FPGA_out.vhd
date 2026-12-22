----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 16.10.2026 15:14:25
-- Design Name: 
-- Module Name: debug_FPGA_out - Behavioral
-- Project Name: ESR_UZK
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity debug_FPGA_out is
Port(
    i_clk : in STD_LOGIC; -- 5 MHz!
    i_PWM_out : in STD_LOGIC_VECTOR(5 downto 0);
    i_FPGA_quit : in STD_LOGIC; 
    i_FPGA_Freigabe : in STD_LOGIC;
    i_digFPGA_out : in STD_LOGIC_VECTOR(9 downto 0)
    );
end debug_FPGA_out;

architecture Behavioral of debug_FPGA_out is

signal d_PWM_out : STD_LOGIC_VECTOR(5 downto 0); 
signal d_FPGA_quit : STD_LOGIC; 
signal d_FPGA_Freigabe : STD_LOGIC; 
signal d_digFPGA_out : STD_LOGIC_VECTOR(9 downto 0);

attribute mark_debug : string;

attribute mark_debug of d_PWM_out   : signal is "true";
attribute mark_debug of d_FPGA_quit   : signal is "true";
attribute mark_debug of d_FPGA_Freigabe   : signal is "true";
attribute mark_debug of d_digFPGA_out   : signal is "true";

begin

p_debug : process(i_clk)
begin
    if rising_edge(i_clk) then
    
        d_PWM_out <= i_PWM_out;
        d_FPGA_quit <= i_FPGA_quit;
        d_FPGA_Freigabe <= i_FPGA_Freigabe;
        d_digFPGA_out <= i_digFPGA_out;
    end if; 
end process; 
end Behavioral;
