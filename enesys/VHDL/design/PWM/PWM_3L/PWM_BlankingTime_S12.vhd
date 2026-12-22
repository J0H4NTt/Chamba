----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.08.2022 13:51:39
-- Design Name: 
-- Module Name: PWM_BlankingTime_S12 - Behavioral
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

entity PWM_BlankingTime_S12 is
    Generic (
        G_DELAY_COUNTS : integer range 0 to 1023 := 100     -- Wechselsperrzeit in Takten 
    );
Port (
    i_clk                : in STD_LOGIC; -- 100 MHz
    i_delay_counts       : in integer range 0 to 1023; -- Anzahl der Verzögerungen bezogen auf i_clk_100MHz
    i_Sa12               : in STD_LOGIC_VECTOR (3 downto 0); -- S12 Schaltsignale für Strang a
    i_Sb12               : in STD_LOGIC_VECTOR (3 downto 0); -- S12 Schaltsignale für Strang b
    i_Sc12               : in STD_LOGIC_VECTOR (3 downto 0);  -- S12 Schaltsignale für Strang c    
    o_Sa12_BT            : out STD_LOGIC_VECTOR (3 downto 0); -- S12 Schaltsignale für Strang a mit WSZ versehen
    o_Sb12_BT            : out STD_LOGIC_VECTOR (3 downto 0); -- S12 Schaltsignale für Strang b mit WSZ versehen
    o_Sc12_BT            : out STD_LOGIC_VECTOR (3 downto 0)  -- S12 Schaltsignale für Strang c mit WSZ versehen    
   );
end PWM_BlankingTime_S12;

architecture Behavioral of PWM_BlankingTime_S12 is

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
	i_IGBT_signal      => i_Sa12(0),
	o_IGBT_signal_BT   => o_Sa12_BT(0)
);

S2_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sa12(1),
	o_IGBT_signal_BT   => o_Sa12_BT(1)
);

S3_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sa12(2),
	o_IGBT_signal_BT   => o_Sa12_BT(2)
);

S4_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sa12(3),
	o_IGBT_signal_BT   => o_Sa12_BT(3)
);

-- Strang 2
S5_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sb12(0),
	o_IGBT_signal_BT   => o_Sb12_BT(0)
);

S6_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sb12(1),
	o_IGBT_signal_BT   => o_Sb12_BT(1)
);

S7_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sb12(2),
	o_IGBT_signal_BT   => o_Sb12_BT(2)
);

S8_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sb12(3),
	o_IGBT_signal_BT   => o_Sb12_BT(3)
);

-- Strang 3
S9_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sc12(0),
	o_IGBT_signal_BT   => o_Sc12_BT(0)
);

S10_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sc12(1),
	o_IGBT_signal_BT   => o_Sc12_BT(1)
);

S11_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sc12(2),
	o_IGBT_signal_BT   => o_Sc12_BT(2)
);

S12_PWM_BlankingTime : PWM_BlankingTime
Generic map (
    G_DELAY_COUNTS => G_DELAY_COUNTS 
)
  Port map (
	i_clk_100MHz       => i_clk,
	i_IGBT_signal      => i_Sc12(3),
	o_IGBT_signal_BT   => o_Sc12_BT(3)
);



end Behavioral;
