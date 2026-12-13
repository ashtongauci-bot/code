# Load Takedown (Revit → tributary / takedown → ETABS, RAM Concept, Inducta RCC)

Status: **Phase 1, design only. No engine code yet.**

All outputs of this tool are checked-draft calculations and need engineer review. The engineer remains responsible for the design.

## Contents so far

| Path | What |
|---|---|
| `docs/phase1_report.md` | Interpretation of "shear throw", API capability summary, proposed stack, folder structure, open questions |
| `schema/revit_export.schema.json` | Draft v0.1.0 JSON Schema for the Revit export |
| `tools/inventory_installed_software.ps1` | Read-only PowerShell inventory of Revit, ETABS, RAM, Inducta, pyRevit, Python and their APIs |
| `standards_data/` | Empty. Code values go here only when the engineer supplies them, each with its clause reference |

## Run the inventory (Windows)

```powershell
powershell -ExecutionPolicy Bypass -File tools\inventory_installed_software.ps1
```

This writes `tools\software_inventory.json`, which is gitignored. Review the file before sharing it, because it contains install paths.
