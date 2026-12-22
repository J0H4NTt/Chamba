----------------------------------------------------------------------------------
-- Company: Ruhr Universität Bochum, Institut EI, Lehrstuhl ENESYS
-- Engineer: Benedikt Lammersmann
-- 
-- Create Date: 13-Jul-2020 23:08:50
-- Design Name: FPGA-Implementierung
-- Module Name: Eigene_Typen_pkg
-- Project Name: Masterarbeit Spannungseinpraegende FCS-MPC eines Netzumrichters
-- Target Devices: ENESYS FPGA-Board V1.0
-- Tool Versions: Vivado 2017.1, MATLAB 2017b
-- Description: 
-- Eigene Typendefinition durch Records für den Zustand der Regelstrecke sowie
-- für die Eingangsgrößen. Zusätzlich werden Initialisiersierungswerte für die
-- Typen angelegt, wobei dort mit dem Wert 0.0 initialisiert wird.
-- Dependencies: 
-- - fixed_pkg 
-- Revision:
-- AnpassungenToDos - 21735336668b6095b96c998167b84cd7e48f493d
-- Additional Comments:
-- Diese Datei wurde aus MATLAB heraus generiert!
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
--library ieee_proposed;
--use ieee_proposed.fixed_pkg.all;
use ieee.fixed_pkg.all;
use IEEE.NUMERIC_STD.ALL;

package EigeneTypen_pkg is

  -- ADC-Messwerte:
  type t_ADC_Messwerte is record
    ADC_1_Kanal_1 : SIGNED(13 downto 0);
    ADC_1_Kanal_2 : SIGNED(13 downto 0);
    ADC_1_Kanal_3 : SIGNED(13 downto 0);
    ADC_1_Kanal_4 : SIGNED(13 downto 0);
    ADC_1_Kanal_5 : SIGNED(13 downto 0);
    ADC_1_Kanal_6 : SIGNED(13 downto 0);
    ADC_1_Kanal_7 : SIGNED(13 downto 0);
    ADC_1_Kanal_8 : SIGNED(13 downto 0);
    ADC_2_Kanal_1 : SIGNED(13 downto 0);
    ADC_2_Kanal_2 : SIGNED(13 downto 0);
    ADC_2_Kanal_3 : SIGNED(13 downto 0);
    ADC_2_Kanal_4 : SIGNED(13 downto 0);
    ADC_2_Kanal_5 : SIGNED(13 downto 0);
    ADC_2_Kanal_6 : SIGNED(13 downto 0);
    ADC_2_Kanal_7 : SIGNED(13 downto 0);
    ADC_2_Kanal_8 : SIGNED(13 downto 0);
  end record t_ADC_Messwerte;

  -- ADC-Status:
  type t_ADC_Status is record
	SamplingFertig : STD_LOGIC;
	AuslesenFertig : STD_LOGIC;
	FehlerKeinBusy : STD_LOGIC;
	FehlerKeinFirstDataSync : STD_LOGIC;
  end record t_ADC_Status;

  constant c_ADC_Messwerte_Init : t_ADC_Messwerte := (others => (others => '0'));

  constant c_ADC_Messwerte_slv_Breite : natural := 224;
  function ADC_Messwerte_2_SLV(Messwerte : t_ADC_Messwerte) return STD_LOGIC_VECTOR;
  function SLV_2_ADC_Messwerte(Messwerte_slv : STD_LOGIC_VECTOR) return t_ADC_Messwerte;
  
  -- Sollwerte: (D-Q und alpha-beta)
  type t_Sollwerte_alpha_beta is record
    w_alpha : sfixed(10 downto -7);
    w_beta  : sfixed(10 downto -7);
  end record t_Sollwerte_alpha_beta;

  type t_Sollwerte_D_Q is record
    w_D : sfixed(10 downto -7);
    w_Q : sfixed(10 downto -7);
  end record t_Sollwerte_D_Q;

  subtype t_Phi is sfixed(2 downto -22);
  
  constant c_Phi_Init       : t_Phi := (others => '0');
  constant c_Phi_slv_Breite : natural := 25;

  type t_Sollwerte_Omega_Ts_Phi is record
    w_Omega_Ts : t_Phi;
    w_Phi      : t_Phi;
    Phi_Update : STD_LOGIC;
  end record t_Sollwerte_Omega_Ts_Phi;

  constant c_Sollwerte_alpha_beta_Init   : t_Sollwerte_alpha_beta := ( w_alpha => (others => '0'), w_beta  => (others => '0') );
  constant c_Sollwerte_D_Q_Init          : t_Sollwerte_D_Q := ( w_D => (others => '0'), w_Q => (others => '0') );
  constant c_Sollwerte_Omega_Ts_Phi_Init : t_Sollwerte_Omega_Ts_Phi := ( w_Omega_Ts => (others => '0'), w_Phi => (others => '0'), Phi_Update => '0');

end package EigeneTypen_pkg;

package body EigeneTypen_pkg is

  function ADC_Messwerte_2_SLV(Messwerte : t_ADC_Messwerte) return STD_LOGIC_VECTOR is
    variable erg : STD_LOGIC_VECTOR(c_ADC_Messwerte_slv_Breite - 1 downto 0);
  begin
    erg := std_logic_vector(Messwerte.ADC_2_Kanal_8) & std_logic_vector(Messwerte.ADC_2_Kanal_7) & std_logic_vector(Messwerte.ADC_2_Kanal_6) & std_logic_vector(Messwerte.ADC_2_Kanal_5) &
           std_logic_vector(Messwerte.ADC_2_Kanal_4) & std_logic_vector(Messwerte.ADC_2_Kanal_3) & std_logic_vector(Messwerte.ADC_2_Kanal_2) & std_logic_vector(Messwerte.ADC_2_Kanal_1) & 
           std_logic_vector(Messwerte.ADC_1_Kanal_8) & std_logic_vector(Messwerte.ADC_1_Kanal_7) & std_logic_vector(Messwerte.ADC_1_Kanal_6) & std_logic_vector(Messwerte.ADC_1_Kanal_5) &
           std_logic_vector(Messwerte.ADC_1_Kanal_4) & std_logic_vector(Messwerte.ADC_1_Kanal_3) & std_logic_vector(Messwerte.ADC_1_Kanal_2) & std_logic_vector(Messwerte.ADC_1_Kanal_1); 
    return erg;
  end function;

  function SLV_2_ADC_Messwerte(Messwerte_slv : STD_LOGIC_VECTOR) return t_ADC_Messwerte is
    variable erg : t_ADC_Messwerte;
  begin
    erg.ADC_1_Kanal_1 := SIGNED(Messwerte_slv(13 downto 0));
    erg.ADC_1_Kanal_2 := SIGNED(Messwerte_slv(27 downto 14));
    erg.ADC_1_Kanal_3 := SIGNED(Messwerte_slv(41 downto 28));
    erg.ADC_1_Kanal_4 := SIGNED(Messwerte_slv(55 downto 42));
    erg.ADC_1_Kanal_5 := SIGNED(Messwerte_slv(69 downto 56));
    erg.ADC_1_Kanal_6 := SIGNED(Messwerte_slv(83 downto 70));
    erg.ADC_1_Kanal_7 := SIGNED(Messwerte_slv(97 downto 84));
    erg.ADC_1_Kanal_8 := SIGNED(Messwerte_slv(111 downto 98));
    erg.ADC_2_Kanal_1 := SIGNED(Messwerte_slv(125 downto 112));
    erg.ADC_2_Kanal_2 := SIGNED(Messwerte_slv(139 downto 126));
    erg.ADC_2_Kanal_3 := SIGNED(Messwerte_slv(153 downto 140));
    erg.ADC_2_Kanal_4 := SIGNED(Messwerte_slv(167 downto 154));
    erg.ADC_2_Kanal_5 := SIGNED(Messwerte_slv(181 downto 168));
    erg.ADC_2_Kanal_6 := SIGNED(Messwerte_slv(195 downto 182));
    erg.ADC_2_Kanal_7 := SIGNED(Messwerte_slv(209 downto 196));
    erg.ADC_2_Kanal_8 := SIGNED(Messwerte_slv(223 downto 210));
    return erg;
  end function;

end package body EigeneTypen_pkg;
