# Surveillance Drone: SysML v2 MBSE Tutorial

A small, self-contained model-based systems engineering (MBSE) example for a surveillance drone. It is meant for teams learning how requirements, architecture, behavior, allocation, and verification connect in SysML v2.

## Repository layout

| Path | Contents |
|------|----------|
| `model/` | The SysML v2 model (`.sysml` files). This is the source of truth. |
| `diagrams/` | Mermaid diagrams of the library structure and one drone instance. |
| `docs/` | Quarto tutorial pages. |
| `index.qmd`, `_quarto.yml` | Quarto website entry point and configuration. |

## Opening the model

1. Install the **SysIDE** extension in VS Code.
2. Open the `model/` folder (File > Open Folder).
3. Open `DroneArchitecture.sysml` and check the Problems panel. It should report no errors.

If you see a `global-namespace-distinguishability` warning, the folder is loaded twice. Close the folder and reopen it.

## Viewing the tutorial site

```powershell
quarto preview
```

Or build it once:

```powershell
quarto render
```

The output is written to `_site/`. Published copies are built by the GitHub Actions workflow in `.github/workflows/publish-docs.yml`.

## Suggested reading order

1. `docs/01-learning-path.qmd`: the MBSE method and the file-by-file path.
2. `docs/02-architecture.qmd`: the library structure.
3. `docs/03-behavior.qmd`: the flight-mode behavior of one instance.
4. `docs/04-exercises.qmd`: exercises to extend the model.
