----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 17.06.2017 19:03:16
-- Design Name: 
-- Module Name: PWM_2L - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: PWM calculates the switching signals according to command signals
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


entity PWM_3L is
    Port ( 
           i_clk                : in STD_LOGIC; -- 100 MHz
           i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz
           i_compBlankingTime   : in STD_LOGIC; -- WSZ-Kompensation aktivieren oder deaktivieren
           i_WSZ_in_us          : in sfixed (4 downto -4); -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
           i_U_ZK_1_TP          : in sfixed (10 downto -13); -- U_ZK1 Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_ZK_2_TP          : in sfixed (10 downto -13); -- U_ZK2 Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_soll_1           : in sfixed (10 downto -13); -- Sollwert a
           i_U_soll_2           : in sfixed (10 downto -13); -- Sollwert b
           i_U_soll_3           : in sfixed (10 downto -13); -- Sollwert c
           i_I_RN_1             : in sfixed (10 downto -13); -- WR-Strom a (für WSZ-Kompensation)
           i_I_RN_2             : in sfixed (10 downto -13); -- WR-Strom b (für WSZ-Kompensation)
           i_I_RN_3             : in sfixed (10 downto -13); -- WR-Strom c (für WSZ-Kompensation)
           i_I_RN_threshold     : in sfixed (10 downto -5); -- Schwellenwert für WSZ-Kompensation (Messrauschen herausfiltern)
           o_Sa6                : out STD_LOGIC_VECTOR (3 downto 0); -- S12 Schaltsignale für Strang a
           o_Sb6                : out STD_LOGIC_VECTOR (3 downto 0); -- S12 Schaltsignale für Strang b
           o_Sc6                : out STD_LOGIC_VECTOR (3 downto 0);  -- S12 Schaltsignale für Strang c   
           o_edge_impuls        : out STD_LOGIC
          );
end PWM_3L;

architecture Behavioral of PWM_3L is


-- ################################################################################################
-- component declaration


component PWM_TriangleGenerator_3L_Scaled is
Port ( 
    i_clk           : in STD_LOGIC;
    i_UDC_TOP       : in sfixed(10 downto -13); 
	i_UDC_BOT       : in sfixed(10 downto -13); 
    o_edge_impuls   : out STD_LOGIC;
    o_ref_Scaled_pos: out sfixed(10 downto -13); 
	o_ref_Scaled_neg: out sfixed(10 downto -13); 
    o_cntDir        : out std_logic
);
end component;


component voltageError_BTC_3L is
generic (    
    i_T_us              : in sfixed (10 downto -4) -- GANZE Periodendauer PWM. Bei 10kHz->100us. Bei 5kHz->200us.
);
Port (
    i_clk               : in STD_LOGIC;
    i_WSZ_us            : in sfixed (4 downto -4); -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
    i_U_ZK_1_TP         : in sfixed (10 downto -13); -- U_ZK1 Spannung in 10 downto -5
    i_U_ZK_2_TP         : in sfixed (10 downto -13); -- U_ZK2 Spannung in 10 downto -5
    --i_U_ZK_TP           : in sfixed (10 downto -5); -- U_ZK Spannung in 10 downto -5
    o_delta_u_set_pos   : out sfixed (10 downto -5); -- Spannungsfehler bei oberem Referenzsignale
    o_delta_u_set_neg   : out sfixed (10 downto -5) -- Spannungsfehler bei unterem Referenzsignale
    --o_delta_u_set       : out sfixed (10 downto -5) -- Spannungsfehler bei unterem Referenzsignale
);
end component;


component PWM_Comparator_3L is
Port ( 
    i_clk                : in STD_LOGIC; -- 100 MHz clock
    i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz clock
    i_sample_and_hold    : in STD_LOGIC; -- sample and hold Impuls
    i_compBlankingTime   : in STD_LOGIC; -- WSZ-Kompensation ja(1) oder nein (0)
    i_pos_ref            : in sfixed (10 downto -13); -- oberes Dreieck-Referenzsignal
    i_neg_ref            : in sfixed (10 downto -13); -- unteres Dreieck-Referenzsignal
    i_u_des              : in sfixed (10 downto -13); -- Soll-Spannung
    i_iInv               : in sfixed (10 downto -13); -- Wechselrichterstrom Messwert
    i_iInv_threshold     : in sfixed (10 downto -5);  -- Schwellenwert für WSZ-Kompensation (Messrauschen herausfiltern)
    i_cntrDir            : in STD_LOGIC; -- Steigung des Dreieck-Referenzsignals
    i_delta_u_set_pos    : in sfixed (10 downto -5); -- Spannungsfehler durch WSZ. 1 / 100us * 3us * UDC_top = voltage error
    i_delta_u_set_neg    : in sfixed (10 downto -5); -- Spannungsfehler durch WSZ. 1 / 100us * 3us * UDC_top = voltage error
    o_S                  : out STD_LOGIC_VECTOR (3 downto 0) -- Schaltsignale S12 eines Strangs (4 IGBT)
);
end component;

component debug_PWM_innere_Signale_2L is
Port ( 
    i_clk               : in STD_LOGIC;
    i_edge_impuls       : in STD_LOGIC;
    --i_pos_ref           : in sfixed (1 downto -13);
    --i_neg_ref           : in sfixed (1 downto -13);
    --i_ref               : in sfixed (1 downto -13);
    i_cntDir            : in STD_LOGIC;
    --i_UDC_top           : in sfixed (10 downto -5);
    --i_UDC_bot           : in sfixed (10 downto -5);
    i_UDC               : in sfixed (10 downto -5);
    --i_pos_ref_scaled    : in sfixed (10 downto -13);
    --i_neg_ref_scaled    : in sfixed (10 downto -13);
    i_ref_scaled        : in sfixed (10 downto -13);
    --i_delta_u_set_pos   : in sfixed (10 downto -5);
    --i_delta_u_set_neg   : in sfixed (10 downto -5);
    i_delta_u_set       : in sfixed (10 downto -5)
);
end component;


-- #####################################################################################
-- signal declaration



-- PWM 2 Level signals

signal r_clk, r_compBlankingTime            : STD_LOGIC := '0';
--signal r_U_ZK_1_TP, r_U_ZK_2_TP             : sfixed (10 downto -5) := (others => '0');
signal r_U_ZK_TP			                : sfixed (10 downto -5) := (others => '0');
signal r_U_ZK_TP_24_TOP, r_U_ZK_TP_24_BOT   : sfixed (10 downto -13):= (others => '0'); 
signal r_U_soll_1, r_U_soll_2, r_U_soll_3   : sfixed (10 downto -13) := (others => '0');     
signal r_I_RN_1, r_I_RN_2, r_I_RN_3         : sfixed (10 downto -13) := (others => '0'); 
signal r_I_RN_threshold                     : sfixed (10 downto -5) := (others => '0');
signal r_delta_u_set_pos, r_delta_u_set_neg : sfixed (10 downto -5) := (others => '0');
signal r_Sa6, r_Sb6, r_Sc6                  : STD_LOGIC_VECTOR (3 downto 0) := (others => '0');



-- generator signal
signal r_edge_impuls, r_cntrDir         : STD_LOGIC := '0';
--signal r_pos_ref_TGen, r_neg_ref_TGen : sfixed (1 downto -13) := (others => '0');
--signal r_ref_TGen: sfixed (1 downto -13) := (others => '0');

-- DC scaling signals
--signal r_pos_ref_scaled, r_neg_ref_scaled : sfixed (10 downto -13) := (others => '0');
signal r_ref_scaled_TOP : sfixed (10 downto -13) := (others => '0');
signal r_ref_scaled_BOT : sfixed (10 downto -13) := (others => '0');




-- #####################################################################################
-- debugging

--attribute mark_debug : string;

-- fast signals
--attribute mark_debug of pos_ref_scaled, neg_ref_scaled : signal is "true";






-- #####################################################################################
-- component instatiation

begin


-- connect PWM_2L to generator
PWM_Double_Triangle: PWM_TriangleGenerator_3L_Scaled port map
    ( 
        i_clk           => r_clk,
        i_UDC_TOP       => r_U_ZK_TP_24_TOP,  
        i_UDC_BOT       => r_U_ZK_TP_24_BOT,  
        o_edge_impuls   => r_edge_impuls,
        o_ref_Scaled_pos=> r_ref_scaled_TOP,
        o_ref_Scaled_neg=> r_ref_scaled_BOT,
        o_cntDir        => r_cntrDir
    );

voltageError_3L : voltageError_BTC_3L
generic map(
    i_T_us              => to_sfixed (200, 10, -4) -- GANZE Periodendauer PWM. Bei 10kHz->100us. Bei 5kHz->200us.
)
Port map(
    i_clk               => r_clk,
    i_WSZ_us            => i_WSZ_in_us, -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden).
    i_U_ZK_1_TP         => r_U_ZK_TP_24_TOP,
    i_U_ZK_2_TP         => r_U_ZK_TP_24_BOT,
    o_delta_u_set_pos   => r_delta_u_set_pos,
    o_delta_u_set_neg   => r_delta_u_set_neg
);
    

-- connect 2L phase A
Comp_A : PWM_Comparator_3L port map
    (   
        i_clk               => r_clk,
        i_clk_5_MHz         => i_clk_5_MHz,
        i_sample_and_hold   => r_edge_impuls,
        i_compBlankingTime  => r_compBlankingTime,
        i_pos_ref           => r_ref_scaled_TOP,
        i_neg_ref           => r_ref_scaled_BOT,
        i_u_des             => r_U_soll_1,
        i_iInv              => r_I_RN_1,
        i_iInv_threshold    => r_I_RN_threshold,
        i_cntrDir           => r_cntrDir,
        i_delta_u_set_pos   => r_delta_u_set_pos,
        i_delta_u_set_neg   => r_delta_u_set_neg,
        o_S                 => r_Sa6
    );

-- connect 2L phase B
Comp_B : PWM_Comparator_3L port map
    (  
        i_clk               => r_clk,
        i_clk_5_MHz         => i_clk_5_MHz,
        i_sample_and_hold   => r_edge_impuls,
        i_compBlankingTime  => r_compBlankingTime,
        i_pos_ref           => r_ref_scaled_TOP,
        i_neg_ref           => r_ref_scaled_BOT,
        i_u_des             => r_U_soll_2,
        i_iInv              => r_I_RN_2,
        i_iInv_threshold    => r_I_RN_threshold,
        i_cntrDir           => r_cntrDir,
        i_delta_u_set_pos   => r_delta_u_set_pos,
        i_delta_u_set_neg   => r_delta_u_set_neg,
        o_S                 => r_Sb6
    );
    
-- connect 2L phase C
Comp_C : PWM_Comparator_3L port map
    (   
        i_clk               => r_clk,
        i_clk_5_MHz         => i_clk_5_MHz,
        i_sample_and_hold   => r_edge_impuls,
        i_compBlankingTime  => r_compBlankingTime,
        i_pos_ref           => r_ref_scaled_TOP,
        i_neg_ref           => r_ref_scaled_BOT,
        i_u_des             => r_U_soll_3,
        i_iInv              => r_I_RN_3,
        i_iInv_threshold    => r_I_RN_threshold,
        i_cntrDir           => r_cntrDir,
        i_delta_u_set_pos   => r_delta_u_set_pos,
        i_delta_u_set_neg   => r_delta_u_set_neg,
        o_S                 => r_Sc6
    );

--debug_PWM_innere_Signale_1 : debug_PWM_innere_Signale_2L
--Port map( 
--    i_clk               => r_clk            ,
--    i_edge_impuls       => r_edge_impuls    ,
----    i_pos_ref           => r_pos_ref_TGen   ,
----    i_neg_ref           => r_neg_ref_TGen   ,
--    -- i_ref               => r_ref_TGen       ,
--    i_cntDir            => r_cntrDir        ,
----    i_UDC_top           => r_U_ZK_1_TP      ,
----    i_UDC_bot           => r_U_ZK_2_TP      ,
--    i_UDC               => r_U_ZK_TP        ,
----    i_pos_ref_scaled    => r_pos_ref_scaled ,
----    i_neg_ref_scaled    => r_neg_ref_scaled ,
--    i_ref_scaled        => r_ref_scaled     ,
----    i_delta_u_set_pos   => r_delta_u_set_pos,
----    i_delta_u_set_neg   => r_delta_u_set_neg
--    i_delta_u_set       => r_delta_u_set
--);



-- #####################################################################################
-- run code


-- read PWM_2L entity inputs
r_clk                   <= i_clk;
r_compBlankingTime      <= i_compBlankingTime;
--r_U_ZK_1_TP             <= i_U_ZK_1_TP;
--r_U_ZK_2_TP             <= i_U_ZK_2_TP;
--r_U_ZK_TP               <= i_U_ZK_TP;
r_U_soll_1              <= i_U_soll_1;
r_U_soll_2              <= i_U_soll_2;
r_U_soll_3              <= i_U_soll_3;
r_I_RN_1                <= i_I_RN_1;
r_I_RN_2                <= i_I_RN_2;
r_I_RN_3                <= i_I_RN_3;
r_I_RN_threshold        <= i_I_RN_threshold;

-- write PWM_2L outputs
o_Sa6 <= r_Sa6;
o_Sb6 <= r_Sb6;
o_Sc6 <= r_Sc6;
o_edge_impuls <= r_edge_impuls;

end Behavioral;
