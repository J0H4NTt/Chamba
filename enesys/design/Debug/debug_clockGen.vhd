----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke, Benedikt Spichartz
-- 
-- Create Date: 06.03.2017 18:41:39
-- Design Name: 
-- Module Name: debug_clockGen - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Generate lower frequency clocks. Input clk is 5MHz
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

-- creates multiple signals for debugging purposes. Based on i_clk = 5 MHz

entity debug_clockGen is
    Port (
           i_clk : in STD_LOGIC; -- 5 MHz!
           o_clk_1kHz : out STD_LOGIC;
           o_clk_10kHz : out STD_LOGIC;
           o_clk_50kHz : out STD_LOGIC;
           o_clk_100kHz : out STD_LOGIC;  
           o_clk_2_5MHz : out STD_LOGIC         
           );
end debug_clockGen;

architecture Debug of debug_clockGen is


signal r_counter_1k     : integer range 0 to 8191:= 0; -- 13 bit
signal r_outclk_1k      : std_logic := '1';

signal r_counter_10k    : integer range 0 to 511:= 0; -- 9 bit
signal r_outclk_10k     : std_logic := '1';

signal r_counter_50k    : integer range 0 to 127:= 0; -- 7 bit
signal r_outclk_50k     : std_logic := '1';

signal r_counter_100k   : integer range 0 to 63:= 0;  -- 6 bit
signal r_outclk_100k    : std_logic := '1';

signal r_outclk_2_5M      : std_logic := '1';



begin

o_clk_1kHz <= r_outclk_1k;
o_clk_10kHz <= r_outclk_10k;
o_clk_50kHz <= r_outclk_50k;
o_clk_100kHz <= r_outclk_100k;
o_clk_2_5MHz <= r_outclk_2_5M;


p1k : process(i_clk) -- 1 kHz sginal
begin
  if rising_edge(i_clk) then
    if r_counter_1k <= 4999 then
      r_counter_1k <= r_counter_1k+1;
    else
      r_counter_1k <= 1;
      r_outclk_1k <= '1';
    end if;
    if r_counter_1k = 2500 then
      r_outclk_1k <= '0';
    end if;
  end if;
end process p1k;



p10k : process(i_clk) -- 10 kHz sginal
begin
  if rising_edge(i_clk) then
    if r_counter_10k <= 499 then
      r_counter_10k <= r_counter_10k+1;
    else
      r_counter_10k <= 1;
      r_outclk_10k <= '1';
    end if;
    if r_counter_10k = 250 then
      r_outclk_10k <= '0';
    end if;
  end if;
end process p10k;


p50k : process(i_clk) -- 50 kHz sginal
begin
  if rising_edge(i_clk) then
    if r_counter_50k <= 99 then
      r_counter_50k <= r_counter_50k+1;
    else
      r_counter_50k <= 1;
      r_outclk_50k <= '1';
    end if;
    if r_counter_50k = 50 then
      r_outclk_50k <= '0';
    end if;
  end if;
end process p50k;


p100k : process(i_clk) -- 100 kHz sginal
begin
  if rising_edge(i_clk) then
    if r_counter_100k <= 49 then
      r_counter_100k <= r_counter_100k+1;
    else
      r_counter_100k <= 1;
      r_outclk_100k <= '1';
    end if;
    if r_counter_100k = 25 then
      r_outclk_100k <= '0';
    end if;
  end if;
end process p100k;


p1M : process(i_clk) -- 2.5 MHz sginal
begin
  if rising_edge(i_clk) then
    if r_outclk_2_5M = '1' then
      r_outclk_2_5M <= '0';
    else
      r_outclk_2_5M <= '1';
    end if;
  end if;
end process p1M;

end Debug;
