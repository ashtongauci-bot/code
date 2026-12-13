# Phase 1 report: interpretation, installed software, API capability, structure, schema

Status: DRAFT for engineer review. Nothing in this report has been tested against your installed software yet.
Written: 2026-12-13

---

## 1. "Shear throw" — interpretation to confirm

The engine is blocked until you answer this. Below is how I read it, plus the method options. Each option gives different column loads.

**My reading.** Tributary load should follow the load path actually taken by shear, not plain geometric midspan splitting. That covers three things:

| # | Effect | What it means in the engine |
|---|---|---|
| A | **Continuity** | Supports of continuous slabs and beams get more or less load than a midspan split gives. For example, the first interior support of a continuous system gets more, and the end support gets less. |
| B | **Shear transfer into walls, cores, transfers and punching** | Walls and cores collect slab and lintel shear. Flat-slab columns get a reaction, and that reaction is reported with its punching demand (V\*, and M\* transferred) for downstream checking. |
| C | **"Throw" from discontinuities** | Cantilevers load the back-span support. Openings push load to the elements beside them. Discontinued columns and walls pass their load to the transfer element under them. |

**How to apply continuity (A).** Please pick one, or a mix by slab system:

1. **Zero-shear lines.** The tributary boundary is drawn where shear is zero, not at midspan. For a continuous end span that line sits nearer the end support. The tributary polygons then *show* the continuity, so the plan overlay matches the numbers.
2. **Geometric polygons × continuity factor.** Tributary areas are drawn at midspan or on 45° lines. Each support reaction is then multiplied by an editable factor (end, first interior, interior). The polygons look like the textbook version and the factor is visible in the trace.
3. **Analysis-derived.** The tributary engine gives only the geometric answer. Continuity comes from comparing it with ETABS or RAM Concept reactions in the reconciliation view.

Option 3 always runs as a check, whichever you pick. My suggestion is option 1 for one-way and beam systems and option 2 for flat slabs, with 3 as the check. That is your call, though, and the factors must come from a reference you name.

**Questions**
- Is A + B + C what you mean by "shear throw"? Is anything missing? For example, did you mean load shared through slab bending to the next column line, or eccentric transfer from offset columns?
- Which continuity method (1 / 2 / 3), per slab system?
- What reference should the continuity factors and zero-shear positions come from? Your office notes, a textbook, or something else? I will not use values from memory.

---

## 2. Installed software — not yet inventoried

This session runs in a Linux cloud container. **It cannot see your Windows machine**, and no computer is attached to it through Remote Control. So I could not list what is installed.

**To do:** run the read-only script on the Windows machine and send me the JSON it writes:

```powershell
powershell -ExecutionPolicy Bypass -File load_takedown\tools\inventory_installed_software.ps1
```

The script needs no admin rights and makes no network calls. It changes nothing. It records:

- installed programs matching Revit, ETABS, CSI, RAM, Bentley, Inducta, pyRevit and Python
- registered COM ProgIDs (names only; it does not start any COM object)
- API DLLs, type libraries, Python API packages, help files (`.chm`, `.pdf`) and sample or template files inside those install folders
- Revit add-in manifests, Python versions and the pyRevit environment

The output includes file paths, which may show your Windows user name. Look it over before you share it.

**Recommendation for later phases.** Phases 2, 5, 6 and 7 call Revit, ETABS, RAM and RCC directly. That work needs either Claude Code running on that Windows machine, or this session attached to it through Remote Control. Engine work (tributary, takedown, wizard, viewer) can go ahead here in the meantime.

---

## 3. What each API can and cannot do (from general knowledge, to be checked against your versions)

Everything in this table is from my general knowledge of these products. **None of it is checked against your installed versions.** Once the inventory is in, I will read the API docs and type libraries on your machine. I will then replace this table with one that cites the exact DLL, help file and method names used. API method names will not be written from memory into code.

| Package | Access route | Likely can | Likely cannot / unknown | Risk for this project |
|---|---|---|---|---|
| **Revit** | Revit API (.NET). Run from pyRevit (IronPython or CPython engine) or a C# add-in. | Read all elements, geometry, parameters, `UniqueId`, linked models (rooms, floors, walls), structural load elements, analytical elements (the analytical model changed from Revit 2023). Write parameters and types in a transaction. Read worksharing checkout status. | Cannot be driven from an outside process. Calls must run inside Revit, through a command or external event. Geometry edits through the API need testing before we trust them. | Low for read. Medium for write-back (worksharing, families shared between elements). |
| **ETABS** | CSI OAPI (COM). One DLL for the API, named by version. Attach to a running instance or open a file. | Create stories, grids, materials, sections, frames, areas, load patterns, combinations. Run the analysis. Read results: frame, pier and wall forces, drifts, modal results, base reactions. Object GUID get/set, useful for Revit identity mapping. Database-tables API for wide read/write access. | No change events. Edits made by hand must be found by polling and snapshot comparison. Some settings may only be reachable through database tables, or not at all. Exact coverage depends on version. | Medium. Sync ("never lose manual edits") depends on how complete the GUID and database-table access is in your version. |
| **RAM Concept** | Bentley ships a Python API with recent CONNECT Edition releases (my understanding is that it drives a RAM Concept instance). DXF/DWG import. Plot and table export. | Probably: build a model (slab areas, columns, walls, loads), run it, read some results. Check in your version. | Unknown: which deflection and long-term results can be read numerically, and whether an existing model can be edited in place without touching manual work. Contours may only come out as images or DXF. | **High uncertainty.** Must be checked on your machine before Phase 6 is designed. |
| **RAM Structural System** | RAM Data Access (COM). ISM link to Revit. | Read the model and results. | My understanding is that Data Access mostly reads. Creating models is usually done through ISM or RAM Modeler, not Data Access. | Use only if you want it. You mainly use RAM Concept. |
| **Inducta RCC** | Unknown. | — | I have no reliable information on an import or export format or an API. **I will not guess a format.** | High until you supply the manual section and sample files. |
| **IFC** | IfcOpenShell (Python). | A secondary geometry import. | Loses Revit `UniqueId` linkage and loading-plan structure unless mapped carefully. | Low. Fallback only. |

---

## 4. Proposed stack (for you to confirm)

| Layer | Proposal | Reason / alternative |
|---|---|---|
| Revit export | **pyRevit extension** (CPython engine if your pyRevit supports it; IronPython otherwise) writing the JSON in section 6 | Quick to change and no compile step. Alternative: a C# add-in, if IT blocks pyRevit or we need faster write-back. |
| Core engine | Python 3.11+, shapely 2, numpy, pydantic v2, pytest | As in your brief. |
| Project store | SQLite (one file per project) + a folder of exports, snapshots and model copies | Versioning, decision log, scenarios, sync snapshots and results provenance live in one portable file. |
| Backend | FastAPI, local only (127.0.0.1) | |
| Frontend | three.js + a plain TypeScript build (Vite) | Geometry comes from our own JSON, so three.js directly is simpler than That Open. That Open / web-ifc only if IFC import is needed. |
| ETABS / RAM / RCC | `comtypes` for COM; RAM Concept's own Python API if your version has one; RCC is to be decided | Windows-only modules, kept apart so the engine and tests run anywhere. |
| Reports | HTML → PDF (WeasyPrint or the browser's print) | Same views as the UI, so the report matches the screen. |

**Unit boundary decision (please confirm):** the exporter writes Revit internal units (feet, radians, internal force units) exactly as the API returns them and declares them in the file. One Python module, `ltd.units`, converts to SI on import, and that module is unit-tested. This keeps the Revit-side code free of logic, and the conversion can be tested without Revit. The alternative is to convert inside Revit with `UnitUtils`, which needs Revit to test.

---

## 5. Proposed folder structure

```
load_takedown/
  README.md
  pyproject.toml
  docs/
    phase1_report.md            <- this file
    decisions/                  architecture decision records (one per decision)
  schema/
    revit_export.schema.json    draft v0.1.0 (section 6)
    CHANGELOG.md
  standards_data/               ENGINEER-SUPPLIED values with clause references (empty; you populate or confirm)
    README.md                   how the files are structured and cited
  revit_addin/
    LoadTakedown.extension/     pyRevit: Export, Export-on-change, Apply change list (later)
  src/ltd/
    units.py                    the only place unit conversion happens
    schema/                     pydantic models mirroring the JSON schema
    project/                    SQLite store, versions, provenance, staleness graph
    wizard/                     steps, decision log, templates, "not yet decided", out-of-date propagation
    standards/                  loader + validation for standards_data (refuses uncited values)
    geometry/                   plan polygons, level assignment, connectivity
    loads/                      cases, inference from architecture, LLR, combinations
    tributary/                  one module per load-path rule 1-8, each emitting a trace
    takedown/                   cumulative by level and case
    reconciliation/             tributary vs ETABS (and RAM) reactions, % difference
    connectors/
      revit/  etabs/  ram_concept/  ram_ss/  rcc/  ifc/
    sync/                       snapshots, 3-way diff, ownership, backups, sync log
    scenarios/                  baseline + edit sets, rebase, fast checks
    results_hub/                imported results with provenance, stale flags, comparisons
    report/
    api/                        FastAPI routes
  web/                          three.js viewer, plans, wizard UI, results hub
  tests/
    hand_calcs/                 worked hand calculations, written out in the test docstrings
    unit/
    fixtures/                   REAL samples you supply (gitignored if confidential)
  tools/
    inventory_installed_software.ps1
```

Client models and results should **not** be committed to GitHub. `tests/fixtures/` and the project data folders will be gitignored unless you tell me otherwise.

---

## 6. Draft JSON schema (`schema/revit_export.schema.json`)

The JSON Schema (draft 2020-12) checks out as a valid schema. Key design points for review:

1. **Keyed on Revit `UniqueId`** for every element, type, material, level, grid, load and linked room. This key drives identity mapping into ETABS, RAM and RCC, and change detection between exports.
2. **Raw and interpreted values side by side.** Each element holds its interpreted fields (curve, level refs, thickness) and a raw `parameters` bag (value, storage type, display string, spec type id). Every number can be traced back to Revit, and project parameters such as exposure class, FRL or concrete grade are picked up without changing the schema.
3. **Nothing guessed in the exporter.** Fields the exporter cannot read are left `null` and the gap is listed in `warnings`. The app then asks you. Examples: a section with no readable dimensions, a material with no density, a floor with no span-direction symbol.
4. **Element kinds:** column, framing, floor (slab, drop panel, thickening, roof, ramp), wall (including curtain), opening (shaft, floor, wall, door, window, void), stair, foundation, and `other` (lift-core families, plant, planters) for you to classify.
5. **Analytical elements** are carried next to the physical ones when present. The engine can then use either, and the choice is a wizard question.
6. **Linked models** carry their transform, levels, rooms or spaces with boundary loops, architectural floors, walls, roofs, equipment and types with layers. Load inference (Phase 4) runs on these.
7. **Revit load elements and load cases** are exported in case your template uses them as the loading plan. I still need to know your convention (section 7).
8. **Export scope** (phase, design option, worksets, categories) is recorded. "Deleted in Revit" can then be told apart from "filtered out of this export".
9. **Display mesh** per element is optional and never used for calculations.

The schema is versioned (`0.1.0-draft`). Any change gets a version bump and a changelog entry, and the importer will refuse versions it does not know.

---

## 7. Questions for you (blocking items in **bold**)

1. **"Shear throw": confirm or correct section 1, and pick the continuity method and its reference.**
2. **Run the inventory script and send the JSON.** Or attach the Windows machine to this session through Remote Control, or run Claude Code on that machine.
3. **RAM: RAM Concept only (my reading of your brief), or RAM Structural System as well?**
4. **Inducta RCC: the manual section on import and export, and a sample input and output file.** A screenshot of any import dialog also helps.
5. Revit: which version(s)? Is the model workshared? Do you use the Revit analytical model? Is the architectural model a link in the structural model?
6. Loading plan convention in your Revit template: area loads, filled regions, floor-type parameters, or something else?
7. Sample files: one real Revit model and one real ETABS model, kept off GitHub.
8. Standards data: AS 1170.1 values and the other code values must come from you, or from an extract you are licensed to supply. Do you have an existing office spreadsheet I should build the file format around?
9. Stack: are pyRevit, Python 3.11+, and pip packages allowed on your Meinhardt machine, or does IT restrict them?
10. Unit boundary: confirm "export raw internal units, convert once in Python" (section 4).

Once you have answered 1, 3 and 9, I will start Phase 0 (wizard framework). It does not depend on the installed-software answers.
