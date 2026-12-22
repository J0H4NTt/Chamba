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


entity PWM_2L_Generic is
    Generic (
        G_PWM_FREQ  : in integer := 5000; 
        G_T_MIN_NS  : in integer := 2000   -- NEU: Mindesteinschaltdauer in ns (0 = deaktiviert)
    );
    Port ( 
           i_clk                : in STD_LOGIC; -- 100 MHz
           i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz
           i_compBlankingTime   : in STD_LOGIC; -- WSZ-Kompensation aktivieren oder deaktivieren
           i_WSZ_in_us          : in sfixed (4 downto -4); -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
           --i_U_ZK_1_TP          : in sfixed (10 downto -5); -- U_ZK1 Spannung in 10 downto -5 (tiefpass-gefiltert)
           --i_U_ZK_2_TP          : in sfixed (10 downto -5); -- U_ZK2 Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_ZK_TP            : in sfixed (10 downto -13); -- U_ZK Spannung in 10 downto -5 (tiefpass-gefiltert)
           i_U_soll_1           : in sfixed (10 downto -13); -- Sollwert a
           i_U_soll_2           : in sfixed (10 downto -13); -- Sollwert b
           i_U_soll_3           : in sfixed (10 downto -13); -- Sollwert c
           i_I_RN_1             : in sfixed (10 downto -13); -- WR-Strom a (für WSZ-Kompensation)
           i_I_RN_2             : in sfixed (10 downto -13); -- WR-Strom b (für WSZ-Kompensation)
           i_I_RN_3             : in sfixed (10 downto -13); -- WR-Strom c (für WSZ-Kompensation)
           i_I_RN_threshold     : in sfixed (10 downto -5); -- Schwellenwert für WSZ-Kompensation (Messrauschen herausfiltern)
           o_Sa6                : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang a
           o_Sb6                : out STD_LOGIC_VECTOR (1 downto 0); -- S12 Schaltsignale für Strang b
           o_Sc6                : out STD_LOGIC_VECTOR (1 downto 0);  -- S12 Schaltsignale für Strang c   
           o_edge_impuls        : out STD_LOGIC
          );
end PWM_2L_Generic;

architecture Behavioral of PWM_2L_Generic is


-- ################################################################################################
-- component declaration


component PWM_TriangleGenerator_2L_Generic is
Generic (
 G_PWM_FREQ  : in integer := 5000;
 G_T_MIN_NS  : in integer := 2000   -- NEU: Mindesteinschaltdauer in ns (0 = deaktiviert)
);
Port ( 
    i_clk           : in STD_LOGIC;
    i_UDC           : in sfixed(10 downto -13); 
    o_edge_impuls   : out STD_LOGIC;
    o_sample_DC     : out STD_LOGIC; 
    o_ref_Scaled    : out sfixed(10 downto -13); 
    o_cntDir        : out std_logic
);
end component;

component Sample_Hold_one_Comp is
Generic (
	signal_from		: integer	:=  10;
	signal_downto	: integer	:= -13
);
Port ( 
i_clk   : in std_logic;
i_Trigger : in  STD_LOGIC;
i_signal: in sfixed (signal_from downto signal_downto);
o_signal: out sfixed (signal_from downto signal_downto);
o_Fertig  : out STD_LOGIC
);
end component;

component voltageError_BTC_2L is
generic (    
    i_T_us              : in sfixed (10 downto -4) -- GANZE Periodendauer PWM. Bei 10kHz->100us. Bei 5kHz->200us.
);
Port (
    i_clk               : in STD_LOGIC;
    i_WSZ_us            : in sfixed (4 downto -4); -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden)
    --i_U_ZK_1_TP         : in sfixed (10 downto -5); -- U_ZK1 Spannung in 10 downto -5
    --i_U_ZK_2_TP         : in sfixed (10 downto -5); -- U_ZK2 Spannung in 10 downto -5
    i_U_ZK_TP           : in sfixed (10 downto -13); -- U_ZK Spannung in 10 downto -5
    --o_delta_u_set_pos   : out sfixed (10 downto -5); -- Spannungsfehler bei oberem Referenzsignale
    --o_delta_u_set_neg   : out sfixed (10 downto -5); -- Spannungsfehler bei unterem Referenzsignale
    o_delta_u_set       : out sfixed (10 downto -5) -- Spannungsfehler bei unterem Referenzsignale
);
end component;


component PWM_Comparator_2L is
Port ( 
    i_clk                : in STD_LOGIC;
    i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz clock
    i_sample_and_hold    : in STD_LOGIC;
    i_compBlankingTime   : in STD_LOGIC;
    --i_pos_ref            : in sfixed (10 downto -13);
    --i_neg_ref            : in sfixed (10 downto -13);
    i_ref                : in sfixed (10 downto -13);
    i_u_des              : in sfixed (10 downto -13);
    i_iInv               : in sfixed (10 downto -13);
    i_iInv_threshold     : in sfixed (10 downto -5);
    i_cntrDir            : in STD_LOGIC;
    --i_delta_u_set_pos    : in sfixed (10 downto -5);
    --i_delta_u_set_neg    : in sfixed (10 downto -5);
    i_delta_u_set        : in sfixed (10 downto -5);
    o_S                  : out STD_LOGIC_VECTOR (1 downto 0)
);
end component;

component PWM_Comparator_2L_MAJG is
Port ( 
    i_clk                : in STD_LOGIC;
    i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz clock
    i_sample_and_hold    : in STD_LOGIC;
    i_compBlankingTime   : in STD_LOGIC;
    i_ref                : in sfixed (10 downto -13);
    i_u_des              : in sfixed (10 downto -13);
    i_iInv               : in sfixed (10 downto -13);
    i_iInv_threshold     : in sfixed (10 downto -5);
    i_cntrDir            : in STD_LOGIC;
    i_delta_u_set        : in sfixed (10 downto -5);
    o_S                  : out STD_LOGIC_VECTOR (1 downto 0)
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
signal r_U_ZK_TP			                : sfixed (10 downto -13) := (others => '0');
signal r_U_ZK_TP_24                         : sfixed (10 downto -13):= (others => '0'); 
signal r_U_ZK_TP_24_Abgetastet              : sfixed (10 downto -13):= (others => '0');
signal r_U_soll_1, r_U_soll_2, r_U_soll_3   : sfixed (10 downto -13) := (others => '0');     
signal r_I_RN_1, r_I_RN_2, r_I_RN_3         : sfixed (10 downto -13) := (others => '0'); 
signal r_I_RN_threshold                     : sfixed (10 downto -5) := (others => '0');
--signal r_delta_u_set_pos, r_delta_u_set_neg : sfixed (10 downto -5) := (others => '0');
signal r_delta_u_set                        : sfixed (10 downto -5) := (others => '0');
signal r_Sa6, r_Sb6, r_Sc6                  : STD_LOGIC_VECTOR (1 downto 0) := (others => '0');



-- generator signal
signal r_edge_impuls, r_cntrDir, r_sample_DC         : STD_LOGIC := '0';
--signal r_pos_ref_TGen, r_neg_ref_TGen : sfixed (1 downto -13) := (others => '0');
--signal r_ref_TGen: sfixed (1 downto -13) := (others => '0');

-- DC scaling signals
--signal r_pos_ref_scaled, r_neg_ref_scaled : sfixed (10 downto -13) := (others => '0');
signal r_ref_scaled : sfixed (10 downto -13) := (others => '0');



-- #####################################################################################
-- debugging

--attribute mark_debug : string;

-- fast signals
--attribute mark_debug of pos_ref_scaled, neg_ref_scaled : signal is "true";






-- #####################################################################################
-- component instatiation

begin

DC_Sampling : Sample_Hold_one_Comp
Port  map( 
i_clk   => r_clk,
i_Trigger => r_sample_DC,
i_signal => r_U_ZK_TP_24,
o_signal => r_U_ZK_TP_24_Abgetastet,
o_Fertig  => open
);

-- connect PWM_2L to generator
Triangle_Generator : PWM_TriangleGenerator_2L_Generic 
generic map (
        G_PWM_FREQ => G_PWM_FREQ, 
        G_T_MIN_NS => G_T_MIN_NS
    )
port map( 
        i_clk           => r_clk,
        i_UDC           => r_U_ZK_TP_24_Abgetastet,  
        o_edge_impuls   => r_edge_impuls,
        o_sample_DC     => r_sample_DC, 
        o_ref_Scaled    => r_ref_scaled,
        o_cntDir        => r_cntrDir
    );

voltageError_BTC_1 : voltageError_BTC_2L
generic map(
    i_T_us              => to_sfixed (200, 10, -4) -- GANZE Periodendauer PWM. Bei 10kHz->100us. Bei 5kHz->200us.
)
Port map(
    i_clk               => r_clk,
    i_WSZ_us            => i_WSZ_in_us, -- Wechselsperrzeit des IGBT-Treibers in us (Mikrosekunden).
--    i_U_ZK_1_TP         => r_U_ZK_1_TP,
--    i_U_ZK_2_TP         => r_U_ZK_2_TP,
    i_U_ZK_TP           => r_U_ZK_TP_24_Abgetastet,
--    o_delta_u_set_pos   => r_delta_u_set_pos,
--    o_delta_u_set_neg   => r_delta_u_set_neg
    o_delta_u_set       => r_delta_u_set
);
    
---- connect 3L phase A
--Comp_A : PWM_Comparator_2L port map
--    (   
--        i_clk               => r_clk,
--        i_clk_5_MHz         => i_clk_5_MHz,
--        i_sample_and_hold   => r_edge_impuls,
--        i_compBlankingTime  => r_compBlankingTime,
----        i_pos_ref           => r_pos_ref_scaled,
----        i_neg_ref           => r_neg_ref_scaled,
--        i_ref               => r_ref_scaled,
--        i_u_des             => r_U_soll_1,
--        i_iInv              => r_I_RN_1,
--        i_iInv_threshold    => r_I_RN_threshold,
--        i_cntrDir           => r_cntrDir,
----        i_delta_u_set_pos   => r_delta_u_set_pos,
----        i_delta_u_set_neg   => r_delta_u_set_neg,
--        i_delta_u_set       => r_delta_u_set,
--        o_S                 => r_Sa6
--    );

---- connect 3L phase B
--Comp_B : PWM_Comparator_2L port map
--    (  
--        i_clk               => r_clk,
--        i_clk_5_MHz         => i_clk_5_MHz,
--        i_sample_and_hold   => r_edge_impuls,
--        i_compBlankingTime  => r_compBlankingTime,
----        i_pos_ref           => r_pos_ref_scaled,
----        i_neg_ref           => r_neg_ref_scaled,
--        i_ref               => r_ref_scaled,
--        i_u_des             => r_U_soll_2,
--        i_iInv              => r_I_RN_2,
--        i_iInv_threshold    => r_I_RN_threshold,
--        i_cntrDir           => r_cntrDir,
----        i_delta_u_set_pos   => r_delta_u_set_pos,
----        i_delta_u_set_neg   => r_delta_u_set_neg,
--        i_delta_u_set       => r_delta_u_set,
--        o_S                 => r_Sb6
--    );
    
    
---- connect 3L phase C
--Comp_C : PWM_Comparator_2L port map
--    (   
--        i_clk               => r_clk,
--        i_clk_5_MHz         => i_clk_5_MHz,
--        i_sample_and_hold   => r_edge_impuls,
--        i_compBlankingTime  => r_compBlankingTime,
----        i_pos_ref           => r_pos_ref_scaled,
----        i_neg_ref           => r_neg_ref_scaled,
--        i_ref               => r_ref_scaled,
--        i_u_des             => r_U_soll_3,
--        i_iInv              => r_I_RN_3,
--        i_iInv_threshold    => r_I_RN_threshold,
--        i_cntrDir           => r_cntrDir,
----        i_delta_u_set_pos   => r_delta_u_set_pos,
----        i_delta_u_set_neg   => r_delta_u_set_neg,
--        i_delta_u_set       => r_delta_u_set,
--        o_S                 => r_Sc6
--    );

-- connect 2L phase A
Comp_A : PWM_Comparator_2L_MAJG port map
    (   
        i_clk               => r_clk,
        i_clk_5_MHz         => i_clk_5_MHz,
        i_sample_and_hold   => r_edge_impuls,
        i_compBlankingTime  => r_compBlankingTime,
--        i_pos_ref           => r_pos_ref_scaled,
--        i_neg_ref           => r_neg_ref_scaled,
        i_ref               => r_ref_scaled,
        i_u_des             => r_U_soll_1,
        i_iInv              => r_I_RN_1,
        i_iInv_threshold    => r_I_RN_threshold,
        i_cntrDir           => r_cntrDir,
--        i_delta_u_set_pos   => r_delta_u_set_pos,
--        i_delta_u_set_neg   => r_delta_u_set_neg,
        i_delta_u_set       => r_delta_u_set,
        o_S                 => r_Sa6
    );

-- connect 2L phase B
Comp_B : PWM_Comparator_2L_MAJG port map
    (  
        i_clk               => r_clk,
        i_clk_5_MHz         => i_clk_5_MHz,
        i_sample_and_hold   => r_edge_impuls,
        i_compBlankingTime  => r_compBlankingTime,
--        i_pos_ref           => r_pos_ref_scaled,
--        i_neg_ref           => r_neg_ref_scaled,
        i_ref               => r_ref_scaled,
        i_u_des             => r_U_soll_2,
        i_iInv              => r_I_RN_2,
        i_iInv_threshold    => r_I_RN_threshold,
        i_cntrDir           => r_cntrDir,
--        i_delta_u_set_pos   => r_delta_u_set_pos,
--        i_delta_u_set_neg   => r_delta_u_set_neg,
        i_delta_u_set       => r_delta_u_set,
        o_S                 => r_Sb6
    );
    
-- connect 2L phase C
Comp_C : PWM_Comparator_2L_MAJG port map
    (   
        i_clk               => r_clk,
        i_clk_5_MHz         => i_clk_5_MHz,
        i_sample_and_hold   => r_edge_impuls,
        i_compBlankingTime  => r_compBlankingTime,
--        i_pos_ref           => r_pos_ref_scaled,
--        i_neg_ref           => r_neg_ref_scaled,
        i_ref               => r_ref_scaled,
        i_u_des             => r_U_soll_3,
        i_iInv              => r_I_RN_3,
        i_iInv_threshold    => r_I_RN_threshold,
        i_cntrDir           => r_cntrDir,
--        i_delta_u_set_pos   => r_delta_u_set_pos,
--        i_delta_u_set_neg   => r_delta_u_set_neg,
        i_delta_u_set       => r_delta_u_set,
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

r_U_ZK_TP_24 <= i_U_ZK_TP; 



end Behavioral;
