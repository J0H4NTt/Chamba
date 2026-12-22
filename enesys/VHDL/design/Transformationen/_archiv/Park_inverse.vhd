----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 10.09.2017 21:31:29
-- Design Name: 
-- Module Name: Park_inverse - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: perform inverse park transformations in sfixed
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
use IEEE.NUMERIC_STD.ALL;
use ieee.fixed_pkg.all;


library UNISIM;
use UNISIM.VComponents.all;

-- Details:
-- This component is using CORDIC, an IP core, to calculate the sine and cosine of several values for the input phase gamma (ã).
-- The input data to the core are in 3QN format, 8 bit, and output results are in 2QN format, 8bit.
-- For debugging this component outputs a sin signal of range -1000 to 1000 with frequency of 50 Hz.
-- For Task 21 the input phase gamma is input from the 1phEPLL component.

-- Version taken from V6.5_1phEPLL_CC

entity Park_inverse is
 port(
   i_Clk                        : in std_logic;
   i_sig_d, i_sig_q             : in sfixed (10 downto -13);
   o_sig_a, o_sig_b, o_sig_c    : out sfixed (10 downto -13);
   i_gamma                      : in integer range 0 to 8191
 );
end Park_inverse;

architecture STRUCTURE of Park_inverse is

-- ################################################################################################
-- component declaration

component cordic_sincos
 port(
   aclk : IN STD_LOGIC;
   s_axis_phase_tvalid : IN STD_LOGIC;
   s_axis_phase_tdata : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
   m_axis_dout_tvalid : OUT STD_LOGIC;
   m_axis_dout_tdata : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
 );
end component;

-- ################################################################################################
-- signal declaration

-- CORDIC
type   t_sincos_ctrl is(s_idle, s_enable);
signal sincos_ctrl : t_sincos_ctrl := s_idle;
signal validout : std_logic := '0';
signal validin : std_logic := '0';
signal dataout_slv : std_logic_vector (31 downto 0);
signal datain_slv : std_logic_vector (15  downto 0) := (others => '0');

signal sin_int, cos_int : integer range -32768 to 32767; -- 16 bit
signal sin_sf, cos_sf : sfixed (10 downto -13);


-- Calculation
signal sig_d_sf, sig_q_sf : sfixed (10 downto -13);
signal sig_a_int, sig_b_int, sig_c_int : integer range -8192 to 8191 := 0;


signal alpha_sf, beta_sf : sfixed (10 downto -13);
signal sig_a_sf, sig_b_sf, sig_c_sf : sfixed (10 downto -13);

signal c_sqrt3by2 : sfixed (0 downto -13); -- 0 downto -32 would be sufficent. Any problems in further calculation?

signal gamma_int : integer range 0 to 8291:= 0; -- 13 bit integer

-- ################################################################################################
-- component instantiation
begin
  
sincos_16bit_2 : cordic_sincos
port map
(
    aclk => i_Clk,
    s_axis_phase_tvalid => validin,
    s_axis_phase_tdata => datain_slv,
    m_axis_dout_tvalid => validout,
    m_axis_dout_tdata => dataout_slv
);
   
-- ################################################################################################
-- signal assignment
 
-- inputs
sig_d_sf <= i_sig_d;
sig_q_sf <= i_sig_q;


-- split cordic result
sin_int <= to_integer(signed(dataout_slv(31 downto 16)));
cos_int <= to_integer(signed(dataout_slv(15 downto  0)));

-- convert to sfixed
sin_sf <= resize(to_sfixed(sin_int, 15, -32)/16384, 10, -13);
cos_sf <= resize(to_sfixed(cos_int, 15, -32)/16384, 10, -13);

-- constant sqrt(3)/2
c_sqrt3by2 <= to_sfixed(0.86602540378, c_sqrt3by2);
  

-- write outputs
o_sig_a <= sig_a_sf;
o_sig_b <= sig_b_sf;
o_sig_c <= sig_c_sf;

-- ################################################################################################
-- process

  p_coordinate_transf : process (i_Clk) is
    
    variable v_validin_flag, v_validout_flag : std_logic := '0';
    variable v_gamma_temp : integer := 0;       
    variable v_clk_cntr : integer := 0;         -- counts the clock cycles in order to sample gamma
    constant c_t_sample : integer := 4000;   -- sampling time of gamma in nanoseconds *** important: minimum is 2625 ns due to the latency of the core ***
    constant c_sample_to_clk : integer := 32; --c_t_sample / 125;   -- depending on the sampling time, the clock cycles are calculated 
    constant c_pi : integer := 3216;      -- pi converted with 2^10. Why not 3217?
    constant c_2pi : integer := 6433;     -- 2pi converted with 2^10. Why not 6434?
   
   begin
  
     if rising_edge(i_Clk) then
     
       v_clk_cntr := v_clk_cntr + 1;
       case sincos_ctrl is
 
         when s_idle =>         
           if v_clk_cntr = c_sample_to_clk then    -- for example every 1 ms 8000 clock cycles have passed ( 1 ms / 125 ns = 8000 )
             sincos_ctrl <= s_enable;     -- prepare the signal to be enabled at the next clock cycle
--             v_time_cntr := v_time_cntr + 1;
--             if v_time_cntr = c_gamma_ranges then v_time_cntr := 0; end if;
--             v_gamma_temp := (10 * v_time_cntr * c_t_sample) / (10**6);   -- 314 * n nanoseconds * 32
             v_gamma_temp := i_gamma;
             if v_gamma_temp > c_pi then
                gamma_int <= v_gamma_temp - c_2pi;
            else
                gamma_int <= v_gamma_temp;
            end if;           
             v_clk_cntr := 0;
           else         
           
            alpha_sf <= resize( (cos_sf*sig_d_sf - sin_sf*sig_q_sf), 10, -13); -- 14bit * 16bit + 14bit * 16bit = 31bit
            beta_sf  <= resize( (sin_sf*sig_d_sf + cos_sf*sig_q_sf), 10, -13);
            


           end if;
           
         when s_enable =>  
           if validin = '0' and v_validin_flag = '0' then
             validin <= '1';
           elsif validin = '1' and v_validin_flag = '0' then
             datain_slv <= std_logic_vector(to_signed(gamma_int, 13) & "000" ); -- VK: add three last bits with zeros, no multiplication needed
             v_validin_flag := '1';
           elsif v_validin_flag = '1' and validout = '0' and v_validout_flag = '0' then
             validin <= '0';
           elsif validout = '1' then
             v_validout_flag := '1';
           elsif v_validout_flag = '1' then
             if validout = '0' then
               v_validin_flag := '0'; 
               v_validout_flag := '0';
               sincos_ctrl <= s_idle;
             end if;   
           end if;
           
         when others =>
           sincos_ctrl <= s_idle;
       end case;
  
     end if;
  
  end process p_coordinate_transf;
  
  
  p_clark_inv : process (i_Clk) is
    begin
      
      if rising_edge(i_Clk) then
        sig_a_sf <= alpha_sf;        
        sig_b_sf <= resize( - (alpha_sf / 2) + (beta_sf * c_sqrt3by2), 10, -13);
        sig_c_sf <= resize( - (alpha_sf / 2) - (beta_sf * c_sqrt3by2), 10, -13);
      end if;
    
    end process p_clark_inv;
    
end STRUCTURE;
