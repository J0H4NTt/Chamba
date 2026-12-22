----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.08.2025 14:25:29
-- Design Name: 
-- Module Name: Sollwertgenerator_main - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsregler_main is
  Port (
            i_clk                   : in std_logic;
            i_Startet               : in std_logic;
            i_Reset                 : in std_logic;
            o_Fertig                : out std_logic;
			
			i_Zustandsreglerkonstante : in sfixed (7 downto -5);
            
            i_I_WR_ref_UN_alpha     : in sfixed (10 downto -13);
            i_I_WR_ref_UN_beta      : in sfixed (10 downto -13);
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13);  --Strom Wechselrichter
            
            i_U_PLL_UN_alpha        : in sfixed (10 downto -13);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -13);    -- Spannungsvorgabe Netz für Vorsteuerung
            
            -- Debugsignale
            d_U_WR_UN_alpha_db       : out sfixed (10 downto -13);
            d_U_WR_UN_beta_db        : out sfixed (10 downto -13);
            
            o_U_ref_mod_UN_a        : out sfixed (10 downto -13);
            o_U_ref_mod_UN_b        : out sfixed (10 downto -13);
            o_U_ref_mod_UN_c        : out sfixed (10 downto -13)
            
        );
end Zustandsregler_main;

architecture STRUCTURE of Zustandsregler_main is
-- ################################################################################################
-- component declaration

component Zustandsregler is
Generic(
			Reglerconst_from		: integer:=  7;
			Reglerconst_downto      : integer:= -5
);
  Port  (
        -- Steuersignale 
            i_Clk                   : in STD_LOGIC;
            i_Start                 : in STD_LOGIC;
            i_Reset                 : in STD_LOGIC;
            o_Fertig_Zustandsregler : out STD_LOGIC;
            
            -- Datensignale ein 
            i_I_WR_ref_UN_alpha     : in sfixed (10 downto -13);
            i_I_WR_ref_UN_beta      : in sfixed (10 downto -13);
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13);  --Strom Wechselrichter
			i_k_Reglerkonstante		: in sfixed (Reglerconst_from downto Reglerconst_downto);
            -- Datensignale aus
            o_U_WR_UN_alpha         : out sfixed (10 downto -13);
            o_U_WR_UN_beta          : out sfixed (10 downto -13)
        );
end component;


component addierer_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Summand_1     : in  sfixed (in_from1 downto in_downto1);
    i_Summand_2     : in  sfixed (in_from2 downto in_downto2);
    o_Summe         : out sfixed (out_from downto out_downto)
     );
end component;

component invertierung_sf_generic is
  Generic(
    sig_range_from         : integer;
    sig_range_downto       : integer
  );
  Port (
    i_clk           : in STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_in            : in  sfixed (sig_range_from downto -sig_range_downto);
    o_out           : out sfixed (sig_range_from downto -sig_range_downto)
  );
end component;

component SR_latch_sum_2 is
  Port ( 
  i_clk : in std_logic;
  i_S1  : in std_logic;
  i_S2  : in std_logic;
  o_Q   : out std_logic
  );
end component;

component Clarke_Inverse is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X_alpha : in  sfixed (10 downto -13);
    i_X_beta  : in  sfixed (10 downto -13);
    o_X_A     : out sfixed (10 downto -13);
    o_X_B     : out sfixed (10 downto -13);
    o_X_C     : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end component;


--vio fuer Eingabe Reglerparameter
component VIO_interface_Control_Par is
    Port ( 
        i_Clk					: in  STD_LOGIC; 
        o_kAD 					: out sfixed (10 downto -13)

    );
end component;
-- ##################################################################################################################################
-- signal declaration

-- Steuersignale 
signal r_fertig_zustandsregler      : std_logic;
signal r_fertig_Spannung_add_alpha  : std_logic;
signal r_fertig_Spannung_add_beta   : std_logic;
signal r_fertig_Inv                 : std_logic; 
signal r_fertig_Spannung_add        : std_logic;
signal r_fertig_Clark_Inverse       : std_logic;

-- Signale des Zustandsregler 
signal r_U_WR_UN_alpha              : sfixed (10 downto -13);
signal r_U_WR_UN_alpha_inv          : sfixed (10 downto -13); 
signal r_U_WR_UN_beta               : sfixed (10 downto -13);
signal r_U_WR_UN_beta_inv           : sfixed (10 downto -13); 
signal r_k_Reglerkonstante			: sfixed (7 downto -5) := to_sfixed(4 ,7,-5);

-- Signale Addition der Spannungen 
signal r_Spannungen_add_alpha       : sfixed (10 downto -13);
signal r_Spannungen_add_beta        : sfixed (10 downto -13);



begin
-- ################################################################################################
-- component instantiation

Berechnen_U_WR : Zustandsregler 
  Generic map (
			Reglerconst_from		=> 7,
			Reglerconst_downto      => -5
)
  Port map  (
        -- Steuersignale 
            i_Clk                   => i_clk, 
            i_Start                 => i_Startet, 
            i_Reset                 => i_Reset, 
            o_Fertig_Zustandsregler => r_fertig_zustandsregler, 
            
            -- Datensignale ein 
            i_I_WR_ref_UN_alpha     => i_I_WR_ref_UN_alpha, 
            i_I_WR_ref_UN_beta      => i_I_WR_ref_UN_beta, 
            i_I_WR_UN_alpha         => i_I_WR_UN_alpha, 
            i_I_WR_UN_beta          => i_I_WR_UN_beta, 
			i_k_Reglerkonstante		=> r_k_Reglerkonstante,
            -- Datensignale aus
            o_U_WR_UN_alpha         => r_U_WR_UN_alpha, 
            o_U_WR_UN_beta          => r_U_WR_UN_beta
);

invertiere_alpha :  invertierung_sf_generic 
  Generic map (
    sig_range_from => 10, 
    sig_range_downto => 13 
  )
  Port map(
    i_clk           => i_clk,
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_zustandsregler,
    o_Fertig        => r_fertig_Inv, 
    i_in            => r_U_WR_UN_alpha,
    o_out           => r_U_WR_UN_alpha_inv
  );


invertiere_beta :  invertierung_sf_generic 
  Generic map (
    sig_range_from => 10, 
    sig_range_downto => 13 
  )
  Port map(
    i_clk           => i_clk,
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_zustandsregler,
    o_Fertig        => open, 
    i_in            => r_U_WR_UN_beta,
    o_out           => r_U_WR_UN_beta_inv
  );
--Reglerparameter
--vio_Controlpar : VIO_interface_Control_Par
--Port map ( 
--			i_Clk 					=> i_clk,
--			o_kAD 					=> open
--);



Spannungen_addition_alpha :  addierer_sf_generic 
  Generic map(
    in_from1        =>  10, 
    in_downto1      => -13, 
    in_from2        =>  10, 
    in_downto2      => -13, 
    out_from        =>  10, 
    out_downto      => -13
)
  Port map (
    i_Clk           => i_clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_inv, 
    o_Fertig        => r_fertig_Spannung_add_alpha, 
    i_Summand_1     => r_U_WR_UN_alpha_inv, 
    i_Summand_2     => i_U_PLL_UN_alpha, 
    o_Summe         => r_Spannungen_add_alpha 
);


Spannungen_addition_beta :  addierer_sf_generic 
  Generic map(
    in_from1        =>  10, 
    in_downto1      => -13, 
    in_from2        =>  10, 
    in_downto2      => -13, 
    out_from        =>  10, 
    out_downto      => -13
)
  Port map (
    i_Clk           => i_clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_inv, 
    o_Fertig        => r_fertig_Spannung_add_beta, 
    i_Summand_1     => r_U_WR_UN_beta_inv, 
    i_Summand_2     => i_jU_PLL_UN_beta, 
    o_Summe         => r_Spannungen_add_beta 
);


Fertig_Spannungsadditionen : SR_latch_sum_2 
  Port map ( 
  i_clk     => i_clk, 
  i_S1      => r_fertig_Spannung_add_alpha, 
  i_S2      => r_fertig_Spannung_add_beta, 
  o_Q       => r_fertig_Spannung_add 
  );
  
Clarke_Inverse_U_ref_mod_UN : Clarke_Inverse 
  Port map ( 
    i_Clk       => i_clk, 
    i_Reset     => i_Reset, 
    i_Start     => r_fertig_Spannung_add, 
    i_X_alpha   => r_Spannungen_add_alpha, 
    i_X_beta    => r_Spannungen_add_beta, 
    o_X_A       => o_U_ref_mod_UN_a, 
    o_X_B       => o_U_ref_mod_UN_b, 
    o_X_C       => o_U_ref_mod_UN_c, 
    o_Fertig    => r_fertig_Clark_Inverse 
  );


-- ################################################################################################
--# combinational assignments

o_Fertig 			<= r_fertig_Clark_Inverse;
d_U_WR_UN_alpha_db  <= r_U_WR_UN_alpha;
d_U_WR_UN_beta_db   <= r_U_WR_UN_beta;

r_k_Reglerkonstante <= i_Zustandsreglerkonstante;
end STRUCTURE;
