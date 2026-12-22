----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.07.2022 17:09:22
-- Design Name: 
-- Module Name: Medianfilter_Eingaenge - Structural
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

entity Medianfilter_Eingaenge is
Generic(
    anzahl_zaehlende_Bits : integer := 5 --Ungerade Zahl benoetigt
);
Port(
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Reset : in std_logic;

    i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
    i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
    o_dig_FPGA_gef       : out STD_LOGIC_VECTOR(9 downto 0);
    o_ext_failure_gef    : out STD_LOGIC_VECTOR(5 downto 0);
    
    o_Fertig : out std_logic
);
end Medianfilter_Eingaenge;

architecture Structural of Medianfilter_Eingaenge is

component Medianrauschfilter_Digital is
Generic(
    anzahl_zaehlende_Bits : integer --Ungerade Zahl benoetigt
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Reset : in std_logic;
    
    i_dig_signal   : in std_logic;
    o_dig_signal : out std_logic;
    
    o_Fertig : out std_logic
);
end component;

component SR_latch_sum_16 is
  Port ( 
  i_clk : in std_logic;
  i_S1  : in std_logic;
  i_S2  : in std_logic;
  i_S3  : in std_logic;
  i_S4  : in std_logic;
  i_S5  : in std_logic;
  i_S6  : in std_logic;
  i_S7  : in std_logic;
  i_S8  : in std_logic;
  i_S9  : in std_logic;
  i_S10  : in std_logic;
  i_S11  : in std_logic;
  i_S12  : in std_logic;
  i_S13  : in std_logic;
  i_S14  : in std_logic;
  i_S15  : in std_logic;
  i_S16  : in std_logic;
  o_Q   : out std_logic
  );
end component;

signal r_Fertig_0, r_Fertig_1, r_Fertig_2, r_Fertig_3, r_Fertig_4, r_Fertig_5, r_Fertig_6, r_Fertig_7, r_Fertig_8, r_Fertig_9 : std_logic := '0';
signal r_Fertig_10, r_Fertig_11, r_Fertig_12, r_Fertig_13, r_Fertig_14, r_Fertig_15 : std_logic := '0';

begin

Filter_0 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(0),
    o_dig_signal => o_dig_FPGA_gef(0),
    o_Fertig => r_Fertig_0
);

Filter_1 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(1),
    o_dig_signal => o_dig_FPGA_gef(1),
    o_Fertig => r_Fertig_1
);

Filter_2 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(2),
    o_dig_signal => o_dig_FPGA_gef(2),
    o_Fertig => r_Fertig_2
);

Filter_3 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(3),
    o_dig_signal => o_dig_FPGA_gef(3),
    o_Fertig => r_Fertig_3
);

Filter_4 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(4),
    o_dig_signal => o_dig_FPGA_gef(4),
    o_Fertig => r_Fertig_4
);

Filter_5 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(5),
    o_dig_signal => o_dig_FPGA_gef(5),
    o_Fertig => r_Fertig_5
);

Filter_6 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(6),
    o_dig_signal => o_dig_FPGA_gef(6),
    o_Fertig => r_Fertig_6
);

Filter_7 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(7),
    o_dig_signal => o_dig_FPGA_gef(7),
    o_Fertig => r_Fertig_7
);

Filter_8 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(8),
    o_dig_signal => o_dig_FPGA_gef(8),
    o_Fertig => r_Fertig_8
);

Filter_9 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_dig_FPGA(9),
    o_dig_signal => o_dig_FPGA_gef(9),
    o_Fertig => r_Fertig_9
);

Filter_10 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_ext_failure(0),
    o_dig_signal => o_ext_failure_gef(0),
    o_Fertig => r_Fertig_10
);

Filter_11 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_ext_failure(1),
    o_dig_signal => o_ext_failure_gef(1),
    o_Fertig => r_Fertig_11
);

Filter_12 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_ext_failure(2),
    o_dig_signal => o_ext_failure_gef(2),
    o_Fertig => r_Fertig_12
);

Filter_13 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_ext_failure(3),
    o_dig_signal => o_ext_failure_gef(3),
    o_Fertig => r_Fertig_13
);

Filter_14 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_ext_failure(4),
    o_dig_signal => o_ext_failure_gef(4),
    o_Fertig => r_Fertig_14
);

Filter_15 : Medianrauschfilter_Digital
Generic map (
    anzahl_zaehlende_Bits => anzahl_zaehlende_Bits --Ungerade Zahl benoetigt
)
Port map ( 
    i_clk   => i_clk,
    i_Start => i_Start,
    i_Reset => i_Reset,
    i_dig_signal => i_ext_failure(5),
    o_dig_signal => o_ext_failure_gef(5),
    o_Fertig => r_Fertig_15
);

Sammlung_Fertig_Signale : SR_Latch_Sum_16
  Port map ( 
    i_Clk => i_Clk,
	i_S1  => r_Fertig_0,
	i_S2  => r_Fertig_1,
	i_S3  => r_Fertig_2,
	i_S4  => r_Fertig_3,
	i_S5 => r_Fertig_4,
	i_S6 => r_Fertig_5,
	i_S7 => r_Fertig_6,
	i_S8 => r_Fertig_7,
	i_S9 => r_Fertig_8,
	i_S10 => r_Fertig_9,
	i_S11 => r_Fertig_10,
	i_S12 => r_Fertig_11,
	i_S13 => r_Fertig_12,
	i_S14 => r_Fertig_13,
	i_S15 => r_Fertig_14,
	i_S16 => r_Fertig_15,
	o_Q => o_Fertig
  );


end Structural;
