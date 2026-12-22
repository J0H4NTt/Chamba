# Chamba: copia personal de proyectos Vivado de EneSys (SWiPLab)

Copia de trabajo personal. Los repositorios originales están en el GitLab de la RUB.

## Estructura

```
Chamba/
├── enesys/          Librería común (VHDL, constraints, scripts del wrapper vivado-git)
│   ├── VHDL/        design/, packages/, constraints/, coe_files/, test/
│   ├── scripts/     git_wrapper.tcl, write_project_tcl_git.tcl
│   └── Vivado_init.tcl
├── DFIG_3L_MPN/     Proyecto DFIG, convertidor de 3 niveles, lado de red
│   ├── DFIG_3L_MPN.tcl          Receta que crea el proyecto Vivado (.xpr)
│   └── vivado_project/          Solo .xci (IP cores) y testbench versionados
└── NE_ESR/          Proyecto Netzemulator, Einspeisestromrichter (sin adaptar, ver abajo)
```

En los repos originales `enesys` es un submódulo dentro de cada proyecto. Aquí es una
carpeta hermana, y `DFIG_3L_MPN.tcl` la busca en `../enesys`.

## Abrir DFIG_3L_MPN en Vivado

Requisitos: Git for Windows (2.23 o más nuevo, en el PATH) y haber **clonado** este repo
(no descargado como ZIP), porque el script recupera los `.xci` con `git restore`.

1. Clonar en una ruta corta sin espacios, por ejemplo `C:\vivado\Chamba`.
2. Abrir Vivado y, en la Tcl Console:
   ```tcl
   source C:/vivado/Chamba/DFIG_3L_MPN/DFIG_3L_MPN.tcl
   ```
   (o *Tools → Run Tcl Script...*). No hace falta instalar el wrapper.
3. Esperar a que termine (al final actualiza y genera los IP, tarda unos minutos).
4. *Flow Navigator → RTL Analysis → Open Elaborated Design*.
5. Las siguientes veces: *File → Open Project* →
   `DFIG_3L_MPN/vivado_project/DFIG_3L_MPN.xpr`. Volver a correr el `.tcl` recrea
   `vivado_project/` desde cero.

## Cambios respecto al original

- `enesys/design/` movido a `enesys/VHDL/design/`, que es donde lo esperan los `.tcl`.
- `DFIG_3L_MPN.tcl`:
  - rutas `enesys/...` → `../enesys/...`;
  - `Regler/PI_Regler_Kleine_Reglerpar.vhd` → `Regler/Regler_U_ZK/PI_Regler_Kleine_Reglerpar.vhd`
    (ubicación en esta versión de `enesys`);
  - eliminado `PWM_3L_Siemens_Waveform.wcfg` (estaba en `.sim/`, que no se versiona);
  - `git restore` llamado directamente con `exec` desde la carpeta del proyecto, con
    `sim_1/*` en vez de `sim_1/` (el patrón original no coincide con ningún archivo);
  - añadido `Signalkonditionierung/Tiefpass/Tiefpass_generic_Initialisierung_Variabel.vhd`,
    que `Regler_ZK_Spannung.vhd` (en esta versión de `enesys`) instancia pero el `.tcl` no
    incluía;
  - al final, `upgrade_ip` para usar los IP de 2019.1 en una versión más nueva.
- `enesys/VHDL/design/Regler/Reglerstrukturen/DC_Control_3L.vhd`: quitado el generic
  `Wartezeit_sanft_Zuschalten_max` del componente `Regler_ZK_Spannung` y de su instancia,
  porque la entidad ya no lo tiene (está comentado). No cambia el comportamiento.
- `.gitignore` en cada proyecto con las reglas del README del grupo (más `sim_1`).

Comprobado fuera de Vivado: el `.tcl` corre en `tclsh` con los comandos de Vivado simulados
(encuentra los 122 archivos y restaura los `.xci`), y `main_FPGA` elabora en GHDL con
VHDL-2008. Los únicos componentes sin entidad son los 17 IP cores de Xilinx.

## Avisos

- **Versión de `enesys`:** esta copia probablemente no es el commit exacto que usa DFIG
  en GitLab (`enesys @ 1fcb3240`). Hay una incompatibilidad entre
  `Regler/Reglerstrukturen/DC_Control_3L.vhd` y
  `Regler/Regler_U_ZK/Regler_ZK_Spannung.vhd`:
  - el generic sobrante (ya corregido, ver arriba);
  - el componente declara `i_kp_U_ZK : sfixed(-9 downto -19)` e
    `i_ki_U_ZK : sfixed(-3 downto -13)`, la entidad `(-4 downto -14)` y `(0 downto -10)`.
    Tienen los mismos bits pero otra posición de la coma: kp quedaría escalado ×32 y
    ki ×8.

  Para abrir el Elaborated Design no importa, pero **no generar un bitstream para la
  máquina real con esta copia** sin aclarar esto con el grupo. Puede ser una diferencia
  de versión o un error que también exista en el original.
- **Versión de Vivado:** el `.tcl` y los `.xci` se crearon con 2019.1. Con 2019.2 el
  script actualiza los IP, lo que modifica los `.xci`. No subir esos `.xci` al GitLab
  del grupo.
- **NE_ESR** está tal cual viene del original. Su `.tcl` busca `NE_ESR/enesys/` y usa
  otro commit de la librería (`enesys @ 221f7fd0`), así que de momento no abre.
