*This md was AI generated*
# LSP-Erweiterung für deine Emacs-Konfiguration

## Voraussetzungen

- **Emacs 29.1 oder neuer.** Die aktuelle `lsp-mode`-Version (10.0.1 laut dem offiziellen Quelltext) nennt Emacs 29.1 als Mindestversion.
- Git und eine funktionierende Elpaca-Installation (bereits in deiner Konfiguration vorhanden).
- Die jeweiligen externen Language Server aus den folgenden Abschnitten.

Die Erweiterung ist für deine vorhandene Elpaca-/`use-package`-Konfiguration gedacht. `config.org` bleibt die Quelldatei; `config.el` ist die dazu synchronisierte, von Org-Babel geladene Version.

## Enthaltene Unterstützung

| Sprache | Emacs-Paket / Client | Language Server |
|---|---|---|
| C und C++ | `lsp-mode` | `clangd` |
| Java | `lsp-java` + `lsp-mode` | Eclipse JDT Language Server |
| Python | `lsp-pyright` + `lsp-mode` | Pyright |
| TypeScript | `typescript-mode` + `lsp-mode` | `typescript-language-server` |
| Bash | `sh-mode` + `lsp-mode` | `bash-language-server` |
| Emacs Lisp | native Emacs-Werkzeuge; optional Elsa über `lsp-mode` | Elsa (experimentell) |

Zusätzliche Emacs-Pakete: `company`, `yasnippet`, `yasnippet-snippets`, `flycheck` und `lsp-ui`.

## Installation der Language Server

Die Emacs-Pakete werden über Elpaca installiert. Die eigentlichen Language Server müssen zusätzlich installiert oder verfügbar gemacht werden.

### C / C++

Installiere `clangd` über deine Distribution. Unter Debian/Ubuntu beispielsweise:

```sh
sudo apt install clangd
```

Für präzise Projekt-Ergebnisse braucht `clangd` die Compiler-Flags des Projekts. Bei CMake lässt sich die Compilation Database so erzeugen:

```sh
cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

Wenn die Datei `compile_commands.json` nicht im Projekt-Root liegt, kannst du sie dort verlinken:

```sh
ln -s build/compile_commands.json compile_commands.json
```

Bei Make-basierten Projekten kann `bear` eine `compile_commands.json` erzeugen.

### Java

Installiere ein JDK und setze `JAVA_HOME` korrekt. `lsp-java` lädt den Eclipse JDT Language Server beim ersten Start automatisch herunter. Maven- und Gradle-Projekte sollten eine reguläre Projektstruktur und ihre Build-Dateien (`pom.xml` bzw. `build.gradle`) mitbringen.

### Python

Pyright benötigt Node.js/npm. Installation:

```sh
npm install --global pyright
```

Pyright erkennt virtuelle Umgebungen in `./.venv` oder `./venv` automatisch. Bei abweichenden Umgebungsnamen lässt sich der Interpreter über die Pyright-/Projektkonfiguration festlegen.

### TypeScript

Node.js/npm werden benötigt:

```sh
npm install --global typescript typescript-language-server
```

Im Projekt sollte eine `tsconfig.json` liegen. Für projektlokale TypeScript-Versionen und Plugins kann die Konfiguration auf den TypeScript-Server des Projekts abgestimmt werden.

### Bash

```sh
npm install --global bash-language-server
```

Die Konfiguration verwendet Emacs' eingebautes `sh-mode`. Shell-Skripte mit Bash-Shebang oder `.sh`-/`.bash`-Dateiendung werden darüber bearbeitet. Für zusätzliche Shell-Diagnostik und Formatierung sind außerdem `shellcheck` und `shfmt` empfehlenswert (z. B. unter Debian/Ubuntu: `sudo apt install shellcheck shfmt`).

## Emacs Lisp: Elsa und native Werkzeuge

Emacs Lisp hat bereits eine gute native Integration: Eldoc-Dokumentation, `completion-at-point`, `xref`, Checkdoc und Byte-Compilation. Diese Funktionen sind unabhängig von einem externen LSP-Server aktiviert.

Zusätzlich ist Elsa als optionaler LSP-Server vorgesehen. **Elsas LSP-Implementierung ist laut Projekt-Dokumentation noch in Arbeit und unterstützt derzeit vor allem Hover-Informationen und Completion.** Sie ist kein gleichwertiger Ersatz für die LSP-Server der anderen Sprachen.

Die automatische Elsa-Aktivierung erfolgt nur, wenn das Emacs-Lisp-Projekt:

1. über Eask oder Cask verwaltet wird,
2. eine `Elsafile.el` im Projekt-Root besitzt,
3. das Kommando `eask` oder `cask` im `PATH` verfügbar hat.

Für Eask-Projekte die Abhängigkeit ergänzen und installieren:

```elisp
;; In der Eask-Datei
(source 'gnu)
(source 'melpa)
(development
 (depends-on "elsa"))
```

```sh
eask install-deps
```

Für Cask-Projekte:

```elisp
;; In der Cask-Datei
(depends-on "elsa")
```

```sh
cask install
```

Elsa empfiehlt, die Analyse einmal aus dem Projekt-Root zu starten, damit die Abhängigkeiten indiziert und Cache-Dateien erstellt werden:

```sh
eask exec elsa path/to/file.el
# oder:
cask exec elsa path/to/file.el
```

Danach registriert die Emacs-Konfiguration Elsa automatisch in passenden Projekten und startet `lsp-mode`. Ohne diese Projektvoraussetzungen bleiben die nativen Emacs-Lisp-Funktionen aktiv.

## Bedienung

Die LSP-Funktionen starten in C, C++, Java, Python, TypeScript und Bash automatisch beim Öffnen einer passenden Datei, sofern der jeweilige Server installiert ist.

| Tastenkürzel | Aktion |
|---|---|
| `SPC l d` | Definition öffnen |
| `SPC l D` | Deklaration öffnen |
| `SPC l i` | Implementierung öffnen |
| `SPC l t` | Typdefinition öffnen |
| `SPC l r` | Referenzen suchen |
| `SPC l n` | Symbol umbenennen |
| `SPC l a` | Code Actions |
| `SPC l h` | Dokumentation / Hover |
| `SPC l f` | Buffer formatieren |
| `SPC l s` | Workspace-Symbole suchen |
| `SPC l e` | Diagnostik-Liste öffnen |
| `SPC l R` | LSP-Workspace neu starten |

Zusätzlich stellt `lsp-mode` seine vollständige Befehlsmap unter `C-c l` bereit. Mit `M-x lsp-describe-session` lässt sich prüfen, welche Server und Workspaces aktiv sind.

## Hinweise

- Ich konnte die Konfiguration hier nicht in einer laufenden Emacs-Instanz evaluieren, da in der Ausführungsumgebung kein Emacs installiert ist. Die Dateien wurden strukturell geprüft; die tatsächliche Server-Initialisierung hängt von den oben genannten externen Programmen und Projektdateien ab.
- Die vorhandenen Konfigurationsbereiche wurden beibehalten. Die LSP-Erweiterung wurde an `config.org` angehängt und `config.el` synchron dazu aktualisiert.

## Offizielle Dokumentation

- `lsp-mode`: https://emacs-lsp.github.io/lsp-mode/
- `lsp-java`: https://emacs-lsp.github.io/lsp-java/
- `lsp-pyright`: https://emacs-lsp.github.io/lsp-pyright/
- Elsa: https://github.com/emacs-elsa/Elsa
- TypeScript Language Server: https://github.com/typescript-language-server/typescript-language-server
- Bash Language Server: https://github.com/bash-lsp/bash-language-server
- clangd: https://clangd.llvm.org/
