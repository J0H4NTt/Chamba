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

entity Debug_U_ZK_Regler is
Port (
    i_clk           : in STD_LOGIC;
    
    i_Start_ZK_Regler : in STD_LOGIC;
    i_Fertig_Quadr_Soll : in STD_LOGIC;
    i_Fertig_Quadr_Ist : in STD_LOGIC;
    i_Fertig_Quadr : in STD_LOGIC;
    i_Fertig_Regelabweichung : in STD_LOGIC;
    i_Fertig_AWU : in STD_LOGIC;
    i_Fertig_ZK_Regler : in STD_LOGIC;
    
    i_U_ZK_Soll : in sfixed(10 downto -13);
    i_U_ZK_Soll_Quadr : in sfixed(20 downto -3);
    i_U_ZK : in sfixed(10 downto -13);
    i_U_ZK_Quadr : in sfixed(20 downto -3);
    i_e_U_ZK : in sfixed(20 downto -3);
    i_e_AWU_U_ZK : in sfixed(20 downto -3);
    i_i_d_Soll : in sfixed(10 downto -13)

);
end Debug_U_ZK_Regler;

architecture Debug of Debug_U_ZK_Regler is

signal d_Start_ZK_Regler : STD_LOGIC := '0';
signal d_Fertig_Quadr_Soll : STD_LOGIC := '0';
signal d_Fertig_Quadr_Ist : STD_LOGIC := '0';
signal d_Fertig_Quadr : STD_LOGIC := '0';
signal d_Fertig_Regelabweichung : STD_LOGIC := '0';
signal d_Fertig_AWU : STD_LOGIC := '0';
signal d_Fertig_ZK_Regler : STD_LOGIC := '0';

signal d_U_ZK_Soll : signed(10 downto 0) := (others => '0');         -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_U_ZK_Soll_Quadr : signed(20 downto 0) := (others => '0');  -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_U_ZK : signed(10 downto 0) := (others => '0');            -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_U_ZK_Quadr : signed(20 downto 0) := (others => '0');       -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_e_U_ZK : signed(20 downto 0) := (others => '0');           -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_e_AWU_U_ZK : signed(20 downto 0) := (others => '0');       -- Realer Wert mit Nachkommastellen abgeschnitten
signal d_i_d_Soll : signed(10 downto 0) := (others => '0');        -- Realer Wert mit Nachkommastellen abgeschnitten

attribute mark_debug : string;

attribute mark_debug of d_Start_ZK_Regler           : signal is "true";
attribute mark_debug of d_Fertig_Quadr_Soll           : signal is "true";
attribute mark_debug of d_Fertig_Quadr_Ist       : signal is "true";
attribute mark_debug of d_Fertig_Quadr     : signal is "true";
attribute mark_debug of d_Fertig_Regelabweichung     : signal is "true";
attribute mark_debug of d_Fertig_AWU     : signal is "true";
attribute mark_debug of d_Fertig_ZK_Regler     : signal is "true";

attribute mark_debug of d_U_ZK_Soll     : signal is "true";
attribute mark_debug of d_U_ZK_Soll_Quadr     : signal is "true";
attribute mark_debug of d_U_ZK  : signal is "true";
attribute mark_debug of d_U_ZK_Quadr  : signal is "true";
attribute mark_debug of d_e_U_ZK : signal is "true";
attribute mark_debug of d_e_AWU_U_ZK : signal is "true";
attribute mark_debug of d_i_d_Soll : signal is "true";

begin

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    -- Resize debug signals
        d_Start_ZK_Regler <= i_Start_ZK_Regler;
        d_Fertig_Quadr_Soll <= i_Fertig_Quadr_Soll;
        d_Fertig_Quadr_Ist <= i_Fertig_Quadr_Ist;
        d_Fertig_Quadr <= i_Fertig_Quadr;
        d_Fertig_Regelabweichung <= i_Fertig_Regelabweichung;
        d_Fertig_AWU <= i_Fertig_AWU;
        d_Fertig_ZK_Regler <= i_Fertig_ZK_Regler;
        
        d_U_ZK_Soll           <= to_signed( resize(i_U_ZK_Soll, 10, 0) , d_U_ZK_Soll);
        d_U_ZK_Soll_Quadr     <= to_signed( resize(i_U_ZK_Soll_Quadr, 20, 0) , d_U_ZK_Soll_Quadr);
        d_U_ZK       <= to_signed( resize(i_U_ZK, 10, 0) , d_U_ZK);
        d_U_ZK_Quadr     <= to_signed( resize(i_U_ZK_Quadr, 20, 0) , d_U_ZK_Quadr);
        d_e_U_ZK     <= to_signed( resize(i_e_U_ZK, 20, 0) , d_e_U_ZK);
        d_e_AWU_U_ZK     <= to_signed( resize(i_e_AWU_U_ZK, 20, 0) , d_e_AWU_U_ZK);
        d_i_d_Soll     <= to_signed( resize(i_i_d_Soll, 10, 0) , d_i_d_Soll);
        
    end if;
end process resize_process;


end Debug;
