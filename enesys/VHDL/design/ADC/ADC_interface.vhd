----------------------------------------------------------------------------------
-- Company: Ruhr Universit??t Bochum, Institut EI, Lehrstuhl ENESYS
-- Engineer: Benedikt Lammersmann
-- 
-- Create Date: 20-Apr-2020 17:57:02
-- Design Name: FPGA-Implementierung
-- Module Name: ADC_Interface
-- Project Name: Masterarbeit Spannungseinpraegende FCS-MPC eines Netzumrichters
-- Target Devices: ENESYS FPGA-Board V1.0
-- Tool Versions: Vivado 2017.1, MATLAB 2017b
-- Description: 
-- Dieses Modul stellt die Schnittstelle zu den ADC-ICs auf der FPGA-Platine bereit.
-- Dependencies: 
-- - EigeneTypen_pkg 
-- Revision:
-- master - e09f128ebf6efdca2fac03abd3f1740aeda19638
-- Additional Comments:
-- 
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.EigeneTypen_pkg.ALL;
USE ieee.math_real.ceil;
--library UNISIM;
--use UNISIM.VComponents.all;


entity ADC_Interface is
    Generic ( i_Clk_Period_ns : real );

    Port ( 
        -- Input von anderen FPGA-Module:
        i_Clk            : in STD_LOGIC;
        i_Reset          : in STD_LOGIC;
        i_StarteCycle    : in STD_LOGIC;

        -- Input vom ADC:
        i_ADC1_BUSY      : in STD_LOGIC;
        i_ADC1_FRSTDATA  : in STD_LOGIC;
        i_ADC1_DATA      : in STD_LOGIC_VECTOR ( 15 downto 0 );

        i_ADC2_BUSY      : in STD_LOGIC;
        i_ADC2_FRSTDATA : in STD_LOGIC;
        i_ADC2_DATA      : in STD_LOGIC_VECTOR ( 15 downto 0 );

        -- Output zum ADC:
        o_ADC_CONVST     : out STD_LOGIC;
        o_ADC_RESET      : out STD_LOGIC;
        o_ADC_CS         : out STD_LOGIC;
        o_ADC_RD         : out STD_LOGIC;

        o_ADC_OS_0       : out STD_LOGIC;
        o_ADC_OS_1       : out STD_LOGIC;
        o_ADC_OS_2       : out STD_LOGIC;

        -- Output an andere FPGA-Module:
        o_ADC_Messewerte : out t_ADC_Messwerte;
        o_SamplingFertig : out STD_LOGIC;
        o_AuslesenFertig : out STD_LOGIC;
        o_FehlerKeinBusy : out STD_LOGIC;
        o_FehlerKeinFrstDataSync : out STD_LOGIC
    );
end entity ADC_Interface;

architecture Behavioral of ADC_Interface is
--# component declaration
    -- none
    
--# signal declaration
type state_type is (S_MACHE_RESET,
                    S_WARTE_BEREIT,
                    S_WARTE_START,
                    S_STARTE_SAMPLING,
                    S_STARTE_AUSLESEN_V1,
                    S_LESE_V1,
                    S_WARTE_RD_LOW_PULSE_WIDTH_V_1,
                    S_WARTE_RD_HIGH_PULSE_WIDTH_V_1,
                    S_STARTE_AUSLESEN_V_I,
                    S_LESE_V_I,
                    S_WARTE_RD_LOW_PULSE_WIDTH_V_I,
                    S_WARTE_RD_HIGH_PULSE_WIDTH_V_I,
                    S_ABZWEIGUNG_WIEDERHOLUNG,
                    S_AUSLESEN_FERTIG,
                    S_SAMPLING_FERTIG,
                    S_FEHLER_KEIN_BUSY,
                    S_FEHLER_KEIN_FRST_DATA_SYNC);

-- Signale die den Zustandsautomtaten Beschreiben:
-- 	state: 		Aktueller Zustand des Automaten.
-- 	next_state: 	Nachfolgezustand bei der naechsten Taktflanke, wird im
--			kombinatorischen Prozess NEXT_STATE_DECODE ermittelt.
signal state, next_state : state_type := S_MACHE_RESET;
--attribute fsm_encoding : string;
--attribute fsm_encoding of state : signal is "sequential";

-- Gemeinsame ADC Signale:
signal ADC_CONVST : STD_LOGIC; -- Steigende Flake startet Sampling
signal ADC_RD : STD_LOGIC; -- Fallende Flanke starten Lesevorgang
signal ADC_RESET : STD_LOGIC; -- Logisches HIGH f?hrt zu RESET.

-- Taktsynchrone Variante dieser Signale, um Glitches zu vermeiden:
signal Ausgabe_ADC_CONVST : STD_LOGIC; 
signal Ausgabe_ADC_RD : STD_LOGIC;
signal Ausgabe_ADC_RESET : STD_LOGIC;

-- Signale die jeder ADC fuer sich hat. Diese werden Taktsynchron aus den Eingaengen eingelesen:
signal Eingabe_ADC_1_DATA, Eingabe_ADC_2_DATA : STD_LOGIC_VECTOR(15 downto 0); -- 16 Bit Datenwert der an den DB15-DB0 Pins ausgegeben wird.
signal Eingabe_ADC_1_BUSY, Eingabe_ADC_2_BUSY : STD_LOGIC;
signal Eingabe_ADC_1_FRSTDATA, Eingabe_ADC_2_FRSTDATA : STD_LOGIC;
    
-- Signale, dass das Startsignal und die Feritgsignale verzeogert und damit die Zustandsautomaten entkoppelt:
signal Eingabe_Start : STD_LOGIC := '0';
signal AusgabeAuslesenFertig : STD_LOGIC;
signal AusgabeSamplingFertig : STD_LOGIC;
signal AusgabeFehlerKeinBusy : STD_LOGIC;
signal AusgabeFehlerKeinFrstDataSync : STD_LOGIC;

-- Ausgaberegister fuer die gemessenen Signale:
type t_MesswerteArray is array(1 to 8) of STD_LOGIC_VECTOR(15 downto 0);
signal MesswerteRegisterADC1 : t_MesswerteArray;
signal MesswerteRegisterADC2 : t_MesswerteArray;
--signal AusgabeMesswerte : t_ADC_Messwerte;

-- Counter zur Sicherstellung des ADC-Timings:
signal counter_Cycles, Next_counter_Cycles : integer range 0 to (natural(ceil(500.0 / i_Clk_Period_ns))) := 0; -- Counter kann maximal 500 ns abstoppen.

-- Counter fuer internen Ablauf:
signal counter_I, Next_counter_I : integer range 0 to 8+1; -- Auslesen von Kanal 1-8. 9 erforderlich fuer Abbruchbedingung.

-- Konstanten:

-- Konstanten fuer ADC-Timing:
-- +1 Beruecksichtigt verzoegerungen durch Flip-Flpo eingangs und Ausgangsstufen.
constant c_t_Reset : natural := natural(ceil(5*50.0 / i_Clk_Period_ns))+1; -- 50ns. RESET HIGH PULSE WIDTH: So lange muss das RESET-Signal gehalten werden.
constant c_t_7 : natural := natural(ceil(5*25.0 / i_Clk_Period_ns))+1; -- 25 ns. Minimum delay between RESET low to CONVST x high: So lange muss mindestens nach einem Reset gewartet werden bis wieder gesampeld werden kann.
constant c_t_1 : natural := natural(ceil(1*40.0 / i_Clk_Period_ns))+1; -- 40 ns. CONVST x high to BUSY high: Nach maximal 40 ns muss der ADC in den BUSY Modus uebergegangen sein, sonst stimmt etwas nicht.
constant c_t_26 : natural := natural(ceil(1*30.0 / i_Clk_Period_ns))+1; -- 30 ns. Delay from RD falling edge to FRSTDATA high: Nach maximal 30 ns muss der ADC bei beim Auslesen von V1 das FRSTDATA Signal geben, sonst stimmt etwas nicht.
constant c_t_10 : natural := natural(ceil(1*32.0 / i_Clk_Period_ns))+1; -- 32 ns. RD low pulse width: So lange muss ein RD Puls mindestens auf Low gehalten werden.
constant c_t_11 : natural := natural(ceil(1*15.0 / i_Clk_Period_ns))+1; -- 15 ns. RD high pulse width: So lange muss ein RD Puls mindestens aus HIHG gehalten werden.
constant c_t_14 : natural := natural(ceil(1*32.0 / i_Clk_Period_ns))+1; -- 32 ns. Data access time after RD falling edge: So lange muss nach der Signalisierung des Auslesevorgangs mindestens gewartet werden bis die Daten korrekt vom ADC ausgelesen werden.



----# Mark debug signals
--attribute mark_debug : string;
--attribute mark_debug of ADC_RESET : signal is "true";
--attribute mark_debug of Ausgabe_ADC_CONVST : signal is "true";
--attribute mark_debug of Ausgabe_ADC_RD : signal is "true";
--attribute mark_debug of MesswerteRegisterADC1 : signal is "true";
--attribute mark_debug of MesswerteRegisterADC2 : signal is "true";
--attribute mark_debug of Eingabe_Start : signal is "true";
--attribute mark_debug of state : signal is "true";
--attribute mark_debug of Eingabe_ADC_1_BUSY : signal is "true";
--attribute mark_debug of Eingabe_ADC_2_BUSY : signal is "true";
--attribute mark_debug of Eingabe_ADC_1_FRSTDATA : signal is "true";
--attribute mark_debug of Eingabe_ADC_2_FRSTDATA : signal is "true";
--attribute mark_debug of Eingabe_ADC_1_DATA : signal is "true";
--attribute mark_debug of Eingabe_ADC_2_DATA : signal is "true";


begin

-- Kombinatorische Zuweisungen:
o_ADC_CONVST <= Ausgabe_ADC_CONVST;
o_ADC_RESET <= Ausgabe_ADC_Reset;
o_ADC_CS <= '0';
o_ADC_RD <= Ausgabe_ADC_RD;
o_ADC_OS_0 <= '0';
o_ADC_OS_1 <= '0';
o_ADC_OS_2 <= '0';
o_AuslesenFertig <= AusgabeAuslesenFertig;
o_SamplingFertig <= AusgabeSamplingFertig;
o_FehlerKeinBusy <= AusgabeFehlerKeinBusy;
o_FehlerKeinFrstDataSync <= AusgabeFehlerKeinFrstDataSync;

o_ADC_Messewerte.ADC_1_Kanal_1 <= SIGNED(MesswerteRegisterADC1(1)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_2 <= SIGNED(MesswerteRegisterADC1(2)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_3 <= SIGNED(MesswerteRegisterADC1(3)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_4 <= SIGNED(MesswerteRegisterADC1(4)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_5 <= SIGNED(MesswerteRegisterADC1(5)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_6 <= SIGNED(MesswerteRegisterADC1(6)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_7 <= SIGNED(MesswerteRegisterADC1(7)(13 downto 0));
o_ADC_Messewerte.ADC_1_Kanal_8 <= SIGNED(MesswerteRegisterADC1(8)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_1 <= SIGNED(MesswerteRegisterADC2(1)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_2 <= SIGNED(MesswerteRegisterADC2(2)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_3 <= SIGNED(MesswerteRegisterADC2(3)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_4 <= SIGNED(MesswerteRegisterADC2(4)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_5 <= SIGNED(MesswerteRegisterADC2(5)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_6 <= SIGNED(MesswerteRegisterADC2(6)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_7 <= SIGNED(MesswerteRegisterADC2(7)(13 downto 0));
o_ADC_Messewerte.ADC_2_Kanal_8 <= SIGNED(MesswerteRegisterADC2(8)(13 downto 0));


-- Prozess zur Synchronisierung des Zustandsautomaten:
SYNC_PROC : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if (i_Reset = '1') then
      state <= S_MACHE_RESET;
      counter_Cycles <= 0;
      counter_I <= 0;
      Eingabe_Start <= '0';
      Ausgabe_ADC_CONVST <= '0';
      Ausgabe_ADC_RD <= '1';
      Ausgabe_ADC_RESET <= '0';
      Eingabe_ADC_1_DATA <= (others => '0');
      Eingabe_ADC_2_DATA <= (others => '0');
      Eingabe_ADC_1_BUSY <= '0';
      Eingabe_ADC_2_BUSY <= '0';
      Eingabe_ADC_1_FRSTDATA <= '0';
      Eingabe_ADC_2_FRSTDATA <= '0';
    else
      state <= next_state;
      counter_Cycles <= Next_counter_Cycles;
      counter_I <= Next_counter_I;
      Eingabe_Start <= i_StarteCycle;
      Ausgabe_ADC_CONVST <= ADC_CONVST;
      Ausgabe_ADC_RD <= ADC_RD;
      Ausgabe_ADC_RESET <= ADC_RESET;
      Eingabe_ADC_1_DATA <= i_ADC1_DATA;
      Eingabe_ADC_2_DATA <= i_ADC2_DATA;
      Eingabe_ADC_1_BUSY <= i_ADC1_BUSY;
      Eingabe_ADC_2_BUSY <= i_ADC2_BUSY;
      Eingabe_ADC_1_FRSTDATA <= i_ADC1_FRSTDATA;
      Eingabe_ADC_2_FRSTDATA <= i_ADC2_FRSTDATA;
    end if;
  end if;
end process;

-- Prozess zur Bestimmung des Folgezustands:
NEXT_STATE_DECODE : process(state, counter_Cycles, Eingabe_Start, Eingabe_ADC_1_BUSY, Eingabe_ADC_2_BUSY, Eingabe_ADC_1_FRSTDATA, Eingabe_ADC_2_FRSTDATA, Counter_I)
begin
  case (state) is
    when S_MACHE_RESET =>
      if (counter_Cycles = c_t_Reset) then
        next_state <= S_WARTE_BEREIT;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_MACHE_RESET;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_WARTE_BEREIT =>
      if (counter_Cycles = c_t_7) then
        next_state <= S_WARTE_START;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_WARTE_BEREIT;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_WARTE_START =>
      if (Eingabe_Start = '1') then
        next_state <= S_STARTE_SAMPLING;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_WARTE_START;
        Next_counter_Cycles <= 0;
      end if;

    when S_STARTE_SAMPLING =>
      if (Eingabe_ADC_1_BUSY = '1' and Eingabe_ADC_2_BUSY = '1') then
        next_state <= S_STARTE_AUSLESEN_V1;
        Next_counter_Cycles <= 0;
      elsif (counter_Cycles = c_t_1) then
        next_state <= S_FEHLER_KEIN_BUSY;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_STARTE_SAMPLING;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_STARTE_AUSLESEN_V1 =>
      if (Eingabe_ADC_1_FRSTDATA = '1' and Eingabe_ADC_2_FRSTDATA = '1') then
        next_state <= S_LESE_V1;
        Next_counter_Cycles <= 0;
      elsif (counter_Cycles = c_t_26) then
        next_state <= S_FEHLER_KEIN_FRST_DATA_SYNC;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_STARTE_AUSLESEN_V1;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_LESE_V1 =>
      next_state <= S_WARTE_RD_LOW_PULSE_WIDTH_V_1;
      Next_counter_Cycles <= 0;

    when S_WARTE_RD_LOW_PULSE_WIDTH_V_1 =>
      if (counter_Cycles = c_t_10) then
        next_state <= S_WARTE_RD_HIGH_PULSE_WIDTH_V_1;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_WARTE_RD_LOW_PULSE_WIDTH_V_1;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_WARTE_RD_HIGH_PULSE_WIDTH_V_1 =>
      if (counter_Cycles = c_t_11) then
        next_state <= S_STARTE_AUSLESEN_V_I;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_WARTE_RD_HIGH_PULSE_WIDTH_V_1;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_STARTE_AUSLESEN_V_I =>
      if (counter_Cycles = c_t_14) then
        next_state <= S_LESE_V_I;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_STARTE_AUSLESEN_V_I;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;
      
    when S_LESE_V_I =>
      next_state <= S_WARTE_RD_LOW_PULSE_WIDTH_V_I;
      Next_counter_Cycles <= 0;

    when S_WARTE_RD_LOW_PULSE_WIDTH_V_I =>
      if (counter_Cycles = c_t_10) then
        next_state <= S_WARTE_RD_HIGH_PULSE_WIDTH_V_I;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_WARTE_RD_LOW_PULSE_WIDTH_V_I;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_WARTE_RD_HIGH_PULSE_WIDTH_V_I =>
      if (counter_Cycles = c_t_11) then
        next_state <= S_ABZWEIGUNG_WIEDERHOLUNG;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_WARTE_RD_HIGH_PULSE_WIDTH_V_I;
        Next_counter_Cycles <= counter_Cycles + 1;
      end if;

    when S_ABZWEIGUNG_WIEDERHOLUNG =>
      if (Counter_I = 9) then
        next_state <= S_AUSLESEN_FERTIG;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_STARTE_AUSLESEN_V_I;
        Next_counter_Cycles <= 0;
      end if;

    when S_AUSLESEN_FERTIG =>
      if (Eingabe_ADC_1_BUSY = '0' and Eingabe_ADC_2_BUSY = '0') then
        next_state <= S_SAMPLING_FERTIG;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_AUSLESEN_FERTIG;
        Next_counter_Cycles <= 0;
      end if;

    when S_SAMPLING_FERTIG =>
      if (Eingabe_Start = '0') then
        next_state <= S_WARTE_START;
        Next_counter_Cycles <= 0;
      else
        next_state <= S_SAMPLING_FERTIG;
        Next_counter_Cycles <= 0;
      end if;

    when S_FEHLER_KEIN_BUSY =>
      next_state <= S_FEHLER_KEIN_BUSY;
      Next_counter_Cycles <= 0;

    when S_FEHLER_KEIN_FRST_DATA_SYNC =>
      next_state <= S_FEHLER_KEIN_FRST_DATA_SYNC;
      Next_counter_Cycles <= 0;
          
  end case;
end process;

-- Steuersignale des ADCs:
ADC_CONTROL : process(state)
begin
  case (state) is
    when S_MACHE_RESET =>
      ADC_CONVST <= '0';
      ADC_RD <= '1';
      ADC_Reset <= '1';

    when S_WARTE_BEREIT | S_WARTE_START | S_SAMPLING_FERTIG =>
      ADC_CONVST <= '0';
      ADC_RD <= '1';
      ADC_Reset <= '0';

    when S_STARTE_SAMPLING | S_FEHLER_KEIN_BUSY | S_WARTE_RD_HIGH_PULSE_WIDTH_V_1 | S_WARTE_RD_HIGH_PULSE_WIDTH_V_I | S_ABZWEIGUNG_WIEDERHOLUNG | S_AUSLESEN_FERTIG =>
      ADC_CONVST <= '1';
      ADC_RD <= '1';
      ADC_Reset <= '0';

    when S_STARTE_AUSLESEN_V1 | S_FEHLER_KEIN_FRST_DATA_SYNC | S_LESE_V1 | S_WARTE_RD_LOW_PULSE_WIDTH_V_1 | S_STARTE_AUSLESEN_V_I | S_LESE_V_I | S_WARTE_RD_LOW_PULSE_WIDTH_V_I =>
      ADC_CONVST <= '1';
      ADC_RD <= '0';
      ADC_Reset <= '0';

  end case;
end process;

-- Speichern der Ausgegebenen Messwerte 
MESSWERTE_SPEICHERN : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LESE_V1 =>
        MesswerteRegisterADC1(1) <= Eingabe_ADC_1_DATA;
        MesswerteRegisterADC2(1) <= Eingabe_ADC_2_DATA;
        

      when S_LESE_V_I =>
        MesswerteRegisterADC1(Counter_I) <= Eingabe_ADC_1_DATA;
        MesswerteRegisterADC2(Counter_I) <= Eingabe_ADC_2_DATA;
        
      when others =>
        -- Nichts zu tun.  

    end case;
  end if;
end process;

-- Logik fuer Counter_I:
I_COUNTER_LOGIK : process(state, Counter_I)
begin
  case (state) is
    when S_LESE_V1 =>
      Next_Counter_I <= 2;
      
    when S_LESE_V_I =>
      Next_Counter_I <= Counter_I + 1;
      
    when others =>
      Next_Counter_I <= Counter_I;
            
  end case;
end process;

-- Ausgabe der Fertig und Fehler Status Flags:
AUSGABE_STATUS_FLAGS : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_AUSLESEN_FERTIG => 
        AusgabeAuslesenFertig <= '1';
        AusgabeSamplingFertig <= '0';
        AusgabeFehlerKeinBusy <= '0';
        AusgabeFehlerKeinFrstDataSync <= '0';

      when S_SAMPLING_FERTIG => 
        AusgabeAuslesenFertig <= '1';
        AusgabeSamplingFertig <= '1';
        AusgabeFehlerKeinBusy <= '0';
        AusgabeFehlerKeinFrstDataSync <= '0';

      when S_FEHLER_KEIN_BUSY => 
        AusgabeAuslesenFertig <= '0';
        AusgabeSamplingFertig <= '0';
        AusgabeFehlerKeinBusy <= '1';
        AusgabeFehlerKeinFrstDataSync <= '0';

      when S_FEHLER_KEIN_FRST_DATA_SYNC => 
        AusgabeAuslesenFertig <= '0';
        AusgabeSamplingFertig <= '0';
        AusgabeFehlerKeinBusy <= '0';
        AusgabeFehlerKeinFrstDataSync <= '1';
      
      when others =>
        AusgabeAuslesenFertig <= '0';
        AusgabeSamplingFertig <= '0';
        AusgabeFehlerKeinBusy <= '0';
        AusgabeFehlerKeinFrstDataSync <= '0';
        
    end case;
  end if;
end process;

end architecture Behavioral;
