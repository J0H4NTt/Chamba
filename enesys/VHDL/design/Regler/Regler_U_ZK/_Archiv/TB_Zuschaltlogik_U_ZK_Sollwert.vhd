----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.04.2022 14:58:13
-- Design Name: 
-- Module Name: TB_Zuschaltlogik_U_ZK_Sollwert - Testbench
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

entity TB_Zuschaltlogik_U_ZK_Sollwert is
--  Port ( );
end TB_Zuschaltlogik_U_ZK_Sollwert;

architecture Testbench of TB_Zuschaltlogik_U_ZK_Sollwert is

component Zuschaltlogik_U_ZK_Sollwert is
Generic (
	signal_from		: integer;
	signal_downto	: integer;
	Wartezeit_max : integer --Maximalwert fuer Zeit wo der Sollwert auf Startwert des Istwerts gehalten wird -> 100000*0,1 ms = 10 s
);
Port ( 
i_clk   : in std_logic;
i_Start : in std_logic;
i_Wartezeit : in integer range 0 to Wartezeit_max;
i_Trigger : in  STD_LOGIC;
i_Istwert: in sfixed (signal_from downto signal_downto);
i_Sollwert: in sfixed (signal_from downto signal_downto);
i_Offset : in sfixed (signal_from downto signal_downto);
o_Sollwert: out sfixed (signal_from downto signal_downto);
o_Fertig  : out STD_LOGIC
);
end component;

signal i_clk : STD_LOGIC := '0';
signal i_Start : STD_LOGIC := '0';
signal i_Reset : STD_LOGIC := '0';
signal i_U_ZK : sfixed (10 downto -13) := (others => '0');
signal i_U_ZK_Soll : sfixed (10 downto -13) := (others => '0');
signal i_Offset : sfixed (10 downto -13) := (others => '0');

signal r_U_ZK_Soll : sfixed (10 downto -13) := (others => '0');
signal r_Fertig_Zuschaltlogik_U_ZK : STD_LOGIC := '0';

begin

i_clk <= not i_clk after 5 ns;
--i_Reset <= '1' after 400 ns, '0' after 600 ns, '1' after 3000 ns, '0' after 3200 ns;
i_Reset <= '1' after 100 ms, '0' after 101 ms, '1' after 300 ms, '0' after 301 ms;

i_Offset <= to_sfixed(-2,10,-13);

--i_U_ZK_Soll <= to_sfixed(100,10,-13);
--i_U_ZK <= to_sfixed(10,10,-13);

Testbench : process
variable v_U_ZK : sfixed(10 downto -13) := to_sfixed(0,10,-13);
variable v_U_ZK_Soll : sfixed(10 downto -13) := to_sfixed(100,10,-13);
begin
    v_U_ZK := resize(v_U_ZK+to_sfixed(0.01,10,-13), v_U_ZK);
    v_U_ZK_Soll := resize(v_U_ZK_Soll-to_sfixed(0.01,10,-13), v_U_ZK_Soll);
    wait for 1 us;
    i_U_ZK <= v_U_ZK;
    i_U_ZK_Soll <= v_U_ZK_Soll;
    wait for 1 us;
    i_Start <= '1';
    wait for 1 us;
    i_Start <= '0';
    wait for 97 us;
end process;


Zuschaltlogik : Zuschaltlogik_U_ZK_Sollwert
Generic map (
	signal_from		=> 10,
	signal_downto	=> -13,
	Wartezeit_max => 100000
)
Port map ( 
i_clk   => i_Clk,
i_Start => i_Start,
i_Wartezeit => 1000, --100ms
i_Trigger => i_Reset,
i_Istwert => i_U_ZK,
i_Sollwert => i_U_ZK_Soll,
i_Offset => i_Offset,
o_Sollwert => r_U_ZK_Soll,
o_Fertig => r_Fertig_Zuschaltlogik_U_ZK
);


end Testbench;
