----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Schierholz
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
-- Additional Comments: Der Fakot fuer die Berechnung des Strom in den Kondensator ist fuer den Beta Anteil minus, um die Rotationsrichtung zu ändern. 
--Der Winkel der PLL stimmt nicht mit der Rotationsrichtung der Spannung der PLL ueberein.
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

entity Sollwertgenerator_main is
    Port (  --Steuersignale
            i_clk                       : in std_logic; 
            i_Start                     : in std_logic;
            i_Reset                     : in std_logic;
            o_Fertig_Sollwert           : out std_logic;
            --Daten in
            i_I_PCC_ref_alpha_UN        : in sfixed (10 downto -13);      -- Referenzgröße für die Vorseuerung
            i_I_PCC_ref_beta_UN         : in sfixed (10 downto -13);      -- Referenzgröße für die Vorseuerung
            i_U_PLL_UN_alpha            : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta            : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz für Vorsteuerung
            i_theta_UN                  : in sfixed (2 downto -21);       --Phasenwinkel des Netzes
            
            --Debugsignale 
            --d_U_PLL_Betrag_db           : out sfixed (10 downto -13);
            --d_theta_dreht_db            : out sfixed (2 downto -21);
            --d_U_C_ref_dreh_alpha_db     : out sfixed (10 downto -13);
            --d_U_C_ref_dreh_beta_db      : out sfixed (10 downto -13);
            
            --Daten out
            o_U_PLL_UN_alpha            : out sfixed (10 downto -13);
            o_jU_PLL_UN_beta            : out sfixed (10 downto -13);
            o_I_WR_ref_UN_alpha         : out sfixed (10 downto -13);
            o_I_WR_ref_UN_beta          : out sfixed (10 downto -13)
            
         );
end Sollwertgenerator_main;

architecture STRUCTURE of Sollwertgenerator_main is

-- ################################################################################################
-- component declaration

component resize_sfixed is
    Generic
(
    a : integer;        -- Eingangswert im Q-Format Qa.b
    b : integer;
    c : integer;        -- Ausgangswert im Q-Format Qc.d
    d : integer
);
Port (
i_ab  : in sfixed (a downto b);     --Eingangswert
o_cd  : out sfixed (c downto d)    --Ausgangswert
);
end component;


component Bilde_Betrag_Complex is
    Port (
            i_Clk                   : in STD_LOGIC; 
            i_Reset                 : in  STD_LOGIC; 
            i_Start                 : in  STD_LOGIC; 
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz fuer Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz fuer Vorsteuerung
            o_U_PLL_UN_ample        : out sfixed (10 downto -13); 
            o_Fertig                : out STD_LOGIC 
    );
end component;

component Addition_Winkel is
    Port (  --Steuersignale
            i_CLK           : in std_logic; 
            i_start         : in std_logic; 
            i_Reset         : in std_logic;
            o_fertig        : out std_logic; 
            
            --Daten in
			i_winkel_1 		: in sfixed (2 downto -21);
            i_winkel_2		: in sfixed (2 downto -21);
            
            --Daten out
            o_theta_Un_Rot  : out sfixed (2 downto -21)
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

component SR_latch_sum_3 is
  Port ( 
  i_clk : in std_logic;
  i_in_1  : in std_logic;
  i_in_2  : in std_logic;
  i_in_3  : in std_logic;
  o_Q   : out std_logic
  );
end component;

component KS_Rotation is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X       : in  sfixed (10 downto -13);
    i_Y       : in  sfixed (10 downto -13);
    i_theta   : in  sfixed ( 2 downto -21); -- in [-pi,pi], Ableitung entscheidet über Rotationsrichtung ?? << pruefen!
    o_A       : out sfixed (10 downto -13);
    o_B       : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end component;

component multiplizierer_of2_sf_generic is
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
    i_Faktor1		: in  sfixed (in_from1 downto in_downto1);
    i_Faktor2	  	: in  sfixed (in_from2 downto in_downto2);
    o_Produkt       : out sfixed (out_from downto out_downto)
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

-- ##################################################################################################################################
-- signal declaration

-- Steuersignale
signal r_fertig_betrag                  : std_logic; 
signal r_fertig_addition_pi_halbe       : std_logic; 
signal r_fertig_fuer_transf             : std_logic;
signal r_fertig_transf                  : std_logic;
signal r_fertig_berechung_strom_alpha   : std_logic;
signal r_fertig_berechung_strom_beta    : std_logic;
signal r_fertig_add_stroeme_alpha       : std_logic;
signal r_fertig_add_stroeme_beta        : std_logic;
signal r_Fertig_Sollwert                : std_logic;
signal r_fertig_Spannung_PLL_durch_Rot	: std_logic;

signal r_fertig_Inv_alpha               : std_logic; 
signal r_fertig_Inv_beta                : std_logic; 

-- Nach Transforamtion um die Richtig Rotationsrichtung beizubehalten (resize U PLL)
signal r_U_PLL_UN_alpha_re : sfixed (10 downto -13);
signal r_jU_PLL_UN_beta_re : sfixed (10 downto -13); 



-- Signale nach Betrag berechnen
signal r_U_PLL_Betrag : sfixed (10 downto -13);

-- Signale nach Berechnung des neuen Winkels
signal r_theta_dreht			: sfixed (2 downto -21);
constant c_pi_halbeconst		: sfixed (2 downto -21) := to_sfixed( 1.570796327,2,-21);

-- Transformations Signale 
constant c_Y_in                 : sfixed (10 downto -13) := to_sfixed (0,10,-13);
signal  r_U_C_ref_dreh_alpha    : sfixed (10 downto -13);
signal  r_U_C_ref_dreh_beta     : sfixed (10 downto -13);

-- Signale fuer Berechnung Strom Kondensatoren
constant c_omega_C_f_drei_alpha : sfixed (1 downto -25) := to_sfixed (0.0094247779,1,-25);
constant c_omega_C_f_drei_beta  : sfixed (1 downto -25) := to_sfixed (0.0094247779,1,-25);
signal r_I_C_ref_UN_alpha       : sfixed (10 downto -13);
signal r_I_C_ref_UN_alpha_inv   : sfixed (10 downto -13); 
signal r_I_C_ref_UN_beta        : sfixed (10 downto -13);
signal r_I_C_ref_UN_beta_inv   : sfixed (10 downto -13);

-- Signale Addition der Stroeme 
signal r_I_WR_ref_UN_alpha      : sfixed (10 downto -13);
signal r_I_WR_ref_UN_beta       : sfixed (10 downto -13);

begin
-- ################################################################################################
-- component instantiation
Resise_U_PLL_alpha : resize_sfixed 
    Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -7,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -13
)
Port map (
        i_ab  => i_U_PLL_UN_alpha,    --Eingangswert
        o_cd  => r_U_PLL_UN_alpha_re   --Ausgangswert
);

Resise_U_PLL_beta : resize_sfixed 
    Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -7,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -13
)
Port map (
        i_ab  => i_jU_PLL_UN_beta,   --Eingangswert
        o_cd  => r_jU_PLL_UN_beta_re   --Ausgangswert
);


Betrag_berechnen : Bilde_Betrag_Complex 
    Port map (
            i_Clk                   => i_clk,
            i_Reset                 => i_Reset,
            i_Start                 => i_Start,
            i_U_PLL_UN_alpha        => i_U_PLL_UN_alpha,
            i_jU_PLL_UN_beta        => i_jU_PLL_UN_beta,
            o_U_PLL_UN_ample        => r_U_PLL_Betrag,
            o_Fertig                => r_fertig_betrag
    );

Addiere_plus_pi_halbe : Addition_Winkel 
    Port map (  --Steuersignale
            i_CLK           => i_clk,
            i_start         => i_Start,
            i_Reset         => i_Reset,
            o_fertig        => r_fertig_addition_pi_halbe,
            
            --Daten in
			i_winkel_1 		=> c_pi_halbeconst, 
            i_winkel_2		=> i_theta_UN, 
            
            --Daten out
            o_theta_Un_Rot  => r_theta_dreht
    );

Fertig_abgleich : SR_latch_sum_2 
  Port map ( 
  i_clk     => i_clk, 
  i_S1      => r_fertig_addition_pi_halbe, 
  i_S2      => r_fertig_betrag, 
  o_Q       => r_fertig_fuer_transf 
  );


Polar_to_Kat : KS_Rotation 
  Port map( 
    i_Clk       => i_clk, 
    i_Reset     => i_Reset, 
    i_Start     => r_fertig_fuer_transf, 
    i_X         => r_U_PLL_Betrag, 
    i_Y         => c_Y_in, 
    i_theta     => r_theta_dreht, 
    o_A         => r_U_C_ref_dreh_alpha, 
    o_B         => r_U_C_ref_dreh_beta, 
    o_Fertig    => r_fertig_transf
  );
  
  
--Polar_to_Kat_PLL_fuer_richtig_rot_richtung : KS_Rotation 
--  Port map( 
--    i_Clk       => i_clk, 
--    i_Reset     => i_Reset, 
--    i_Start     => r_fertig_fuer_transf, 
--    i_X         => r_U_PLL_Betrag, 
--    i_Y         => c_Y_in, 
--    i_theta     => i_theta_UN, 
--    o_A         => r_U_PLL_UN_alpha_re, 
--    o_B         => r_jU_PLL_UN_beta_re, 
--    o_Fertig    => r_fertig_Spannung_PLL_durch_Rot
--  );



Berechne_Strom_Kondensator_alpha : multiplizierer_of2_sf_generic 
Generic map (
    in_from1        => 10, 
    in_downto1      => -13, 
    in_from2        => 1, 
    in_downto2      => -25, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_transf,  
    o_Fertig        => r_fertig_berechung_strom_alpha, 
    i_Faktor1       => r_U_C_ref_dreh_alpha, 
    i_Faktor2       => c_omega_C_f_drei_alpha, 
    o_Produkt       => r_I_C_ref_UN_alpha 
);

invertiere_Strom_Alpha :  invertierung_sf_generic 
  Generic map (
    sig_range_from => 10, 
    sig_range_downto => 13 
  )
  Port map(
    i_clk           => i_clk,
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_berechung_strom_alpha,
    o_Fertig        => r_fertig_Inv_alpha, 
    i_in            => r_I_C_ref_UN_alpha,
    o_out           => r_I_C_ref_UN_alpha_inv
  );
  
  invertiere_Strom_Beta :  invertierung_sf_generic 
  Generic map (
    sig_range_from => 10, 
    sig_range_downto => 13 
  )
  Port map(
    i_clk           => i_clk,
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_berechung_strom_beta,
    o_Fertig        => r_fertig_Inv_beta, 
    i_in            => r_I_C_ref_UN_beta,
    o_out           => r_I_C_ref_UN_beta_inv
  );

Berechne_Strom_Kondensator_beta : multiplizierer_of2_sf_generic 
Generic map (
    in_from1        => 10, 
    in_downto1      => -13, 
    in_from2        => 1, 
    in_downto2      => -25, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_transf,  
    o_Fertig        => r_fertig_berechung_strom_beta, 
    i_Faktor1       => r_U_C_ref_dreh_beta, 
    i_Faktor2       => c_omega_C_f_drei_beta, 
    o_Produkt       => r_I_C_ref_UN_beta
);

I_C_ref_Un_alpha_add_I_WR_Un_alpha : addierer_sf_generic 
Generic map (
    in_from1        => 10, 
    in_downto1      => -13, 
    in_from2        => 10, 
    in_downto2      => -13, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_Inv_alpha, 
    o_Fertig        => r_fertig_add_stroeme_alpha, 
    i_Summand_1     => r_I_C_ref_UN_alpha_inv, 
    i_Summand_2     => i_I_PCC_ref_alpha_UN, 
    o_Summe         => r_I_WR_ref_UN_alpha 
);

I_C_ref_Un_beta_add_I_WR_Un_beta : addierer_sf_generic 
Generic map (
    in_from1        => 10, 
    in_downto1      => -13, 
    in_from2        => 10, 
    in_downto2      => -13, 
    out_from        => 10, 
    out_downto      => -13 
)
    Port map (
    i_Clk           => i_clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_Inv_beta, 
    o_Fertig        => r_fertig_add_stroeme_beta, 
    i_Summand_1     => r_I_C_ref_UN_beta_inv, 
    i_Summand_2     => i_I_PCC_ref_beta_UN, 
    o_Summe         => r_I_WR_ref_UN_beta 
);


Fertig_add_Stroeme_und_Spannung_PLL : SR_latch_sum_2 
  Port map ( 
  i_clk   => i_clk, 
  i_S1  => r_fertig_add_stroeme_beta,
  i_S2  => r_fertig_add_stroeme_alpha,
  o_Q     => r_Fertig_Sollwert
  );


--Fertig_add_Stroeme : SR_latch_sum_2 
--  Port map ( 
--  i_clk     => i_clk, 
--  i_S1      => r_fertig_add_stroeme_beta, 
--  i_S2      => r_fertig_add_stroeme_alpha, 
--  o_Q        
--  );

-- ################################################################################################
--# combinational assignments

o_I_WR_ref_UN_alpha     <= r_I_WR_ref_UN_alpha; 
o_I_WR_ref_UN_beta      <= r_I_WR_ref_UN_beta; 
o_Fertig_Sollwert       <= r_Fertig_Sollwert; 
o_U_PLL_UN_alpha        <= r_U_PLL_UN_alpha_re; 
o_jU_PLL_UN_beta        <= r_jU_PLL_UN_beta_re; 

--d_U_PLL_Betrag_db       <= r_U_PLL_Betrag; 
--d_theta_dreht_db        <= r_theta_dreht; 
--d_U_C_ref_dreh_alpha_db <= r_I_C_ref_UN_alpha; 
--d_U_C_ref_dreh_beta_db  <= r_I_C_ref_UN_beta; 

end STRUCTURE;
