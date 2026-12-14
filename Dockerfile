# Kurs-Image "Fortgeschrittene Softwareentwicklung" für bwJupyter
#
# Basis: minimal-notebook (Python, JupyterLab, Git). Bewusst nicht scipy- oder
# datascience-notebook: Die bringen LaTeX, R, scikit-learn usw. mit (mehrere GB),
# das die Übungen nicht brauchen.
ARG BASE_TAG=latest
FROM quay.io/jupyter/minimal-notebook:${BASE_TAG}

# Versionen an einer Stelle, damit sich mitten im Semester nichts ändert
ARG BUN_VERSION=1.4.5
ARG OPENCODE_VERSION=latest
ARG CODE_SERVER_VERSION=4.106.3

USER root

# C/C++-Werkzeugkette und Hilfsprogramme
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential cmake ninja-build gdb valgrind \
      curl unzip less tree sqlite3 graphviz redis-server \
 && rm -rf /var/lib/apt/lists/*

# Bun (JavaScript-Laufzeit) und OpenCode (Coding-Agent) systemweit;
# der Paket-Cache von Bun wird im selben Schritt wieder gelöscht
RUN curl -fsSL https://bun.sh/install | HOME=/root BUN_INSTALL=/usr/local bash -s "bun-v${BUN_VERSION}" \
 && HOME=/root BUN_INSTALL=/usr/local BUN_INSTALL_CACHE_DIR=/tmp/bun-cache bun add -g "opencode-ai@${OPENCODE_VERSION}" \
 && cp --dereference /usr/local/bin/opencode /tmp/opencode-bin \
 && rm -rf /tmp/bun-cache /tmp/opencode /usr/local/install /usr/local/bin/opencode \
 && mv /tmp/opencode-bin /usr/local/bin/opencode \
 && ln -s bun /usr/local/bin/node \
 && bun --version && node -e "console.log(process.version)" && opencode --version

# VS Code im Browser (code-server); Erweiterungen systemweit, weil das
# Home-Verzeichnis in bwJupyter beim Start durch das persistente Volume ersetzt wird
ENV CODE_EXTENSIONSDIR=/opt/code-server/extensions
RUN export HOME=/root \
 && curl -fsSL https://code-server.dev/install.sh | sh -s -- --version "${CODE_SERVER_VERSION}" \
 && mkdir -p "${CODE_EXTENSIONSDIR}" \
 && for ext in ms-python.python ms-toolsai.jupyter llvm-vs-code-extensions.vscode-clangd oven.bun-vscode; do \
      code-server --extensions-dir "${CODE_EXTENSIONSDIR}" --install-extension "$ext" || echo "Erweiterung $ext nicht gefunden"; \
    done \
 && chmod -R a+rX /opt/code-server \
 && rm -rf /root/.cache /root/.local/share/code-server \
 && fix-permissions "/home/${NB_USER}"

# Python-Pakete als Benutzer jovyan: Die Dateien gehören ihm dann direkt,
# ein nachträgliches fix-permissions (verdoppelt die Schicht) ist unnötig
USER ${NB_UID}
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

# C++-Notebooks über xeus-cpp (clang-repl); nur die Kernel C++20 und C++23 im Launcher
RUN mamba install -y -q -c conda-forge xeus-cpp \
 && mamba clean -afy \
 && cd /opt/conda/share/jupyter/kernels \
 && rm -rf xc11 xc17 xc23 xc23-omp xcpp17 xcpp23-omp
