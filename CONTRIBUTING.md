# Contributing to CTA: New Origins

Thank you for your interest in contributing!

## License Agreement

By submitting a contribution (pull request, patch, or other submission) to this
repository, you agree that:

1. Your contribution is your own original work, or you have the right to submit
   it under the project's licenses.
2. Your code contributions are licensed under the **MIT License** (see LICENSE).
3. Your asset contributions (art, audio, fonts) are licensed under
   **CC BY 4.0** (see assets/LICENSE), unless you specify a more permissive
   license (such as CC0).
4. You will not submit any material that is proprietary, has an incompatible
   license (NC, ND, unknown, or personal-use-only), or infringes on any
   third party's intellectual property rights.

## Accepted Licenses for Dependencies and Assets

Before adding any third-party asset, library, or data source, verify its
license is on the approved list:

- **Approved:** CC0, CC BY 4.0, MIT, BSD-2-Clause, BSD-3-Clause, Apache-2.0,
  OFL-1.1 (fonts), Public Domain.
- **Requires explicit approval:** CC BY-SA, GPL (due to share-alike/copyleft).
- **Prohibited:** NonCommercial (NC), NoDerivatives (ND), "personal use only",
  unknown license, proprietary, or no license stated.

## Asset Manifest

Every asset file added to `assets/` must have a corresponding entry in
`ASSETS_MANIFEST.csv` with: file path, name, author, source URL, license,
download date, modifications, and attribution text. Run
`python tools/check_licenses.py` to verify compliance before committing.

## Code Guidelines

- Godot 4.x with typed GDScript.
- Use `snake_case` for variables and functions, `PascalCase` for classes and
  nodes, `SCREAMING_SNAKE_CASE` for constants.
- Prefer signals over direct references between unrelated systems.
- Keep game data in Resource files (.tres) or JSON, separate from logic.
- Comment non-obvious design decisions.

## Reporting Issues

Use GitHub Issues. Include your Godot version, OS, and steps to reproduce.

## Content Policy

- All game characters, businesses, and institutions must be fictional.
- No real brand names, logos, or trademarks.
- No content that could identify real individuals.
- Violence and crime are game mechanics only; no real-world instructions.
- No hate symbols or explicit sexual content.
