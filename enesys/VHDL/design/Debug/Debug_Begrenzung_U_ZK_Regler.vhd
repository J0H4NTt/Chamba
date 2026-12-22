----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 07.04.2022 09:33:41
-- Design Name: 
-- Module Name: Debug_U_ZK_Regler - Debug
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

entity Debug_Begrenzung_U_ZK_Regler is
Port (
    i_clk           : in STD_LOGIC;
    
    i_Fertig_i_q_max_Ber : in STD_LOGIC;
    i_Fertig_lim_Strom : in STD_LOGIC;

    i_I_max : in sfixed(10 downto -13);
    i_I_max_q : in sfixed(10 downto -13);
    i_I_q_Soll : in sfixed(10 downto -13);
    i_I_d_Soll_lim : in sfixed(10 downto -13);
    i_I_q_Soll_lim : in sfixed(10 downto -13);
    i_lim_d_flag : in STD_LOGIC;
    i_lim_q_flag : in STD_LOGIC
);
end Debug_Begrenzung_U_ZK_Regler;

architecture Debug of Debug_Begrenzung_U_ZK_Regler is

signal d_Fertig_i_q_max_Ber : STD_LOGIC := '0';
signal d_Fertig_lim_Strom : STD_LOGIC := '0';

signal d_I_max : signed(10 downto 0) := (others => '0');         -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_I_max_q : signed(10 downto 0) := (others => '0');  -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_I_q_Soll : signed(10 downto 0) := (others => '0');            -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_I_d_Soll_lim : signed(10 downto 0) := (others => '0');       -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_I_q_Soll_lim : signed(10 downto 0) := (others => '0');           -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_lim_d_flag : STD_LOGIC := '0';       -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_lim_q_flag : STD_LOGIC := '0';       -- Realer Wert mit Nachkommastellen abgeschnitten

attribute mark_debug : string;

attribute mark_debug of d_Fertig_i_q_max_Ber           : signal is "true";
attribute mark_debug of d_Fertig_lim_Strom           : signal is "true";

attribute mark_debug of d_I_max     : signal is "true";
attribute mark_debug of d_I_max_q     : signal is "true";
attribute mark_debug of d_I_q_Soll  : signal is "true";
attribute mark_debug of d_I_d_Soll_lim  : signal is "true";
attribute mark_debug of d_I_q_Soll_lim : signal is "true";
attribute mark_debug of d_lim_d_flag : signal is "true";
attribute mark_debug of d_lim_q_flag : signal is "true";

begin

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    -- Resize debug signals
        d_Fertig_i_q_max_Ber <= i_Fertig_i_q_max_Ber;
        d_Fertig_lim_Strom <= i_Fertig_lim_Strom;
        
        d_I_max          <= to_signed( resize(i_I_max, 10, 0) , d_I_max);
        d_I_max_q        <= to_signed( resize(i_I_max_q, 10, 0) , d_I_max_q);
        d_I_q_Soll       <= to_signed( resize(i_I_q_Soll, 10, 0) , d_I_q_Soll);
        d_I_d_Soll_lim   <= to_signed( resize(i_I_d_Soll_lim, 10, 0) , d_I_d_Soll_lim);
        d_I_q_Soll_lim   <= to_signed( resize(i_I_q_Soll_lim, 10, 0) , d_I_q_Soll_lim);
        d_lim_d_flag     <= i_lim_d_flag;
        d_lim_q_flag     <= i_lim_q_flag;
        
    end if;
end process resize_process;


end Debug;
