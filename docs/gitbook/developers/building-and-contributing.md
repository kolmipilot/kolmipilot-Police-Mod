# Building & Contributing

## Toolchain & Validation

- **HEMTT** is used for building and validation:
  ```powershell
  hemtt check
  ```
- **Config & Stringtable Validators** (run by CI and `tools/release.py`):
  ```powershell
  python tools/config_style_checker.py
  python tools/stringtable_validator.py
  ```
- **Releases** are orchestrated via:
  ```powershell
  python tools/release.py
  ```

## Localization

All user-facing strings use `stringtable.xml` with `<Project name="KOLMIP">` and `STR_KOLMIP_{Component}_{Key}` identifiers in both **English** and **Polish**.

## Contribution Guidelines

<!-- TODO: Summarize PR workflow and link to `.github/CONTRIBUTING.md`. -->
