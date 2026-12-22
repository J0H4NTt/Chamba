----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Siepelmeyer
-- 
-- Create Date: 26.01.2022 12:53:17
-- Design Name: 
-- Module Name: debug_SignalKonditionierung_ESR - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: SKT fuer Einspeisung Netzemulator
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

entity debug_SignalKonditionierung_ESR is
port ( -- Signale 1:1 zu den Ausgängen der Signalkonditionierung
    i_clk       : in std_logic;
    i_I_RN_1    : in sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters             
    i_I_RN_2    : in sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters             
    i_I_RN_3    : in sfixed (10 downto -13); -- Netzströme des (Rotor)-Umrichters             
    i_I_C_1     : in sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter - Strang!
    i_I_C_2     : in sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter                
    i_I_C_3     : in sfixed (10 downto -13); -- Kondensatorstrom im LCL-Filter                                                
    i_U_UN_12   : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_UN_23   : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_UN_31   : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_ZK      : in sfixed (10 downto -13); -- Spannung am ZK-Kondensator 1 = TOP (???)
    i_U_UN_EG_12 : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_UN_EG_23 : in sfixed (10 downto -13); -- verkettete Spannung im Untersuchungsnetz = PCC
    i_U_UN_EG_31 : in sfixed (10 downto -13) -- verkettete Spannung im Untersuchungsnetz = PCC        
    );
end debug_SignalKonditionierung_ESR;

architecture Behavioral of debug_SignalKonditionierung_ESR is




signal d_I_RN_1     : integer range -8192 to 8191 := 0;
signal d_I_RN_2     : integer range -8192 to 8191 := 0;
signal d_I_RN_3     : integer range -8192 to 8191 := 0;
signal d_I_C_1      : integer range -8192 to 8191 := 0;
signal d_I_C_2      : integer range -8192 to 8191 := 0;
signal d_I_C_3      : integer range -8192 to 8191 := 0;
signal d_U_UN_12    : integer range -8192 to 8191 := 0;
signal d_U_UN_23    : integer range -8192 to 8191 := 0;
signal d_U_UN_31    : integer range -8192 to 8191 := 0;
signal d_U_ZK     : integer range -8192 to 8191 := 0;
signal d_U_UN_EG_12    : integer range -8192 to 8191 := 0;
signal d_U_UN_EG_23    : integer range -8192 to 8191 := 0;
signal d_U_UN_EG_31    : integer range -8192 to 8191 := 0;


-- sfixed Multiplikatoren mit : Vorkomma=integer-range; Nachkomma: 0
signal mult_10  : sfixed (5 downto 0) := to_sfixed(10, 5, 0);


attribute mark_debug : string;

attribute mark_debug of d_I_RN_1   : signal is "true";
attribute mark_debug of d_I_RN_2   : signal is "true";
attribute mark_debug of d_I_RN_3   : signal is "true";
attribute mark_debug of d_I_C_1    : signal is "true";
attribute mark_debug of d_I_C_2    : signal is "true";
attribute mark_debug of d_I_C_3    : signal is "true";
attribute mark_debug of d_U_UN_12  : signal is "true";
attribute mark_debug of d_U_UN_23  : signal is "true";
attribute mark_debug of d_U_UN_31  : signal is "true";
attribute mark_debug of d_U_ZK   : signal is "true";
attribute mark_debug of d_U_UN_EG_12  : signal is "true";
attribute mark_debug of d_U_UN_EG_23  : signal is "true";
attribute mark_debug of d_U_UN_EG_31  : signal is "true";
--attribute mark_debug of d_U_M      : signal is "true";
--attribute mark_debug of d_U_N      : signal is "true";
--attribute mark_debug of d_U_x_x    : signal is "true";


begin

p_debug : process(i_clk)
begin
    if rising_edge(i_clk) then
    d_I_RN_1   <= to_integer( resize( mult_10 * i_I_RN_1   , 14 ,0));
    d_I_RN_2   <= to_integer( resize( mult_10 * i_I_RN_2   , 14 ,0));
    d_I_RN_3   <= to_integer( resize( mult_10 * i_I_RN_3   , 14 ,0));
    d_I_C_1    <= to_integer( resize( mult_10 * i_I_C_1    , 14 ,0));
    d_I_C_2    <= to_integer( resize( mult_10 * i_I_C_2    , 14 ,0));
    d_I_C_3    <= to_integer( resize( mult_10 * i_I_C_3    , 14 ,0));
    d_U_UN_12  <= to_integer( resize( mult_10 * i_U_UN_12  , 14 ,0));
    d_U_UN_23  <= to_integer( resize( mult_10 * i_U_UN_23  , 14 ,0));
    d_U_UN_31  <= to_integer( resize( mult_10 * i_U_UN_31  , 14 ,0));
    d_U_ZK     <= to_integer( resize( mult_10 * i_U_ZK   , 14 ,0));
    d_U_UN_EG_12  <= to_integer( resize( mult_10 * i_U_UN_EG_12  , 14 ,0));
    d_U_UN_EG_23  <= to_integer( resize( mult_10 * i_U_UN_EG_23  , 14 ,0));
    d_U_UN_EG_31  <= to_integer( resize( mult_10 * i_U_UN_EG_31  , 14 ,0));
 
end if;
    
end process;


end Behavioral;
