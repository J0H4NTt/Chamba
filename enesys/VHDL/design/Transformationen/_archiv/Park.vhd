----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Ch, modified by Vile Kipke
-- 
-- Create Date: 26.05.2017 14:22:24
-- Design Name: Park Transformation
-- Module Name: Park - Behavioral
-- Project Name: PI state control
-- Target Devices: 
-- Tool Versions: 
-- Description: perform park transformation in sfixed
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- cf. TODO
-- cf. Ch
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
library UNISIM;
use UNISIM.VComponents.all;

entity Park is
    Port ( 
            i_Clk : in STD_LOGIC;
            i_sig_a : in sfixed (10 downto -13); -- three-phase abc input signals
            i_sig_b : in sfixed (10 downto -13);
            i_sig_c : in sfixed (10 downto -13);
            i_gamma : in integer range 0 to 8191; -- input phase angle (SV-EPLL) theta^+
            -- outputs
            o_sig_d : out sfixed (10 downto -13);  -- dq signal components
            o_sig_q : out sfixed (10 downto -13)
            -- debugging
            --o_d_sfixed, o_q_sfixed, o_alpha_sfixed, o_beta_sfixed : out sfixed (15 downto -32)
    );
end Park;

architecture Behavioral of Park is
    
-- ################################################################################################
-- component declaration
component cordic_sincos
Port(
    aclk : IN STD_LOGIC;
    s_axis_phase_tvalid : IN STD_LOGIC;
    s_axis_phase_tdata : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
    m_axis_dout_tvalid : OUT STD_LOGIC;
    m_axis_dout_tdata : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
);
end component;


-- ################################################################################################
-- signal declaration

    
type type_sincos_ctrl is (s_idle, s_enable); -- own bool signal containing wether s_idle or s_enable
signal t_sincos_ctrl : type_sincos_ctrl := s_idle;

-- temporary signals for CORDIC
signal validin : std_logic := '0';
signal validout : std_logic := '0';
signal datain_slv : std_logic_vector (15  downto 0) := (others => '0');
signal dataout_slv : std_logic_vector (31 downto 0);
signal sin_int, cos_int : integer range -32768 to 32767;
signal sin_sf, cos_sf : sfixed (10 downto -13);
--signal t_sin_sfixed_temp, t_cos_sfixed_temp : sfixed (15 downto -32);

-- internal signals
--signal t_d, t_q : integer range -8192 to 8191 := 0;
signal sig_a_sf, sig_b_sf, sig_c_sf : sfixed (10 downto -13);
signal d_sf, q_sf : sfixed (10 downto -13);
--signal t_alpha, t_beta : integer := 0; -- TODO range?
signal gamma_int : integer := 0;

signal alpha_sf, beta_sf : sfixed(10 downto -13);
--signal alpha_temp_sf : sfixed (16 downto -32); -- 17.32 bit
--signal beta_temp_sf : sfixed (14 downto -32); -- 14.32 bit

signal c_sqrt3by2_twoByThree : sfixed (2 downto -13);
    

-- ################################################################################################
-- component instantiation    
begin

sin_cos : cordic_sincos
port map(
    aclk => i_Clk,
    s_axis_phase_tvalid => validin,
    s_axis_phase_tdata => datain_slv,
    m_axis_dout_tvalid => validout,
    m_axis_dout_tdata => dataout_slv
);

 -- ################################################################################################
 -- signal assignment
 
-- input signals
sig_a_sf <= i_sig_a;
sig_b_sf <= i_sig_b;
sig_c_sf <= i_sig_c;

-- constant 2/3 * swrt(3)/2:
c_sqrt3by2_twoByThree <= to_sfixed(0.57735026919, c_sqrt3by2_twoByThree);

-- read cordic result
sin_int <= to_integer(signed(dataout_slv(31 downto 16)));
cos_int <= to_integer(signed(dataout_slv(15 downto 0)));

-- sin and cos to sfixed
sin_sf <= resize(to_sfixed(sin_int, 15, -32)/16384, 10, -13);
cos_sf <= resize(to_sfixed(cos_int, 15, -32)/16384, 10, -13);

-- output results
o_sig_d <= d_sf;  --Test_BS
o_sig_q <= q_sf;  --Test_BS


-- debugging
--o_d_sfixed <= t_d_sfixed;
--o_q_sfixed <= t_q_sfixed;
--o_alpha_sfixed <= t_alpha_sfixed;
--o_beta_sfixed <= t_beta_sfixed;
    
-- ################################################################################################
-- process

clarke : process (i_Clk) is
begin
if rising_edge(i_Clk) then    
    -- perform multiplication and division to calculate alpha and beta
    --alpha_sf <= resize( (sig_a_sf + sig_a_sf - sig_b_sf - sig_c_sf) / 3, 10, -13);    --BS20210901 --Warum diese Berechnung für den alpha_Zeiger?
    alpha_sf <= sig_a_sf;       --BS 20210901
    beta_sf  <= resize( (sig_b_sf - sig_c_sf) * c_sqrt3by2_twoByThree, 10, -13);
    
end if;
end process clarke;
    
coordinate_transformation : process (i_Clk) is
    variable v_validin_flag, v_validout_flag : std_logic := '0';
    variable v_gamma_temp : integer := 0;       
    variable v_clk_cntr : integer := 0; -- PM: counts the clock cycles in order to sample gamma
    constant c_t_sample : integer := 4000; -- PM: sampling time of gamma in nanoseconds *** important: minimum is 2625 ns due to the latency of the core ***
    constant c_sample_to_clk : integer := 32; --c_t_sample / 125; -- PM: depending on the sampling time, the clock cycles are calculated. VK: originally c_t_sample / 125 which is 32 for c_t_sample=4000
    constant c_pi : integer := 3216; -- PM: pi converted with 2^10. VK: Why not 3217?
    constant c_2pi : integer := 6433; -- PM: 2pi converted with 2^10. VK: Why not 6434?
begin
if rising_edge(i_Clk) then
    v_clk_cntr := v_clk_cntr + 1; -- increment at every rising edge
    
    case t_sincos_ctrl is
    when s_idle =>         
        if v_clk_cntr = c_sample_to_clk then -- PM: for example every 1 ms 8000 clock cycles have passed ( 1 ms / 125 ns = 8000 ). VK: here we count to 32 which is c_t_sample=4000ns
            t_sincos_ctrl <= s_enable; -- PM: prepare the signal to be enabled at the next clock cycle
            v_gamma_temp := -i_gamma; -- Ch: Negate i_gamma, since alphabeta-coordinate to dq-coordinate.
            if v_gamma_temp > c_pi then 
                gamma_int <= v_gamma_temp - c_2pi; -- min.: -c_pi
            elsif v_gamma_temp < -c_pi then
                gamma_int <= v_gamma_temp + c_2pi; -- max.: c_2pi
            else
                gamma_int <= v_gamma_temp;
            end if;
            --t_gamma <= v_gamma_temp;
            v_clk_cntr := 0;
        else            
            -- arguments are already sfixed
            d_sf <= resize( (cos_sf*alpha_sf - sin_sf*beta_sf), 10, -13);
            q_sf <= resize( (sin_sf*alpha_sf + cos_sf*beta_sf), 10, -13);
                            
        end if;
    
    when s_enable =>  
        if validin = '0' and v_validin_flag = '0' then
            validin <= '1';
        elsif validin = '1' and v_validin_flag = '0' then
            datain_slv <= std_logic_vector(to_signed(gamma_int, 13) & "000");
            v_validin_flag := '1';
        elsif v_validin_flag = '1' and validout = '0' and v_validout_flag = '0' then
            validin <= '0';
        elsif validout = '1' then
            v_validout_flag := '1';
        elsif v_validout_flag = '1' then
            if validout = '0' then
                v_validin_flag := '0'; 
                v_validout_flag := '0';
                t_sincos_ctrl <= s_idle;
            end if;   
        end if;

    when others =>
        t_sincos_ctrl <= s_idle;
        
    end case;
end if;
end process coordinate_transformation;
    
end Behavioral;
