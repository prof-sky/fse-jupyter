# Kurs-Image für bwJupyter

Ein Jupyter-Image mit allem, was die Übungen brauchen. Die Studierenden
müssen dann nichts mehr installieren.

## Inhalt

| Bereich | Werkzeuge |
|---|---|
| Basis | `quay.io/jupyter/scipy-notebook`: Python, Jupyter, Git, NumPy, pandas, Matplotlib |
| C/C++ | gcc/g++, make, cmake, ninja, gdb, valgrind |
| JavaScript | Bun |
| KI-Agent | OpenCode (Schlüssel bleibt pro Person: `opencode auth login`) |
| Editor | VS Code im Browser (code-server) als Kachel „VS Code“ im Launcher, mit Erweiterungen für Python, Jupyter, C++ (clangd) und Bun |
| JupyterLab | Git-Oberfläche (jupyterlab-git) |
| Python | siehe `requirements.txt`, dazu PyTorch (nur CPU) |
| Sonstiges | sqlite3, curl, unzip, tree |

**Nicht enthalten: Docker.** bwJupyter läuft selbst als Container in Kubernetes,
ohne Rechte für einen eigenen Docker-Dienst. Docker bleibt auf dem eigenen Rechner.

## Lokal bauen und testen

Docker Desktop muss laufen.

```bash
docker build -t fse-jupyter:test .
docker run --rm fse-jupyter:test bash -c "g++ --version | head -1; cmake --version | head -1; bun --version; opencode --version; code-server --version | head -1; python -c 'import grpc, torch, fastapi; print(\"ok\")'"
docker run --rm -p 8888:8888 fse-jupyter:test   # JupyterLab unter http://127.0.0.1:8888
```

## Veröffentlichen

Ein Tag `image-<version>` startet den Workflow `.github/workflows/build-image.yml`,
der das Image baut und als `ghcr.io/prof-sky/fse-jupyter:<version>` ablegt:

```bash
git tag image-2027.1 && git push origin image-2027.1
```

Das Paket auf GitHub einmalig auf **public** stellen. Immer mit fester Versionsnummer
arbeiten (`:2027.1`, `:2027.2` …): bwJupyter zieht mit „IfNotPresent“ ein bereits
vorhandenes `latest` nicht neu.

## In bwJupyter verwenden

Beim Starten „Provide a custom Docker image“ wählen und eintragen:

```
ghcr.io/prof-sky/fse-jupyter:2027.1
```

## Stand des lokalen Tests (2026-12-14)

- Bau erfolgreich, Image lokal 11,3 GB (unkomprimiert; davon viel PyTorch und Basis-Image)
- Läuft als `jovyan`; Git 2.53, g++ 15.2, CMake 4.2, Bun 1.4.5, OpenCode 1.19.6,
  code-server 4.106.3, Python 3.14, PyTorch 2.15 (CPU)
- JupyterLab startet, die Kachel „VS Code“ ist registriert, VS Code öffnet sich
  hinter dem Proxy und nutzt die Erweiterungen aus `/opt/code-server/extensions`
- Git-Oberfläche (jupyterlab-git) aktiv

## Offene Punkte

- Bleibt `~/work` beim Wechsel auf ein eigenes Image erhalten?
- Wie lange dauert der erste Start, solange das Image nicht auf dem Knoten liegt?
- `BASE_TAG` und `OPENCODE_VERSION` fest eintragen (getestet: OpenCode 1.19.6).
- Python 3.14 im Basis-Image: prüfen, ob alle Übungen damit laufen (bisher 3.13 in bwJupyter).
- Größe: Ohne PyTorch und transformers wäre das Image deutlich kleiner; die LLM-Übung könnte sie bei Bedarf selbst installieren.
