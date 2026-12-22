----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 04.07.2017 21:10:55
-- Design Name: 
-- Module Name: U_transf - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Calculates real phase-to-ground voltages from ADC integer phase-to-phaes voltages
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Debug_vhd is
    Port (
        i_clk : in STD_LOGIC;
        i_clk_10MHz : in std_logic;
        i_clk_10kHz : in std_logic;
        
        i_I_Netz_1, i_I_Netz_2, i_I_Netz_3, i_I_Gen_1, i_I_Gen_2, i_I_Gen_3, i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13);
        i_U_Netz_1, i_U_Netz_2, i_U_Netz_3, i_U_Gen_1, i_U_Gen_2, i_U_Gen_3, i_U_ZK : in sfixed (10 downto -13);
        i_I_d_Soll_Netz, i_I_q_Soll_Netz : in sfixed (10 downto -13);
        i_I_d_Soll_Gen, i_I_q_Soll_Gen : in sfixed (10 downto -13);
        
        i_in_Bus : in std_logic_vector (19 downto 0);
        i_in_Bus_V2_9 : in STD_LOGIC;
        i_in_dig_FPGA : in std_logic_vector (9 downto 0);
        i_in_ext_failure : in std_logic_vector (5 downto 0); 
        
        i_ADC_Status : in STD_LOGIC;
        i_Conv_Status : in STD_LOGIC;
        
        i_failure : in STD_LOGIC_VECTOR (9 downto 0 );
        i_failure_sum : in STD_LOGIC;
        
        i_state : in std_logic_vector (2 downto 0);
        i_freig_FPGA : in std_logic;
        i_freig_Reg_Netz : in std_logic;
        i_freig_Reg_Gen : in std_logic;
        i_quit : in std_logic;
        i_reset_PLL : in std_logic;
        i_reset_Reg_Gen : in std_logic;
        
        i_theta_Netz : in sfixed (2 downto -21);
        
        o_I_Netz_1, o_I_Netz_2, o_I_Netz_3, o_I_Gen_1, o_I_Gen_2, o_I_Gen_3, o_I_C_1, o_I_C_2, o_I_C_3 : out signed(14 downto 0);
        o_U_Netz_1, o_U_Netz_2, o_U_Netz_3, o_U_Gen_1, o_U_Gen_2, o_U_Gen_3, o_U_ZK : out signed(14 downto 0);
        o_I_d_Soll_Netz, o_I_q_Soll_Netz : out signed(14 downto 0);
        o_I_d_Soll_Gen, o_I_q_Soll_Gen : out signed(14 downto 0);
        
        o_theta_Netz : out signed(18 downto 0)
    );
end Debug_vhd;

architecture Behavioral of Debug_vhd is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
signal d_I_Netz_1, d_I_Netz_2, d_I_Netz_3, d_I_Gen_1, d_I_Gen_2, d_I_Gen_3, d_I_C_1, d_I_C_2, d_I_C_3 : signed(14 downto 0);
signal d_U_Netz_1, d_U_Netz_2, d_U_Netz_3, d_U_Gen_1, d_U_Gen_2, d_U_Gen_3, d_U_ZK : signed(14 downto 0);
signal d_I_d_Soll_Netz, d_I_q_Soll_Netz : signed(14 downto 0);
signal d_I_d_Soll_Gen, d_I_q_Soll_Gen : signed(14 downto 0);

signal clk : std_logic;
signal d_clk_10MHz : std_logic;
signal d_clk_10kHz : std_logic;

signal d_in_Bus : std_logic_vector (19 downto 0);
signal d_in_Bus_V2_9 : STD_LOGIC;
signal d_in_dig_FPGA : std_logic_vector (9 downto 0);
signal d_in_ext_failure : std_logic_vector (5 downto 0); 

signal d_ADC_Status : STD_LOGIC;
signal d_Conv_Status : STD_LOGIC;

signal d_failure : STD_LOGIC_VECTOR (9 downto 0 );
signal d_failure_sum : STD_LOGIC;

signal d_state : std_logic_vector (2 downto 0);
signal d_freig_FPGA : std_logic;
signal d_freig_Reg_Netz : std_logic;
signal d_freig_Reg_Gen : std_logic;
signal d_quit : std_logic;
signal d_reset_PLL : std_logic;
signal d_reset_Reg_Gen : std_logic;

signal d_theta_Netz : signed(18 downto 0);

attribute mark_debug : string;
attribute mark_debug of d_clk_10kHz : signal is "true";
attribute mark_debug of d_clk_10MHz  : signal is "true";

signal mult_65536 : sfixed(18 downto 0) := to_sfixed(65536, 18,0);



--Activate Debug
--attribute mark_debug : string;
--attribute mark_debug of clk, clk_10MHz, clk_10kHz: signal is "true";
--attribute mark_debug of d_I_Netz_1, d_I_Netz_2, d_I_Netz_3, d_I_Gen_1, d_I_Gen_2, d_I_Gen_3, d_I_C_1, d_I_C_2, d_I_C_3: signal is "true";
--attribute mark_debug of d_U_Netz_1, d_U_Netz_2, d_U_Netz_3, d_U_Gen_1, d_U_Gen_2, d_U_Gen_3, d_U_ZK: signal is "true";
--attribute mark_debug of d_I_d_Soll_Netz, d_I_q_Soll_Netz: signal is "true";
--attribute mark_debug of d_I_d_Soll_Gen, d_I_q_Soll_Gen: signal is "true";

--attribute mark_debug of d_in_Bus, d_in_Bus_V2_9, d_in_dig_FPGA, d_in_ext_failure: signal is "true";
--attribute mark_debug of d_ADC_Status, d_Conv_Status: signal is "true";
--attribute mark_debug of d_failure, d_failure_sum: signal is "true";
--attribute mark_debug of d_state, d_freig_FPGA, d_freig_Reg_Netz, d_freig_Reg_Gen, d_quit, d_reset_PLL, d_reset_Reg_Gen: signal is "true";


begin                 
 -- ################################################################################################
-- signal assignment


 -- ################################################################################################
 -- process

clk <= i_clk;

resize_process : process (clk)
begin
    if rising_edge (clk) then 
    -- Resize debug signals
        --Test <= resize(i_I_Netz_1*100, 14, 0);
        d_I_Netz_1  <= to_signed( resize(i_I_Netz_1*10, 14, 0) , d_I_Netz_1);
        d_I_Netz_2  <= to_signed( resize(i_I_Netz_2*10, 14, 0) , d_I_Netz_2);
        d_I_Netz_3  <= to_signed( resize(i_I_Netz_3*10, 14, 0) , d_I_Netz_3);
        d_I_Gen_1  <= to_signed( resize(i_I_Gen_1*10, 14, 0) , d_I_Gen_1);
        d_I_Gen_2  <= to_signed( resize(i_I_Gen_2*10, 14, 0) , d_I_Gen_2);
        d_I_Gen_3  <= to_signed( resize(i_I_Gen_3*10, 14, 0) , d_I_Gen_3);
        d_I_C_1  <= to_signed( resize(i_I_C_1*10, 14, 0) , d_I_C_1);
        d_I_C_2  <= to_signed( resize(i_I_C_2*10, 14, 0) , d_I_C_2);
        d_I_C_3  <= to_signed( resize(i_I_C_3*10, 14, 0) , d_I_C_3);
        
        d_U_Netz_1  <= to_signed( resize(i_U_Netz_1*10, 14, 0) , d_U_Netz_1);
        d_U_Netz_2  <= to_signed( resize(i_U_Netz_2*10, 14, 0) , d_U_Netz_2);
        d_U_Netz_3  <= to_signed( resize(i_U_Netz_3*10, 14, 0) , d_U_Netz_3);
        d_U_Gen_1  <= to_signed( resize(i_U_Gen_1*10, 14, 0) , d_U_Gen_1);
        d_U_Gen_2  <= to_signed( resize(i_U_Gen_2*10, 14, 0) , d_U_Gen_2);
        d_U_Gen_3  <= to_signed( resize(i_U_Gen_3*10, 14, 0) , d_U_Gen_3);
        
        d_U_ZK  <= to_signed( resize(i_U_ZK*10, 14, 0) , d_U_ZK);
        
        d_I_d_Soll_Netz  <= to_signed( resize(i_I_d_Soll_Netz*10, 14, 0) , d_I_d_Soll_Netz);
        d_I_q_Soll_Netz  <= to_signed( resize(i_I_q_Soll_Netz*10, 14, 0) , d_I_q_Soll_Netz);
        
        d_I_d_Soll_Gen  <= to_signed( resize(i_I_d_Soll_Gen*10, 14, 0) , d_I_d_Soll_Gen);
        d_I_q_Soll_Gen  <= to_signed( resize(i_I_q_Soll_Gen*10, 14, 0) , d_I_q_Soll_Gen);
        
        d_in_Bus <= i_in_Bus;
        d_in_Bus_V2_9 <= i_in_Bus_V2_9;
        d_in_dig_FPGA <= i_in_dig_FPGA;
        d_in_ext_failure <= i_in_ext_failure;
        d_ADC_Status <= i_ADC_Status;
        d_Conv_Status <= i_Conv_Status;
        d_failure <= i_failure;
        d_failure_sum <= i_failure_sum;
        d_state <= i_state;
        d_freig_FPGA <= i_freig_FPGA;
        d_freig_Reg_Netz <= i_freig_Reg_Netz;
        d_freig_Reg_Gen <= i_freig_Reg_Gen;
        d_quit <= i_quit;
        d_reset_PLL <= i_reset_PLL;
        d_reset_Reg_Gen <= i_reset_Reg_Gen;

       
        d_clk_10MHz <= i_clk_10MHz;
        d_clk_10kHz <= i_clk_10kHz;
        
        --d_theta_Netz <= to_signed( resize(i_theta_Netz*65536, 18, 0) , d_theta_Netz); --Multiplikation mit 2^16=65536
        d_theta_Netz <= to_signed( resize(i_theta_Netz*mult_65536, mult_65536), d_theta_Netz); --Multiplikation mit 2^16=65536
    end if;
end process resize_process;

o_I_Netz_1 <= d_I_Netz_1;
o_I_Netz_2 <= d_I_Netz_2;
o_I_Netz_3 <= d_I_Netz_3;
o_I_Gen_1 <= d_I_Gen_1;
o_I_Gen_2 <= d_I_Gen_2;
o_I_Gen_3 <= d_I_Gen_3;
o_I_C_1 <= d_I_C_1;
o_I_C_2 <= d_I_C_2;
o_I_C_3 <= d_I_C_3;

o_U_Netz_1 <= d_U_Netz_1;
o_U_Netz_2 <= d_U_Netz_2;
o_U_Netz_3 <= d_U_Netz_3;
o_U_Gen_1 <= d_U_Gen_1;
o_U_Gen_2 <= d_U_Gen_2;
o_U_Gen_3 <= d_U_Gen_3;

o_U_ZK <= d_U_ZK;

o_I_d_Soll_Netz <= d_I_d_Soll_Netz;
o_I_q_Soll_Netz <= d_I_q_Soll_Netz;

o_I_d_Soll_Gen <= d_I_d_Soll_Gen;
o_I_q_Soll_Gen <= d_I_q_Soll_Gen;

o_theta_Netz <= d_theta_Netz;
 
end Behavioral;
