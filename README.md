# Extended Emacs configuration

This version builds on the previously corrected Emacs configuration. `config.org` remains the source of truth; `init.el` tangles it to `config.el` only when needed.

## New functionality

### Fuzzy file and buffer finder

The completion stack is:

- **Vertico** for vertical minibuffer candidates.
- **Orderless** for order-independent, flex/fuzzy matching.
- **Marginalia** for candidate annotations.
- **Consult** for file and buffer selection.

`SPC f f` searches files from the current project root when Emacs recognizes a project, otherwise from `default-directory`. It uses `fd` when installed and falls back to `find`. `SPC b b` opens Consult's buffer switcher.

For the fastest file search, install `fd` on your system. Consult also detects the `fdfind` executable name used by some Debian/Ubuntu packages. Hidden files are included; `.git` itself is excluded, while `fd` continues to respect ignore rules.

### Buffers and windows

Emacs terminology:

- A **buffer** holds a file, text, or process output.
- A **window** is a pane displaying a buffer. A frame is the outer Emacs application window.

Bindings (all after `SPC`):

| Keys | Action |
|---|---|
| `b b` | Switch buffer (Consult) |
| `b n` / `b p` | Next / previous buffer |
| `b N` | Create a new empty buffer |
| `b d` | Kill current buffer |
| `w v` / `w s` | Split right / split below |
| `w h/j/k/l` | Move to left/down/up/right window |
| `w w` | Select another window |
| `w d` | Delete current window |
| `w o` | Delete all other windows |
| `w +` / `w -` | Increase / decrease window height |
| `w >` / `w <` | Increase / decrease window width |
| `w =` | Balance window sizes |
| `w u` / `w r` | Undo / redo window layout |

`winner-mode` keeps a history of window layouts for the undo/redo bindings.

### Terminal

- `t t` opens the default Vterm buffer.
- `t n` opens a new numbered terminal buffer.
- `t o` opens the default terminal in another Emacs window.

Vterm launches `$SHELL` when it is executable, otherwise it looks for Fish, Zsh, Bash, then `sh`. Bash, Zsh and Fish can all run in Vterm. Optional shell-side integration enables features such as current-directory tracking; it is not required just to use the terminal.

Vterm uses the C library `libvterm` and requires GNU Emacs with dynamic module support, CMake, and libtool. On Debian/Ubuntu, a typical starting point is:

```sh
sudo apt install build-essential cmake libtool-bin libvterm-dev
```

The exact package names can vary by distribution. On the first use of `SPC t t`, Elpaca installs Vterm and Vterm may compile its module. If module support or build dependencies are missing, the terminal package will not start until those are installed.

## Installation

1. Back up `~/.config/emacs`.
2. Extract this archive into `~/.config/emacs`, replacing the corresponding `early-init.el`, `init.el`, and `config.org`.
3. Keep your existing `elpaca/` directory and installed packages.
4. Restart Emacs. `config.el` will be regenerated from `config.org` because the Org file is newer.

No generated `config.el` is included; it is produced automatically by `init.el`.

## Validation

The Org source blocks and Lisp delimiters were checked statically. Emacs is not installed in the build environment, so this archive has not been started or benchmarked in a real Emacs session.


### Jupyter: Org Babel and JupyterLab

This configuration uses the `emacs-jupyter` package for persistent Jupyter
kernels inside Org files. It also provides a command to start JupyterLab for
the current project and open the server's authenticated local URL in the
system browser.

Leader-key bindings (after `SPC`):

| Keys | Action |
|---|---|
| `j r` | Start a Jupyter REPL |
| `j l` | Start JupyterLab for the current project and open the browser |
| `j q` | Stop the JupyterLab process started by Emacs |
| `j e` | Execute the Org source block at point |
| `j s` | Switch to the Org Babel session at point |

Use Jupyter source blocks in an Org file:

```org
#+begin_src jupyter-python
import numpy as np
np.arange(5) ** 2
#+end_src
```

The configuration sets `:session py` and `:kernel emacs-python` as defaults for
`jupyter-python`, so Python state persists across blocks using that session.
Both header arguments can be overridden on an individual block. `C-c C-c`
remains Org's standard command for executing the block at point. Evaluation
confirmation is not disabled.

The backend supports multiple Jupyter kernel languages when the corresponding
kernel is installed. `emacs-jupyter` can display several rich output types,
including images, HTML, Markdown and LaTeX. Full Jupyter widgets are more
appropriately handled by JupyterLab in the browser.

#### Python and Jupyter installation

Create a dedicated environment (example for Linux):

```sh
python3 -m venv ~/.venvs/emacs-jupyter
~/.venvs/emacs-jupyter/bin/python -m pip install --upgrade pip
~/.venvs/emacs-jupyter/bin/python -m pip install jupyterlab ipykernel
~/.venvs/emacs-jupyter/bin/python -m ipykernel install --user \
  --name emacs-python --display-name "Python (Emacs Jupyter)"
```

Make sure `~/.venvs/emacs-jupyter/bin` is on Emacs' `PATH`/`exec-path` so
`my/jupyter-lab` can find the `jupyter` executable. For example, start Emacs
from a shell where that directory has been added to `PATH`, or add it to your
shell's normal environment before launching Emacs.

`emacs-jupyter` communicates with kernels through the `emacs-zmq` module.
Emacs must have dynamic module support. On Debian/Ubuntu, the build tools and
ZeroMQ development headers are typically installed with:

```sh
sudo apt install build-essential pkg-config libzmq3-dev
```

On first use, `emacs-zmq` may offer to download a compatible module or build
one locally. The package is installed through Elpaca; the native ZeroMQ module
is a separate system-level prerequisite. If the Emacs build lacks module
support, `emacs-jupyter` cannot communicate with Jupyter kernels.

#### JupyterLab server behavior

`SPC j l` starts `jupyter lab` in the current project root (or the current
working directory if Emacs does not recognize a project). It binds the server
to `127.0.0.1`, keeps Jupyter's token authentication enabled, and opens the
URL printed by the server in the default browser. Server output is available
in `*jupyter-lab*`. `SPC j q` sends an interrupt to the server process.

This deliberately uses the system browser rather than embedding a browser
inside Emacs: JupyterLab is a JavaScript-heavy web application, and the
external browser provides the most complete compatibility for notebook UI and
widgets. Use Org Babel when you want prose, code, and results in one version-
control-friendly text file; use JupyterLab when you need the native `.ipynb`
experience.
