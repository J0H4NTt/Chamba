----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.02.2022 15:01:38
-- Design Name: 
-- Module Name: SR_latch_sum_11 - Behavioral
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

entity SR_latch_sum_16 is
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
end SR_latch_sum_16;

architecture Behavioral of SR_latch_sum_16 is

-- Zustandsautomat
type state_type is ( S_WARTE_S_HIGH,
                     S_WARTE_S_LOW
                    );
signal state, next_state : state_type := S_WARTE_S_HIGH;

signal r_s1_ist : std_logic := '0';
signal r_s2_ist : std_logic := '0';
signal r_s3_ist : std_logic := '0';
signal r_s4_ist : std_logic := '0';
signal r_s5_ist : std_logic := '0';
signal r_s6_ist : std_logic := '0';
signal r_s7_ist : std_logic := '0';
signal r_s8_ist : std_logic := '0';
signal r_s9_ist : std_logic := '0';
signal r_s10_ist : std_logic := '0';
signal r_s11_ist : std_logic := '0';
signal r_s12_ist : std_logic := '0';
signal r_s13_ist : std_logic := '0';
signal r_s14_ist : std_logic := '0';
signal r_s15_ist : std_logic := '0';
signal r_s16_ist : std_logic := '0';

signal r_s1_speicher : std_logic := '0';
signal r_s2_speicher : std_logic := '0';
signal r_s3_speicher : std_logic := '0';
signal r_s4_speicher : std_logic := '0';
signal r_s5_speicher : std_logic := '0';
signal r_s6_speicher : std_logic := '0';
signal r_s7_speicher : std_logic := '0';
signal r_s8_speicher : std_logic := '0';
signal r_s9_speicher : std_logic := '0';
signal r_s10_speicher : std_logic := '0';
signal r_s11_speicher : std_logic := '0';
signal r_s12_speicher : std_logic := '0';
signal r_s13_speicher : std_logic := '0';
signal r_s14_speicher : std_logic := '0';
signal r_s15_speicher : std_logic := '0';
signal r_s16_speicher : std_logic := '0';

signal r_speicher_und : std_logic := '0';
signal r_ist_or : std_logic := '0';

begin

r_speicher_und <= r_s1_speicher and r_s2_speicher and r_s3_speicher and r_s4_speicher and r_s5_speicher and r_s6_speicher and r_s7_speicher and r_s8_speicher and r_s9_speicher and r_s10_speicher and r_s11_speicher and r_s12_speicher and r_s13_speicher and r_s14_speicher and r_s15_speicher and r_s16_speicher;
r_ist_or <= r_s1_ist or r_s2_ist or r_s3_ist or r_s4_ist or r_s5_ist or r_s6_ist or r_s7_ist or r_s8_ist or r_s9_ist or r_s10_ist or r_s11_ist or r_s12_ist or r_s13_ist or r_s14_ist or r_s15_ist or r_s16_ist;

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
      state <= next_state;
      r_s1_ist <= i_S1;
      r_s2_ist <= i_S2;
      r_s3_ist <= i_S3;
      r_s4_ist <= i_S4;
      r_s5_ist <= i_S5;
      r_s6_ist <= i_S6;
      r_s7_ist <= i_S7;
      r_s8_ist <= i_S8;
      r_s9_ist <= i_S9;
      r_s10_ist <= i_S10;
      r_s11_ist <= i_S11;
      r_s12_ist <= i_S12;
      r_s13_ist <= i_S13;
      r_s14_ist <= i_S14;
      r_s15_ist <= i_S15;
      r_s16_ist <= i_S16;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_speicher_und, r_ist_or)
begin
  case (state) is
    when S_WARTE_S_HIGH =>
      if r_speicher_und = '1' then
        next_state <= S_WARTE_S_LOW;
      else
        next_state <= S_WARTE_S_HIGH;
      end if;
      
    when S_WARTE_S_LOW =>
      if r_ist_or = '0' then
        next_state <= S_WARTE_S_HIGH;
      else
        next_state <= S_WARTE_S_LOW;
      end if; 
  end case;
end process;

AUSGABE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_WARTE_S_HIGH =>
        --Speichervorgang
        if r_s1_ist = '1' then
            r_s1_speicher <= '1';
        end if;
        if r_s2_ist = '1' then
            r_s2_speicher <= '1';
        end if;
        if r_s3_ist = '1' then
            r_s3_speicher <= '1';
        end if;
        if r_s4_ist = '1' then
            r_s4_speicher <= '1';
        end if;
        if r_s5_ist = '1' then
            r_s5_speicher <= '1';
        end if;
        if r_s6_ist = '1' then
            r_s6_speicher <= '1';
        end if;
        if r_s7_ist = '1' then
            r_s7_speicher <= '1';
        end if;
        if r_s8_ist = '1' then
            r_s8_speicher <= '1';
        end if;
        if r_s9_ist = '1' then
            r_s9_speicher <= '1';
        end if;
        if r_s10_ist = '1' then
            r_s10_speicher <= '1';
        end if;
        if r_s11_ist = '1' then
            r_s11_speicher <= '1';
        end if;
        if r_s12_ist = '1' then
            r_s12_speicher <= '1';
        end if;
        if r_s13_ist = '1' then
            r_s13_speicher <= '1';
        end if;
        if r_s14_ist = '1' then
            r_s14_speicher <= '1';
        end if;
        if r_s15_ist = '1' then
            r_s15_speicher <= '1';
        end if;
        if r_s16_ist = '1' then
            r_s16_speicher <= '1';
        end if;
        --Ausgabe
        o_Q <= '0';
        
      when S_WARTE_S_LOW =>
        --Ausgabe
        o_Q <= '1';
        r_s1_speicher <= '0';
        r_s2_speicher <= '0';
        r_s3_speicher <= '0';
        r_s4_speicher <= '0';
        r_s5_speicher <= '0';
        r_s6_speicher <= '0';
        r_s7_speicher <= '0';
        r_s8_speicher <= '0';
        r_s9_speicher <= '0';
        r_s10_speicher <= '0';
        r_s11_speicher <= '0';
        r_s12_speicher <= '0';
        r_s13_speicher <= '0';
        r_s14_speicher <= '0';
        r_s15_speicher <= '0';
        r_s16_speicher <= '0';
        
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;



end Behavioral;
