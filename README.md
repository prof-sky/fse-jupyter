# Kurs-Image für bwJupyter

Ein Jupyter-Image mit allem, was die Übungen brauchen. Die Studierenden
müssen dann nichts mehr installieren.

## Inhalt

| Bereich | Werkzeuge |
|---|---|
| Basis | `quay.io/jupyter/minimal-notebook`: Python, Jupyter, Git; dazu NumPy, pandas, Matplotlib |
| C/C++ | gcc/g++, make, cmake, ninja, gdb, valgrind |
| C++-Notebooks | xeus-cpp, Kernel „C++20“ und „C++23“ (clang-repl) |
| JavaScript | Bun, auch als `node` aufrufbar (kein Node.js/npm: `bun install`, `bun add`, `bunx` statt `npm`/`npx`) |
| KI-Agent | OpenCode (Schlüssel bleibt pro Person: `opencode auth login`) |
| Editor | VS Code im Browser (code-server) als Kachel „VS Code“ im Launcher, mit Erweiterungen für Python, Jupyter, C++ (clangd) und Bun |
| JupyterLab | Git-Oberfläche (jupyterlab-git), ipywidgets |
| Python | siehe `requirements.txt`, dazu uv; ohne PyTorch |
| Sonstiges | sqlite3, redis-server, graphviz (`dot`, für pydeps), curl, unzip, tree |

**Nicht enthalten: Docker.** bwJupyter läuft selbst als Container in Kubernetes,
ohne Rechte für einen eigenen Docker-Dienst. Docker bleibt auf dem eigenen Rechner.
Für die Compose-Übung mit Redis lässt sich `redis-server` direkt neben der App starten.

**Nicht enthalten: PyTorch und transformers.** Die LLM-Übungen laufen im bwJupyter-Profil „Jupyter PyTorch“.

## Lokal bauen und testen

Docker Desktop muss laufen.

```bash
docker build -t fse-jupyter:test .
docker run --rm fse-jupyter:test bash -c "g++ --version | head -1; cmake --version | head -1; bun --version; opencode --version; code-server --version | head -1; python -c 'import grpc, torch, fastapi; print(\"ok\")'"
docker run --rm -p 8888:8888 fse-jupyter:test   # JupyterLab unter http://127.0.0.1:8888
```

## Veröffentlichen

Das Image muss öffentlich abrufbar sein, z. B. in der GitHub Container Registry.
Die Vorlage `build-image.yml` gehört nach `.github/workflows/` im Repository
`prof-sky/FSE` und baut bei jeder Änderung in diesem Ordner sowie bei einem Tag
`image-*`. Danach das Paket auf GitHub einmalig auf **public** stellen.

Immer mit fester Versionsnummer veröffentlichen (`:2027.1`, `:2027.2` …), nicht nur
`latest`: bwJupyter zieht mit „IfNotPresent“ ein bereits vorhandenes `latest` nicht neu.

## In bwJupyter verwenden

Beim Starten „Provide a custom Docker image“ wählen und eintragen:

```
ghcr.io/prof-sky/fse-jupyter:2027.3
```

## Teststand (2026-12-14)

Lokal: Image 6,34 GB (unkomprimiert, davon 1,1 GB xeus-cpp), Basis minimal-notebook, ohne PyTorch.
Läuft als `jovyan`; Git 2.53, g++ 15.2, CMake 4.2, Bun 1.4.5, OpenCode 1.19.6,
code-server 4.106.3, Python 3.14.

bwJupyter, Testprofil „FSE Kurs-Image (Test)“ mit `ghcr.io/prof-sky/fse-jupyter:2027.1`:

- Image öffentlich abrufbar, ohne Pull-Secret
- Erster Start etwa 1,5 Minuten (Image wird auf den Knoten geladen)
- Mit „Mount personal home directory“ bleibt `~/work` samt FSE-Klon erhalten
- bun, opencode, code-server, g++ im Pfad; grpc, fastapi, numpy importierbar
- Kachel „VS Code“ öffnet code-server mit Python-Erweiterung
- Notebook `Program_2/Aufgabe3/grpc_demo.ipynb` läuft durch (Ergebnis 10)
- 2027.3: Kacheln „C++20“ und „C++23“ im Launcher, C++-Notebook läuft; node (über Bun), uv, dot, redis-server, ipywidgets vorhanden

## Offene Punkte

- `BASE_TAG` und `OPENCODE_VERSION` fest eintragen (getestet: OpenCode 1.19.6).
- Das gRPC-Notebook installiert Bun noch selbst nach `~/.bun`; mit dem Image unnötig.
- Enddatum des Testprofils lässt sich nicht unter 31.03.2028 setzen (Formular übernimmt es nicht).
