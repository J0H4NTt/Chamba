-- Library: pwm_lib  (File Properties -> Library = pwm_lib, Typ VHDL 2008)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

package pwm_types_pkg is
    subtype t_fp32 is std_logic_vector(31 downto 0);   -- IEEE-754 single
    type t_fp32_arr is array (natural range <>) of t_fp32;

    -- real -> IEEE-754 single (nur fuer Konstanten/Generics, nicht synthetisiert)
    function real_to_fp32(x : real) return t_fp32;
end package;

package body pwm_types_pkg is

    function real_to_fp32(x : real) return t_fp32 is
        variable v_abs  : real;
        variable v_e    : integer;
        variable v_m    : real;
        variable v_mant : integer;
        variable v_sign : std_logic;
    begin
        if x = 0.0 then
            return x"00000000";
        end if;

        if x < 0.0 then v_sign := '1'; else v_sign := '0'; end if;
        v_abs := abs(x);

        v_e := integer(floor(log2(v_abs)));
        v_m := v_abs / (2.0 ** v_e);

        -- Korrektur von Rundungsfehlern in log2
        if v_m >= 2.0 then
            v_e := v_e + 1;  v_m := v_m / 2.0;
        elsif v_m < 1.0 then
            v_e := v_e - 1;  v_m := v_m * 2.0;
        end if;

        v_mant := integer(round((v_m - 1.0) * 8388608.0));   -- 2^23
        if v_mant = 8388608 then      -- Aufrundung auf naechste Zweierpotenz
            v_mant := 0;
            v_e    := v_e + 1;
        end if;

        return v_sign
             & std_logic_vector(to_unsigned(v_e + 127, 8))
             & std_logic_vector(to_unsigned(v_mant, 23));
    end function;

end package body;