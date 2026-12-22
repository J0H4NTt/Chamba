----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.08.2022 13:51:39
-- Design Name: 
-- Module Name: PWM_BlankingTime_S6 - Behavioral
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

entity PWM_BlankingTime_S6 is
  Generic (
    G_DELAY_COUNTS   : integer range 0 to 1023 := 100       -- Wechselsperrzeit in Takten
  );
Port (
    i_clk                : in STD_LOGIC; -- 100 MHz
    i_Sa6                : in STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang a
    i_Sb6                : in STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang b
    i_Sc6                : in STD_LOGIC_VECTOR (1 downto 0);  -- S12 Schaltsignale für Strang c    
    o_Sa6_BT             : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang a mit WSZ versehen
    o_Sb6_BT             : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang b mit WSZ versehen
    o_Sc6_BT             : out STD_LOGIC_VECTOR (1 downto 0)  -- S12 Schaltsignale für Strang c mit WSZ versehen  
   );
end PWM_BlankingTime_S6;

architecture Behavioral of PWM_BlankingTime_S6 is

component PWM_BlankingTime is
  Generic (
    G_DELAY_COUNTS   : integer range 0 to 1023 := 100       -- Wechselsperrzeit in Takten
  );
  Port (
    i_clk_100MHz     : in  STD_LOGIC;                       -- 100 MHz clock
    i_IGBT_signal    : in  STD_LOGIC;                       -- Schaltsignal fuer IGBT
    o_IGBT_signal_BT : out STD_LOGIC                        -- Schaltsignal mit Blanking Time
  );
end component;

begin

-- Strang 1
S1_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sa6(0),
	o_IGBT_signal_BT   => o_Sa6_BT(0)
);

S2_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sa6(1),
	o_IGBT_signal_BT   => o_Sa6_BT(1)
);



-- Strang 2
S3_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sb6(0),
	o_IGBT_signal_BT   => o_Sb6_BT(0)
);

S4_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sb6(1),
	o_IGBT_signal_BT   => o_Sb6_BT(1)
);

-- Strang 3
S5_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sc6(0),
	o_IGBT_signal_BT   => o_Sc6_BT(0)
);

S6_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sc6(1),
	o_IGBT_signal_BT   => o_Sc6_BT(1)
);




end Behavioral;
