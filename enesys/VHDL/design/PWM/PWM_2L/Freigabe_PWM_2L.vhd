----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Jan Goericke
-- 
-- Create Date: 02.05.2024
-- Design Name: 
-- Module Name: Feigabe PWM Signale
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Freigabe_PWM_2L is
  Port (
	i_clk_100MHz       : in STD_LOGIC; -- 100 MHz clock
	i_freigabe     : in STD_LOGIC; -- PWM starten (i_halt_ctrl=0) oder PWM stoppen und Ventile auf Null ziehen (i_halt_ctrl=1)
           i_Sa6                : in STD_LOGIC_VECTOR (1 downto 0); --Schaltsignale Eingang fuer Strang A
           i_Sb6                : in STD_LOGIC_VECTOR (1 downto 0); --Schaltsignale Eingang fuer Strang B
           i_Sc6                : in STD_LOGIC_VECTOR (1 downto 0); --Schaltsignale Eingang fuer Strang C
   o_SHa, o_SLa         : out std_logic; --Ausgabe Schaltworte IGBTs Phase a
   o_SHb, o_SLb         : out std_logic; --Ausgabe Schaltworte IGBTs Phase b
   o_SHc, o_SLc         : out std_logic --Ausgabe Schaltworte IGBTs Phase c 
);
end Freigabe_PWM_2L;

architecture Behavioral of Freigabe_PWM_2L is

signal r_SHa : STD_LOGIC;
signal r_SLa : STD_LOGIC;
signal r_SHb : STD_LOGIC;
signal r_SLb : STD_LOGIC;
signal r_SHc : STD_LOGIC;
signal r_SLc : STD_LOGIC;

signal r_Sa6 : STD_LOGIC_VECTOR(1 downto 0);
signal r_Sb6 : STD_LOGIC_VECTOR(1 downto 0);
signal r_Sc6 : STD_LOGIC_VECTOR(1 downto 0);



begin

r_Sa6 <= i_Sa6;
r_Sb6 <= i_Sb6;
r_Sc6 <= i_Sc6;

Freigabe : process (i_clk_100MHz)
begin
    if rising_edge (i_clk_100MHz) then
	if i_freigabe = '1' then
	r_SHa <= '0';
	r_SLa <= '0';	
	r_SHb <= '0';
	r_SLb <= '0';
	r_SHc <= '0';
	r_SLc <= '0';
else
	r_SHa <= r_Sa6(0);
	r_SLa <= r_Sa6(1);	
	r_SHb <= r_Sb6(0);
	r_SLb <= r_Sb6(1);
	r_SHc <= r_Sc6(0);
	r_SLc <= r_Sc6(1);	
end if;
end if;
end process;

	o_SHa <= r_SHa;
	o_SLa <= r_SLa;	
	o_SHb <= r_SHb;
	o_SLb <= r_SLb;
	o_SHc <= r_SHc;
	o_SLc <= r_SLc;

end Behavioral;


