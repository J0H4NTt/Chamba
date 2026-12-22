# vivado-git for EneSys

Trying to make Vivado more git-friendly. Based on [this](https://github.com/barbedo/vivado-git) with EneSys specific modifications.

Summarizing this Guide:
1. Fulfill the **requirements**: Install Git after you have installed Vivado 2019.1
2. Install the **git wrapper** for Vivado
3. Read and familarize yourself with the **Workflow**

## 1. Requirements

- Tested on Vivado 2019.1

### Windows

- [Git for Windows](https://git-scm.com/download/win) (download here)
- Add `C:\Program Files\Git\bin` (or wherever you have your `git.exe`) to your `PATH`

### Linux

- Git

### How to install Git (Quick Guide)

1. Download installation file from here: [https://git-scm.com/downloads](https://git-scm.com/downloads). 
2. Use the recommended settings with an exception regarding the default editor: Select your favorite text editor like **Notepad++**. Do not use **vim**, except you know what you are doing!
3. Set up your git identity by executing `git config --global user.email "YOUR_MAIL@rub.de"` and `git config --global user.name "YOUR NAME"` in the Git Bash (can be found in the windows start menu)


## 2. Installation of the git-wrapper for Vivado

### Windows
1. Open `%APPDATA%\Xilinx\Vivado` in the file explorer.
2. Perform right click on a empty area of the folder and select `Git Bash here`.
3. Execute the following commands: (SSH version, alternatively via HTTPS possible)
```
git clone git@git.noc.ruhr-uni-bochum.de:enesys/fpga_general/vivado-git.git
mv vivado-git/* vivado-git/.* ./
rm -R vivado-git/
```

### Linux

1. Navigate to `~/.Xilinx/Vivado` in the Terminal.
2. Execute the following commands:
```
git clone git@git.noc.ruhr-uni-bochum.de:enesys/fpga_general/vivado-git.git
mv vivado-git/* vivado-git/.* ./
rm -R vivado-git/
```

### Updating the git-wrapper
The vivado-git wrapper can be easily updated to the latest version by simply pulling the latest changes. Therefore, open a bash in the installation directory as described in **Installation** and execute the following `git pull` command.


## 3. How the git-wrapper works

Vivado is a pain in the ass to source control decently, so these scripts provide:

- A modified `write_project_tcl_git.tcl` script to generate the project script without absolute paths.

- A git wrapper that will recreate the project script and add it before committing.

- A Tcl script (`wproj`) to just create the Tcl project generator script without using git. This script can be called from the Tcl Console on Vivado.

### Workflow

 1. When first starting a project (lets call it `PROJECT_NAME`), create it in a folder called  `vivado_project` (e.g. `PROJECT_NAME/vivado_project`). All the untracked files will be under this directory. Open Vivado and create the project (RTL) by choosing `xc7a200tfbg676-2L`, which is our FPGA.

 2. Place your source files anywhere you want in your project folder (e.g. `PROJECT_NAME/src` or in our case `PROJECT_NAME/VHDL`). You may use our template.

    Here is an example of a possible project structure:
    ```
    PROJECT_NAME
        ├── .git
        ├── .gitignore
        ├── project_name.tcl         # Project generator script
        ├── VHDL/                    # Tracked source files
        │   ├── design
        │   │    ├── *.v
        │   │    └── *.vhd
        │   ├── test
        │   │    ├── *.v
        │   │    └── *.vhd
        │   └── ...
        └── vivado_project/          # Untracked generated files
            ├── project_name.xpr
            ├── project_name.cache/
            ├── project_name.hw/
            ├── project_name.sim/
            ├── project_name.srcs/
            │    ├── sources_1/
            │    │    ├── bd/                                  # BDs are regenerated from script
            │    │    │    ├── my_bd/hdl/my_bd_wrapper.{v,vhd} # BD wrappers are also regenerated
            │    │    │    └── ...
            │    │    └── ...
            │    └── ...
            └── ...
    ```
		
 3. Initialize the git repository with `git init` on the Vivado Tcl Console. This will create the repository, automatically change to your project directory (`PROJECT_NAME`), generate the `.gitignore` file and stage it.

 4. Important: Edit the `.gitignore`-file as follows to include future IP cores:

	```
	# Vivado:
	.Xil/*

	# Ausnahme für .xci-Dateien für generierte IP-Cores:
	!vivado_project/

	vivado_project/*
	!vivado_project/*.srcs/

	vivado_project/*.srcs/*
	!vivado_project/*.srcs/*/

	vivado_project/*.srcs/*/*         
	!vivado_project/*.srcs/*/ip/

	vivado_project/*.srcs/*/ip/*
	!vivado_project/*.srcs/*/ip/*/

	vivado_project/*.srcs/*/ip/*/*
	!vivado_project/*.srcs/*/ip/*/*.xci


	# Ausnahme für Simulations-File-Sets:
	!./vivado_project/*.sim/*/*/xsim/*.prj
	```

 5. Stage your source files with `git add`. If you apply `git add .`, all modified, new or deleted files will be staged at once.

 6. When you are done, `git commit` your project. A `PROJECT_NAME.tcl` script will be created in your `PROJECT_NAME` folder and added to your commit.

 7. Afterwards, when opening the project after cloning it, do it by using `Tools -> Run Tcl Script...` and selecting the `PROJECT_NAME.tcl` file created earlier. This will regenerate the project including current project structure so that you can continue to work.


## Notes (from original developer)

#### Block design support

If a block design is present, Tcl procedures will be integrated in the project
generator file to regenerate it.

The script will also automatically create and add the BD wrapper to the project.

The wrapper of the `.bd` file **must** be called `${bd_name}_wrapper`
(e.g. `my_awesome_bd_wrapper` if your BD is called `my_awesome_bd`),
which is the default when creating in the GUI with `Create HDL Wrapper...`.

The BD wrapper that is automatically generated by Vivado **must not** be
tracked by Git. If you need to manually modify the BD wrapper generated by Vivado,
you can write a handwritten wrapper to the generated wrapper and put only the
handwritten one under source control.

#### Board part and IP repositories paths

Only board part and IP repositories inside the project are stored in the project
generator script.

If you have a system wide board part or IP repository, you will need to add it manually
after recreating the project from the Tcl script (e.g. via `Settings --> Board Repository`).
