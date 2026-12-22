----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.08.2025 11:22:51
-- Design Name: 
-- Module Name: Control_Zu_Soll - STRUCTURE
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
use IEEE.NUMERIC_STD.ALL;
use ieee.fixed_pkg.all;
-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Mehrgroessenregler_I_WR is
    Port (  -- Steursignale
            i_clk                   : in std_logic;
            i_Start                 : in std_logic;
            i_reset                 : in std_logic;
            
            -- Eingangssignale
            i_I_PCC_ref_alpha_UN    : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            i_I_PCC_ref_beta_UN     : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13);  --Strom Wechselrichter       
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_theta_UN              : in sfixed (2 downto -21);     --Phasenwinkel des Netzes
			i_Zustandsreglerkonstante : in sfixed (7 downto -5);
            
            -- Debugsignale
            --d_U_PLL_Betrag_db       : out sfixed (10 downto -13);
            --d_theta_dreht_db        : out sfixed ( 2 downto -21);
            --d_U_C_ref_dreh_alpha_db : out sfixed (10 downto -13);
            --d_U_C_ref_dreh_beta_db  : out sfixed (10 downto -13);
            --d_U_WR_UN_alpha_db      : out sfixed (10 downto -13);
            --d_U_WR_UN_beta_db       : out sfixed (10 downto -13);
            --d_I_WR_ref_UN_alpha_db  : out sfixed (10 downto -13);
            --d_I_WR_ref_UN_beta_db   : out sfixed (10 downto -13);
            --d_I_WR_UN_alpha_db      : out sfixed (10 downto -13);
            --d_I_WR_UN_beta_db       : out sfixed (10 downto -13);
            --d_test_theta_SH_X_db    : out sfixed (10 downto -13); 
            --d_test_theta_SH_Y_db    : out sfixed (10 downto -13); 
            
            --d_fertig_SH             : out std_logic; 
            --d_fertig_sollwertgnerator : out std_logic; 
            
            
            -- Ausgangssignale 
            o_fertig_zustandsregler : out std_logic; 
            
            o_U_ref_mod_UN_a        : out sfixed (10 downto -13);
            o_U_ref_mod_UN_b        : out sfixed (10 downto -13);
            o_U_ref_mod_UN_c        : out sfixed (10 downto -13)
          
          );
end Mehrgroessenregler_I_WR;



architecture STRUCTURE of Mehrgroessenregler_I_WR is
-- ##################################################################################################################################
-- component declaration

component Sample_and_Hold_Zu_Soll is
    Port ( 
            i_clk           : in std_logic;
            i_Reset         : in std_logic;
            i_Start         : in std_logic;
            
            
            i_I_PCC_ref_alpha_UN    : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            i_I_PCC_ref_beta_UN     : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13);  --Strom Wechselrichter       
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            i_theta_UN              : in sfixed (2 downto -21);     --Phasenwinkel des Netzes
            
            
            o_Fertig                : out std_logic;
            
            o_I_PCC_ref_alpha_UN    : out sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            o_I_PCC_ref_beta_UN     : out sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
            o_I_WR_UN_alpha         : out sfixed (10 downto -13); --Strom Wechselrichter
            o_I_WR_UN_beta          : out sfixed (10 downto -13);  --Strom Wechselrichter       
            o_U_PLL_UN_alpha        : out sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            o_jU_PLL_UN_beta        : out sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
            o_theta_UN              : out sfixed (2 downto -21)     --Phasenwinkel des Netzes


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

component Sollwertgenerator_main is
    Port  (
            i_clk                   : in std_logic;
            i_Start                 : in std_logic;
            o_Fertig_Sollwert       : out std_logic;
            i_Reset                 : in std_logic;
            
            i_I_PCC_ref_alpha_UN    : in sfixed (10 downto -13);      -- Referenzgröße für die Vorseuerung
            i_I_PCC_ref_beta_UN     : in sfixed (10 downto -13);      -- Referenzgröße für die Vorseuerung
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz für Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz für Vorsteuerung
            i_theta_UN              : in sfixed (2 downto -21);       --Phasenwinkel des Netzes
            
            --Debugsignale 
            --d_U_PLL_Betrag_db       : out sfixed (10 downto -13);
            --d_theta_dreht_db        : out sfixed (2 downto -21);
            --d_U_C_ref_dreh_alpha_db : out sfixed (10 downto -13);
            --d_U_C_ref_dreh_beta_db  : out sfixed (10 downto -13);
            
            
            o_U_PLL_UN_alpha        : out sfixed (10 downto -13);
            o_jU_PLL_UN_beta        : out sfixed (10 downto -13);
            o_I_WR_ref_UN_alpha     : out sfixed (10 downto -13);
            o_I_WR_ref_UN_beta      : out sfixed (10 downto -13)
         );
end component;

component Zustandsregler_main is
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
-- ##################################################################################################################################
-- signal declaration
signal clk                          : std_logic;
signal r_Start                      : std_logic;
signal r_fertig_SH                  : std_logic;    
-- Sample and hold
signal r_I_PCC_ref_alpha_UN_SH      : sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
signal r_I_PCC_ref_beta_UN_SH       : sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung    
signal r_I_WR_UN_alpha_SH           : sfixed (10 downto -13); -- Strom Wechselrichter
signal r_I_WR_UN_beta_SH            : sfixed (10 downto -13);  -- Strom Wechselrichter
signal r_U_PLL_UN_alpha_SH          : sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_jU_PLL_UN_beta_SH          : sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_theta_UN_SH                : sfixed (2 downto -21);     --Phasenwinkel des Netzes

--Sollwertgenerator in          
signal r_I_PCC_ref_alpha_UN         : sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
signal r_I_PCC_ref_beta_UN          : sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung    
signal r_U_PLL_UN_alpha             : sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_jU_PLL_UN_beta             : sfixed (10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_jU_PLL_UN_beta_inv         : sfixed (10 downto -7); 
signal r_theta_UN                   : sfixed (2 downto -21);     --Phasenwinkel des Netzes

-- Sollwertgenerator out
signal r_I_WR_ref_UN_alpha          :  sfixed (10 downto -13);
signal r_I_WR_ref_UN_beta           :  sfixed (10 downto -13);
signal r_Fertig_Rueckdrehung        : std_logic; 
signal r_Fertig_Sollwert            : std_logic;

--Zustandsregler in
signal r_Zustandsreglerkonstante	: sfixed (7 downto -5); 
signal r_I_WR_UN_alpha              : sfixed (10 downto -13); --Strom Wechselrichter
signal r_I_WR_UN_beta               : sfixed (10 downto -13);  --Strom Wechselrichter
signal r_U_PLL_UN_alpha_re          : sfixed (10 downto -13);    -- Spannungsvorgabe Netz für Vorsteuerung
signal r_jU_PLL_UN_beta_re          : sfixed (10 downto -13);    -- Spannungsvorgabe Netz für Vorsteuerung
signal d_Vorst_Alpha                : signed (13 downto 0); 
signal d_Vorst_Beta                 : signed (13 downto 0);

attribute mark_debug : string;

attribute mark_debug of d_Vorst_Alpha : signal is "true"; 
attribute mark_debug of d_Vorst_Beta : signal is "true"; 

--Zustandsregler out
signal r_fertig_Zustandsregler      : std_logic;
signal r_U_ref_mod_UN_a             : sfixed (10 downto -13); 
signal r_U_ref_mod_UN_b             : sfixed (10 downto -13);
signal r_U_ref_mod_UN_c             : sfixed (10 downto -13);

--Debugsignale
signal d_U_PLL_Betrag               : sfixed (10 downto -13);
signal d_theta_dreht                : sfixed ( 2 downto -21);
signal d_U_C_ref_dreh_alpha         : sfixed (10 downto -13);
signal d_U_C_ref_dreh_beta          : sfixed (10 downto -13);
signal d_U_WR_UN_alpha              : sfixed (10 downto -13);
signal d_U_WR_UN_beta               : sfixed (10 downto -13);
--signal d_I_WR_UN_alpha              : sfixed (10 downto -13); 
--signal d_I_WR_UN_beta               : sfixed (10 downto -13); 

-- Test Theta nach Sample and Hold
constant c_X_cosnt                  : sfixed (10 downto -13) := to_sfixed(220.00,10,-13); 
constant c_Y_const                  : sfixed (10 downto -13) := to_sfixed(084.21,10,-13); 
signal r_test_theta_SH_X     : sfixed (10 downto -13);
signal r_test_theta_SH_Y     : sfixed (10 downto -13);


begin
-- ##################################################################################################################################
-- component instantiation

--Sample_and_Hold :  Sample_and_Hold_Zu_Soll 
--    Port map ( 
--            i_clk                   => i_clk,
--            i_Reset                 => i_reset,
--            i_Start                 => r_Start,
            
--            i_I_PCC_ref_alpha_UN    => r_I_PCC_ref_alpha_UN,
--            i_I_PCC_ref_beta_UN     => r_I_PCC_ref_beta_UN,
--            i_I_WR_UN_alpha         => r_I_WR_UN_alpha,
--            i_I_WR_UN_beta          => r_I_WR_UN_beta,
--            i_U_PLL_UN_alpha        => r_U_PLL_UN_alpha,
--            i_jU_PLL_UN_beta        => r_jU_PLL_UN_beta,
--            i_theta_UN              => r_theta_UN,
            
            
--            o_Fertig                => r_fertig_SH,
            
--            o_I_PCC_ref_alpha_UN    => r_I_PCC_ref_alpha_UN_SH,
--            o_I_PCC_ref_beta_UN     => r_I_PCC_ref_beta_UN_SH,
--            o_I_WR_UN_alpha         => r_I_WR_UN_alpha_SH,
--            o_I_WR_UN_beta          => r_I_WR_UN_beta_SH,
--            o_U_PLL_UN_alpha        => r_U_PLL_UN_alpha_SH,
--            o_jU_PLL_UN_beta        => r_jU_PLL_UN_beta_SH,
--            o_theta_UN              => r_theta_UN_SH
--);


rotation_Aendern : invertierung_sf_generic
generic Map (
sig_range_from => 10, 
sig_range_downto => 7
)
Port map (
    i_clk      => i_clk,
    i_Reset    => '0', 
    i_Start    => r_Start, 
    o_Fertig   => r_Fertig_Rueckdrehung,  
    i_in       => r_jU_PLL_UN_beta, 
    o_out      => r_jU_PLL_UN_beta_inv

); 


Sollwertgenerator : Sollwertgenerator_main
    Port map  (
            i_clk                   => i_clk,
            i_Start                 => r_Fertig_Rueckdrehung,
            o_Fertig_Sollwert       => r_Fertig_Sollwert,
            i_Reset                 => i_reset,     
            
            i_I_PCC_ref_alpha_UN    => r_I_PCC_ref_alpha_UN,
            i_I_PCC_ref_beta_UN     => r_I_PCC_ref_beta_UN,
            i_U_PLL_UN_alpha        => r_U_PLL_UN_alpha,
            i_jU_PLL_UN_beta        => r_jU_PLL_UN_beta_inv,
            i_theta_UN              => r_theta_UN,
            
            --d_U_PLL_Betrag_db       => d_U_PLL_Betrag, 
            --d_theta_dreht_db        => d_theta_dreht, 
            --d_U_C_ref_dreh_alpha_db => d_U_C_ref_dreh_alpha, 
            --d_U_C_ref_dreh_beta_db  => d_U_C_ref_dreh_beta, 
             
            o_U_PLL_UN_alpha        => r_U_PLL_UN_alpha_re, 
            o_jU_PLL_UN_beta        => r_jU_PLL_UN_beta_re, 
            o_I_WR_ref_UN_alpha     => r_I_WR_ref_UN_alpha,
            o_I_WR_ref_UN_beta      => r_I_WR_ref_UN_beta
);
         
         
Zustandsregler : Zustandsregler_main
  Port map (
            i_clk                   => i_clk,
            i_Startet               => r_Fertig_Sollwert,
            i_Reset                 => i_reset,
            o_Fertig                => r_fertig_Zustandsregler,
            
			i_Zustandsreglerkonstante => r_Zustandsreglerkonstante, 
			
            i_I_WR_ref_UN_alpha     => r_I_WR_ref_UN_alpha,
            i_I_WR_ref_UN_beta      => r_I_WR_ref_UN_beta,
            i_I_WR_UN_alpha         => r_I_WR_UN_alpha,
            i_I_WR_UN_beta          => r_I_WR_UN_beta,
            
            i_U_PLL_UN_alpha        => r_U_PLL_UN_alpha_re,
            i_jU_PLL_UN_beta        => r_jU_PLL_UN_beta_re,
            
            d_U_WR_UN_alpha_db      => d_U_WR_UN_alpha,
            d_U_WR_UN_beta_db       => d_U_WR_UN_beta,
            
            o_U_ref_mod_UN_a        => r_U_ref_mod_UN_a,
            o_U_ref_mod_UN_b        => r_U_ref_mod_UN_b,
            o_U_ref_mod_UN_c        => r_U_ref_mod_UN_c
            
);


--Test_Theta_sh : KS_Rotation 
--  Port map( 
--    i_Clk       => i_clk, 
--    i_Reset     => i_reset, 
--    i_Start     => r_fertig_SH, 
--    i_X         => c_X_cosnt, 
--    i_Y         => c_Y_const, 
--    i_theta     => r_theta_UN_SH, -- in [-pi,pi], Ableitung entscheidet über Rotationsrichtung ?? << pruefen!
--    o_A         => r_test_theta_SH_X, 
--    o_B         => r_test_theta_SH_Y, 
--    o_Fertig    => open 
--  );



-- ##################################################################################################################################
--# combinational assignments
r_I_PCC_ref_alpha_UN    <= i_I_PCC_ref_alpha_UN;
r_I_PCC_ref_beta_UN     <= i_I_PCC_ref_beta_UN;
r_I_WR_UN_alpha         <= i_I_WR_UN_alpha;
r_I_WR_UN_beta          <= i_I_WR_UN_beta;
r_U_PLL_UN_alpha        <= i_U_PLL_UN_alpha;
r_jU_PLL_UN_beta        <= i_jU_PLL_UN_beta;
r_theta_UN              <= i_theta_UN;
r_Start                 <= i_Start;
r_Zustandsreglerkonstante <= i_Zustandsreglerkonstante; 


o_fertig_zustandsregler     <= r_fertig_Zustandsregler; 

o_U_ref_mod_UN_a        <= r_U_ref_mod_UN_a;
o_U_ref_mod_UN_b        <= r_U_ref_mod_UN_b;
o_U_ref_mod_UN_c        <= r_U_ref_mod_UN_c;


-- Debugsignale 
--d_U_PLL_Betrag_db       <= d_U_PLL_Betrag; 
--d_theta_dreht_db        <= d_theta_dreht; 
--d_U_C_ref_dreh_alpha_db <= d_U_C_ref_dreh_alpha; 
--d_U_C_ref_dreh_beta_db  <= d_U_C_ref_dreh_beta; 
--d_U_WR_UN_alpha_db      <= d_U_WR_UN_alpha;
--d_U_WR_UN_beta_db       <= d_U_WR_UN_beta;
--d_I_WR_ref_UN_alpha_db  <= r_I_WR_ref_UN_alpha; 
--d_I_WR_ref_UN_beta_db   <= r_I_WR_ref_UN_beta; 
--d_I_WR_UN_alpha_db      <= r_I_WR_UN_alpha_SH;
--d_I_WR_UN_beta_db       <= r_I_WR_UN_beta_SH;
--d_Vorst_Alpha  <= to_signed( resize(r_U_PLL_UN_alpha_re*to_sfixed( 10, 4,0), 13, 0) , d_Vorst_Alpha);
--d_Vorst_Beta  <= to_signed( resize(r_jU_PLL_UN_beta_re*to_sfixed( 10, 4,0), 13, 0) , d_Vorst_Beta);
--d_Vorst_Alpha    <= r_U_PLL_UN_alpha_re; --r_test_theta_SH_X; 
--d_Vorst_Beta    <= r_jU_PLL_UN_beta_re; --r_test_theta_SH_Y; 

--d_fertig_SH                 <= r_fertig_SH; 
--d_fertig_sollwertgnerator   <= r_Fertig_Sollwert; 



end STRUCTURE;






