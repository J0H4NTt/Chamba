# Vivado-Projekte mit Git und Shared-Submodule

Anleitung, um ein neues Vivado-Projekt aufzusetzen, über GitLab zu versionieren und die gemeinsamen Sourcen (`enesys`) als Submodule einzubinden.

Basis ist das `vivado-git`-Wrapper-Repo (Tested on Vivado 2019.1).

---

## Das Prinzip

- Jedes Projekt hat **sein eigenes Repo**. Darin liegen nur `.gitignore`, `PROJEKT.tcl`, `.gitmodules`, der Verweis auf `enesys` und die IP-`.xci`-Dateien.
- Alle Projekte binden dasselbe **Shared-Repo** als Submodule `enesys/` ein (VHDL-Sourcen).
- Das Vivado-Projekt in `vivado_project/` wird **nie** getrackt. Es wird bei jedem Commit als Tcl-Skript beschrieben und kann daraus neu aufgebaut werden.

```
PROJEKT/
├── .git
├── .gitignore
├── .gitmodules
├── PROJEKT.tcl          <- vom Wrapper erzeugt
├── enesys/              <- Submodule (Shared-Repo)
│   └── VHDL/...
└── vivado_project/      <- untracked, wird aus dem Tcl neu gebaut
    └── PROJEKT.srcs/sources_1/ip/<name>/<name>.xci   <- nur die .xci werden getrackt
```

**Arbeitsort:** Immer **lokal** auf dem Rechner arbeiten (z. B. `C:\vivado\PROJEKT`), nicht auf einem Netzlaufwerk oder Fileserver. Git-Submodules und Vivado laufen dort unzuverlässig. Pfade kurz halten, ohne Umlaute und Leerzeichen.

---

## Teil 0: Einmalige Einrichtung pro Rechner

### 1. Git installieren

Nach Vivado installieren. Als Editor **nicht vim**, sondern z. B. Notepad++. Danach in der Git Bash:

```bash
git config --global user.name "DEIN NAME"
git config --global user.email "DEINE_MAIL"
```

Unter Windows muss `git.exe` im PATH liegen (z. B. `C:\Program Files\Git\bin`).

### 2. Wrapper-Skripte in den Vivado-Einstellungsordner legen

Die Skripte müssen auf **jedem Rechner** hier liegen:

- Windows: `%APPDATA%\Xilinx\Vivado`
- Linux: `~/.Xilinx/Vivado`

Mindestens diese Dateien werden benötigt:

- `git_wrapper.tcl`
- `write_project_tcl_git.tcl`
- `Vivado_init.tcl` (bei uns evtl. `init_Vivado.tcl`, siehe Punkt 3)

Installation per Klon (Windows: im Ordner Rechtsklick -> *Git Bash here*):

```bash
git clone <URL-des-vivado-git-Wrapper-Repos>
mv vivado-git/* vivado-git/.* ./
rm -R vivado-git/
```

Der Ordner ist danach selbst ein Git-Repo des Wrappers. Updates holst du dort mit `git pull`. Alternativ können die Dateien von Hand hineinkopiert werden.

### 3. Init-Skript in Vivado einbinden

Vivado lädt beim Start automatisch nur die Datei **`Vivado_init.tcl`** aus diesem Ordner. Sie lädt die beiden Wrapper-Skripte und stellt die Befehle `git` und `wproj` in der Tcl-Konsole bereit.

Heißt die Datei bei euch anders (z. B. `init_Vivado.tcl`), benenne sie um oder trage in einer vorhandenen `Vivado_init.tcl` die Zeile ein (Pfad anpassen):

```tcl
source $env(APPDATA)/Xilinx/Vivado/init_Vivado.tcl
```

(Linux: `source ~/.Xilinx/Vivado/init_Vivado.tcl`)

Hast du schon eine eigene `Vivado_init.tcl` mit anderen Einstellungen, **nicht überschreiben**, sondern die `source`-Zeile hinzufügen.

Zurücknehmen lässt sich das jederzeit, indem die Datei in `Vivado_init.tcl.bak` umbenannt wird.

### 4. Prüfen

Vivado **neu starten**, Tcl-Konsole öffnen und `wproj` oder `git status` eingeben. Kommt `invalid command name`, wurde das Init-Skript nicht geladen. Dann Dateinamen, Ordner (richtiger Benutzer) und `source`-Pfad prüfen.

---

## Teil A: Neues Projekt aufsetzen

1. **Ordner und Repo anlegen** (außerhalb des Shared-Repo-Ordners!)
   ```bash
   mkdir PROJEKT && cd PROJEKT
   git init
   ```
2. **Shared-Repo einbinden**
   ```bash
   git submodule add <URL-des-Shared-Repos> enesys
   ```
   Wichtig: Das muss die URL des Repos mit den **VHDL-Sourcen** sein, nicht die des Wrapper-Repos. Im Ordner `enesys/` muss direkt `VHDL/` liegen. Liegt dort noch ein Ordner `enesys/enesys/`, im Shared-Repo `VHDL/` per `git mv` in den Root verschieben, committen und pushen.
3. **Vivado-Projekt anlegen** in `PROJEKT/vivado_project/` (FPGA `xc7a200tfbg676-2L`).
4. **Sourcen hinzufügen** aus `enesys/VHDL/`. **"Copy sources into project" abwählen**, sonst werden die Dateien kopiert und nicht mehr die gemeinsamen verwendet.
5. **IP-Cores im Projekt anlegen.** Sie landen unter `vivado_project/PROJEKT.srcs/sources_1/ip/<name>/<name>.xci`.
6. **`.gitignore` einrichten** (siehe nächster Abschnitt) und prüfen:
   ```bash
   git check-ignore -v vivado_project/PROJEKT.srcs/sources_1/ip/<name>/<name>.xci
   ```
   Keine Ausgabe heißt: die `.xci` wird nicht ignoriert. Wird eine Regel ausgegeben, blockiert genau diese Zeile noch.
7. **Ersten Commit machen**
   ```bash
   git add .
   git status
   git commit -m "Erstes Projekt-Commit"
   ```
   In `git status` sollten stehen: `.gitignore`, `.gitmodules`, `enesys`, die `.xci`. Nach dem Commit ist `PROJEKT.tcl` im Repo. Nicht auftauchen dürfen `.cache`, `.hw`, `.sim`, `.Xil`.
   Der Wrapper greift vermutlich nur, wenn der Commit über die **Vivado-Tcl-Konsole** läuft. Entsteht beim Commit in der Git Bash kein `PROJEKT.tcl`, vorher `wproj` in Vivado ausführen.
8. **Auf GitLab pushen.** Dort zuerst ein leeres Repo in der Gruppe anlegen:
   ```bash
   git remote add origin <URL-des-Projekt-Repos>
   git push -u origin main
   ```
   (Heißt der Branch `master`, entsprechend anpassen.)

### Die `.gitignore`

Das Submodule `enesys` darf **nicht** in die `.gitignore`, sonst fehlt der Verweis beim Klonen. Die Regeln betreffen nur `vivado_project/`. Wichtig: Die vom Wrapper beim `git init` angelegte Standard-Datei kann mit einem `*` beginnen, das alles ignoriert. Dieses `*` muss entfernt werden bzw. darf die Ausnahmen nicht überschreiben.

Block für die IP-Cores (jede Ebene wird einzeln freigegeben, die Reihenfolge ist wichtig):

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

Die Datei muss im Projekt-Root liegen (neben `vivado_project/`) und als **UTF-8** gespeichert sein (nicht UTF-16, das passiert z. B. mit PowerShell `>`).

---

## Teil B: Bestehendes Projekt auf einem anderen Rechner öffnen

Zuerst Teil 0 auf dem Rechner erledigen. Dann **lokal** klonen:

```bash
git clone --recurse-submodules <URL-des-Projekt-Repos>
```

In Vivado: **Tools -> Run Tcl Script...** und `PROJEKT.tcl` auswählen. Nicht nach einer `.xpr` suchen, die gibt es nach dem Klonen nicht. Bei Bedarf einmal *Generate Output Products* für die IPs auslösen.

Falls ohne `--recurse-submodules` geklont wurde:

```bash
git submodule update --init
```

Die Submodule-URL in `.gitmodules` ist per SSH eingetragen (`git@...`). Der Rechner braucht deshalb einen in GitLab hinterlegten SSH-Key, sonst schlägt das Submodule mit `Permission denied (publickey)` fehl.

---

## Teil C: Alltag

### Änderung nur im Projekt (Constraints, IPs, Projekteinstellungen)

```bash
git add .
git commit -m "Beschreibung"
git push
```

Der Wrapper erzeugt beim Commit das Tcl-Skript neu.

### Änderung an Shared-Sourcen (betrifft alle Projekte)

**Reihenfolge einhalten:**

```bash
cd enesys
git checkout main        # falls "detached HEAD" angezeigt wird
git add .
git commit -m "Beschreibung"
git push                 # ZUERST das Shared-Repo pushen
cd ..
git add enesys           # dann den neuen Stand im Projekt festhalten
git commit -m "Shared-Repo aktualisiert"
git push
```

Wird der Push im Shared-Repo vergessen, zeigt das Projekt auf einen Commit, den andere nicht herunterladen können. Deren Klon schlägt dann fehl.

### Neueste Shared-Version in ein Projekt holen

```bash
git submodule update --remote
git add enesys
git commit -m "Shared-Repo auf neuesten Stand"
git push
```

### Änderungen von Kollegen ins lokale Projekt holen

```bash
git pull
git submodule update --init
```

Das zweite Kommando setzt das Submodule auf den Stand, den das Projekt verlangt. Sonst zeigt `git status` `enesys` als "modified".

---

## Optional: Simulationsquellen vor Überschreiben schützen

Beim Ausführen von `PROJEKT.tcl` legt Vivado das Projekt neu an und kann dabei Dateien im Projektordner überschreiben. Für die `.xci` stellt der Wrapper sie mit `git restore` wieder her. Dasselbe lässt sich für Simulationsdateien unter `vivado_project/*.srcs/sim_1/` einbauen.

**1. In `write_project_tcl_git.tcl`** direkt unter den vorhandenen `.xci`-Restore einfügen:

```tcl
# -----------------------------------------
# Change by BL: Checkout overwritten simulation sources again:
lappend l_script_data ""
lappend l_script_data "# Restore simulation sources in project folder (overwritten when creating the project):"
lappend l_script_data "git restore vivado_project/*.srcs/sim_1/"
# -----------------------------------------
```

Gibt es im Repo noch keine getrackten Dateien unter `sim_1/`, meldet git `pathspec did not match`. Falls das das Skript abbricht, stattdessen mit `catch` absichern:

```tcl
lappend l_script_data "catch {git restore vivado_project/*.srcs/sim_1/}"
```

**2. In der `.gitignore`** `sim_1` freigeben, sonst sind die Dateien nie getrackt und es gibt nichts wiederherzustellen:

```
!vivado_project/*.srcs/*/
vivado_project/*.srcs/*/*
!vivado_project/*.srcs/sim_1/
```

Mit dem bestehenden IP-Block auf Kollisionen prüfen: `git check-ignore -v <Pfad-zu-einer-sim-Datei>`.

**Beachten:** `git restore` setzt auf den letzten Commit zurück. Ungespeicherte Änderungen an Simulationsdateien gehen verloren, wenn das Skript im bestehenden Arbeitsstand ausgeführt wird. Vorher committen. Betroffen sind nur Dateien, die Vivado selbst unter `sim_1/` anlegt (Testbenches, `.wcfg`), nicht Dateien aus `enesys/VHDL`.

---

## Wichtige Regeln

1. **Erst Shared pushen, dann Projekt committen.** Nie umgekehrt.
2. **Im Shared-Repo nicht force-pushen** und keinen Verlauf umschreiben, sonst zeigen Projekte auf verschwundene Commits.
3. **Änderungen am Shared-Code wirken auf alle Projekte**, sobald sie den neuen Stand übernehmen. Ein Projekt bleibt stabil, bis jemand bewusst `git add enesys` committet.
4. **Alles in `vivado_project/` außer den `.xci` bleibt ungetrackt.**
5. **Block-Designs:** Der Wrapper muss `<bd_name>_wrapper` heißen und darf nicht getrackt werden (wird neu erzeugt).
6. **Board-Parts und IP-Repositories außerhalb des Projekts** stehen nicht im Skript und müssen nach dem Aufbau manuell eingetragen werden (z. B. *Settings -> Board Repository*).
7. **Nach größeren Umbauten einmal frisch klonen** und `PROJEKT.tcl` ausführen. Nur das zeigt zuverlässig, dass das Setup bei anderen funktioniert.

---

## Typische Fehler

| Problem | Ursache / Lösung |
|---|---|
| `git` oder `wproj` unbekannt in der Vivado-Konsole | Skripte fehlen im AppData-Ordner oder `Vivado_init.tcl` wird nicht geladen. Teil 0 prüfen, Vivado neu starten. |
| Beim Commit entsteht kein `PROJEKT.tcl` | Commit lief außerhalb der Vivado-Tcl-Konsole. Vorher `wproj` ausführen oder dort committen. |
| `'enesys' already exists in the index` | Ordner wurde schon per `git add` eingetragen. `git rm -r --cached enesys`, dann erneut `git submodule add`. |
| `.xci` erscheinen nicht in `git status` | `.gitignore` blockiert sie. `git check-ignore -v <Pfad>` zeigt die Regel (oft ein `*` am Anfang). |
| Pfad `enesys/enesys/VHDL` | Shared-Repo hat intern eine Extra-Ebene. Im Shared-Repo `VHDL/` mit `git mv` in den Root verschieben. |
| Submodule im "detached HEAD" | Vor Änderungen `git checkout main` im Ordner `enesys`. |
| Submodule-Inhalt landet am falschen Ort oder fehlt nach dem Klonen | Nicht auf Netzlaufwerk/Fileserver klonen, sondern lokal. |
| Klon bei Kollegen scheitert beim Submodule | Shared-Stand nicht gepusht, fehlende Leserechte oder kein SSH-Key auf dem Rechner. |
| `enesys` steht in `git status` als "modified" | Submodule steht auf anderem Stand als verlangt. `git submodule update --init` oder bewusst mit `git add enesys` committen. |