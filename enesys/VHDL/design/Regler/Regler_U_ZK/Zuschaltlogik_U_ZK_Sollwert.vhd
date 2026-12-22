----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 28.04.2022 10:55:46
-- Design Name: 
-- Module Name: Zuschaltlogik_U_ZK_Sollwert - Behavioral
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

entity Zuschaltlogik_U_ZK_Sollwert is
Generic (
	signal_from		: integer;
	signal_downto	: integer
	--Wartezeit_max : integer --Maximalwert fuer Zeit wo der Sollwert auf Startwert des Istwerts gehalten wird -> 100000*0,1 ms = 10 s
);
Port ( 
i_clk   : in std_logic;
i_Start : in std_logic;
--i_Wartezeit : in integer range 0 to Wartezeit_max;
i_Trigger : in  STD_LOGIC;
i_Istwert: in sfixed (signal_from downto signal_downto);
i_Sollwert: in sfixed (signal_from downto signal_downto);
--i_Offset : in sfixed (signal_from downto signal_downto);
o_Sollwert: out sfixed (signal_from downto signal_downto);
o_Fertig  : out STD_LOGIC;
o_Zuschaltprozess_Aktiv : out STD_LOGIC
);
end Zuschaltlogik_U_ZK_Sollwert;

architecture Behavioral of Zuschaltlogik_U_ZK_Sollwert is

--component Sample_Hold_one_Comp_mit_Offset is
--Generic (
--	signal_from		: integer;
--	signal_downto	: integer
--);
--Port ( 
--i_clk   : in std_logic;
--i_Start : in  STD_LOGIC;
--i_Trigger : in  STD_LOGIC;
--i_signal: in sfixed (signal_from downto signal_downto);
--i_Offset : in sfixed (signal_from downto signal_downto);
--o_signal: out sfixed (signal_from downto signal_downto);
--o_Fertig  : out STD_LOGIC
--);
--end component;

component Zeitgesteuertes_Latch is
Generic(
    Anzahl_Takte_Rampe_max : integer --Maximalwert fuer Zeit die Latch 1 sein kann -> 10000*0,1 ms = 1 s
);
Port(
  i_clk     : in std_logic;
  i_Anzahl_Takte_Rampe : in integer range 0 to Anzahl_Takte_Rampe_max; -- Zeit die Latch nach Aktivierung aktiv ist i_Anzahl_Takte_Rampe*0,1 ms (5kHz Taktfrequenz)
  i_Start   : in std_logic; --Frequenz von i_Start legt fest wie schnell die Rampe hochgezahlt wird (5kHz Taktfrequenz -> Alle 1/(2*5000)=0,1 ms ein Wert
  i_Start_Latch : in std_logic;
  o_Latch_Aktiv : out std_logic; -- 1 waehrend Rampe hochzaehlt, Null sonst
  o_Fertig   : out std_logic
);
end component;

component Multiport_Switch_2_Werte is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Auswahl : in std_logic; --Wert 0 -> Signal 1 durchleiten, Wert 1 -> Signal 2 durchleiten, 
    i_signal_in_1 : in sfixed (signal_from downto signal_downto);
    i_signal_in_2 : in sfixed (signal_from downto signal_downto);
    o_signal_out : out sfixed (signal_from downto signal_downto);
    o_Fertig  : out STD_LOGIC
);
end component;

signal r_Istwert_SH: sfixed (signal_from downto signal_downto) := (others => '0');

signal r_Latch_Aktiv : STD_LOGIC := '0';

signal r_Sollwert_MS : sfixed (signal_from downto signal_downto) := (others => '0');

signal r_Fertig_SH : STD_LOGIC := '0';
signal r_Fertig_Latch : STD_LOGIC := '0';
signal r_Fertig_Switch : STD_LOGIC := '0';


begin

--SH_Istwert : Sample_Hold_one_Comp_mit_Offset
--Generic map (
--	signal_from		=> signal_from,
--	signal_downto	=> signal_downto
--)
--Port map ( 
--i_clk   => i_clk,
--i_Start => i_Start,
--i_Trigger => i_Trigger,
--i_signal => i_Istwert,
--i_Offset => i_Offset,
--o_signal => r_Istwert_SH,
--o_Fertig => r_Fertig_SH -- Nicht verwendet, da nur einmal bei Trigger ausfuehrt
--);

Zeitg_Latch : Zeitgesteuertes_Latch
Generic map (
    Anzahl_Takte_Rampe_max => 8 --Wartezeit_max --Maximalwert fuer Zeit die Latch 1 sein kann -> 10000*0,1 ms = 1 s
)
Port map (
  i_clk => i_clk,
  i_Anzahl_Takte_Rampe => 0, --i_Wartezeit, -- Zeit die Latch nach Aktivierung aktiv ist i_Anzahl_Takte_Rampe*0,1 ms (5kHz Taktfrequenz)
  i_Start => i_Start,  --Frequenz von i_Start legt fest wie schnell die Rampe hochgezahlt wird (5kHz Taktfrequenz -> Alle 1/(2*5000)=0,1 ms ein Wert
  i_Start_Latch => i_Trigger,
  o_Latch_Aktiv => r_Latch_Aktiv, -- 1 waehrend Rampe hochzaehlt, Null sonst
  o_Fertig => r_Fertig_Latch
);

Switch : Multiport_Switch_2_Werte
Generic map (
	signal_from		=>  10,
	signal_downto	=> -13
)
Port map ( 
    i_clk => i_clk,
    i_Start => r_Fertig_Latch,--r_Fertig_SH_Latch,
    i_Auswahl => r_Latch_Aktiv,
    i_signal_in_1 => i_Sollwert,
    i_signal_in_2 => i_Istwert, --r_Istwert_SH,
    o_signal_out => r_Sollwert_MS,
    o_Fertig  => r_Fertig_Switch
);

o_Sollwert <= r_Sollwert_MS;
o_Fertig <= r_Fertig_Switch;
o_Zuschaltprozess_Aktiv <= r_Latch_Aktiv;

end Behavioral;
