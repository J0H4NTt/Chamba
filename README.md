# Chamba: copia personal de proyectos Vivado de EneSys (SWiPLab)

Copia de trabajo personal. Los repositorios originales están en el GitLab de la RUB.

## Estructura

```
Chamba/
├── enesys/             Librería común (repo "vivado-git", probablemente master 221f7fd0)
│   ├── VHDL/           design/, packages/, constraints/, coe_files/, test/
│   ├── scripts/        git_wrapper.tcl, write_project_tcl_git.tcl
│   └── Vivado_init.tcl
├── GesamtKonzept_FPGA/ Proyecto AFE_MGR (AFE, Mehrgrößenregler)  -> AFE_MGR.tcl
├── DFIG_3L_MPN/        Proyecto DFIG, convertidor de 3 niveles, lado de red -> DFIG_3L_MPN.tcl
└── NE_ESR/             Proyecto Netzemulator, Einspeisestromrichter (sin adaptar)
```

Cada proyecto tiene su receta `.tcl`, que crea el proyecto Vivado (`.xpr`), y una carpeta
`vivado_project/` donde solo se versionan los `.xci` (IP cores) y los testbenches.

En los repos originales `enesys` es un submódulo dentro de cada proyecto. Aquí es una
carpeta hermana, y los `.tcl` adaptados la buscan en `../enesys`.

| Carpeta | Proyecto Vivado | `enesys` en GitLab | Adaptado |
|---|---|---|---|
| `GesamtKonzept_FPGA/` | `AFE_MGR` | `97ba7eee` | sí |
| `DFIG_3L_MPN/` | `DFIG_3L_MPN` | `1fcb3240` | sí |
| `NE_ESR/` | `NE_ESR` | `221f7fd0` (= esta copia, probablemente) | no |

## Abrir un proyecto en Vivado

Requisitos: Git for Windows (2.23 o más nuevo, en el PATH) y haber **clonado** este repo
(no descargado como ZIP), porque el script recupera los `.xci` con `git restore`.

1. Clonar en una ruta corta sin espacios, por ejemplo `C:\vivado\Chamba`.
2. Abrir Vivado y, en la Tcl Console, ejecutar la receta del proyecto:
   ```tcl
   source C:/vivado/Chamba/GesamtKonzept_FPGA/AFE_MGR.tcl
   source C:/vivado/Chamba/DFIG_3L_MPN/DFIG_3L_MPN.tcl
   ```
   (uno u otro; o *Tools → Run Tcl Script...*). No hace falta instalar el wrapper.
3. Esperar a que termine (al final actualiza y genera los IP, tarda unos minutos).
4. *Flow Navigator → RTL Analysis → Open Elaborated Design*.
5. Las siguientes veces: *File → Open Project* →
   `<carpeta>/vivado_project/<proyecto>.xpr`. Volver a correr el `.tcl` recrea
   `vivado_project/` desde cero.

## Cambios respecto al original

- `enesys/design/` movido a `enesys/VHDL/design/`, que es donde lo esperan los `.tcl`.
- En `AFE_MGR.tcl` y `DFIG_3L_MPN.tcl`:
  - rutas `enesys/...` → `../enesys/...`;
  - eliminado el `.wcfg` de simulación (está en `.sim/`, que no se versiona):
    `Config_PLL_AFE_Struct.wcfg` y `PWM_3L_Siemens_Waveform.wcfg`;
  - `git restore` llamado directamente con `exec` desde la carpeta del proyecto, con
    `sim_1/*` en vez de `sim_1/` (el patrón original no coincide con ningún archivo);
  - añadido `Signalkonditionierung/Tiefpass/Tiefpass_generic_Initialisierung_Variabel.vhd`,
    que `Regler_ZK_Spannung.vhd` (en esta versión de `enesys`) instancia pero los `.tcl`
    no incluían;
  - al final, `upgrade_ip` para usar los IP de 2019.1 en una versión más nueva.
- Solo en `DFIG_3L_MPN.tcl`: `Regler/PI_Regler_Kleine_Reglerpar.vhd` →
  `Regler/Regler_U_ZK/PI_Regler_Kleine_Reglerpar.vhd` (ubicación en esta versión).
- En `enesys`, quitado el generic `Wartezeit_sanft_Zuschalten_max` del componente
  `Regler_ZK_Spannung` y de su instancia en:
  - `Regler/Reglerstrukturen/DC_Control_3L.vhd` (DFIG),
  - `Regler/Reglerstrukturen/AFE/Struktur_HN/CtrlSys_HN_MAJG_U_ZK_Limiter.vhd` (AFE_MGR),

  porque la entidad ya no lo tiene (está comentado). No cambia el comportamiento.
- `.gitignore` en cada proyecto con las reglas del README del grupo (más `sim_1`).

Comprobado fuera de Vivado: cada `.tcl` corre en `tclsh` con los comandos de Vivado
simulados (encuentra todos sus archivos y restaura los `.xci`), y `main_FPGA` de ambos
proyectos elabora en GHDL. Los únicos componentes sin entidad son los IP cores de Xilinx.

## Avisos

- **Versión de `enesys`:** esta copia es probablemente el `master` del repo compartido (`221f7fd0`, coincide con todas las rutas de `NE_ESR.tcl`), no
  el commit que usan AFE_MGR (`97ba7eee`) ni DFIG (`1fcb3240`). Diferencia detectada en
  ambos: el componente `Regler_ZK_Spannung` declara `i_kp_U_ZK : sfixed(-9 downto -19)`
  e `i_ki_U_ZK : sfixed(-3 downto -13)`, y la entidad en
  `Regler/Regler_U_ZK/Regler_ZK_Spannung.vhd` `(-4 downto -14)` y `(0 downto -10)`.
  Mismos bits, otra posición de la coma: kp quedaría escalado ×32 y ki ×8.

  Para abrir el Elaborated Design no importa, pero **no generar un bitstream para la
  máquina real con esta copia** sin aclararlo con el grupo.
- **Versión de Vivado:** los `.tcl` y los `.xci` se crearon con 2019.1. Con 2019.2 el
  script actualiza los IP, lo que modifica los `.xci`. No subir esos `.xci` al GitLab
  del grupo.
- **NE_ESR** está tal cual viene del original: su `.tcl` busca `NE_ESR/enesys/`.
