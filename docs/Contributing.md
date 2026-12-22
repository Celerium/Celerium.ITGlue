---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/Celerium.ITGlue/blob/main/.github/CONTRIBUTING.md)

---

# Contributing to Celerium.ITGlue

Thank you for helping improve Celerium.ITGlue! This guide explains how to report a problem, suggest a change, & submit a pull request.

## Report a bug or ask for help

- Search the [existing issues](https://github.com/Celerium/Celerium.ITGlue/issues) first, someone may already have reported it.
- If nothing matches, [open a new issue](https://github.com/Celerium/Celerium.ITGlue/issues/new/choose) & pick the form that fits: bug report, feature request, documentation request, or help request.
- Never post API keys, tokens, passwords, or customer data. Redact them from code samples & logs.
- Report security vulnerabilities privately, as described in the [security policy](https://github.com/Celerium/Celerium.ITGlue/blob/main/.github/SECURITY.md).

## Suggest a feature or a change

- Open a [feature request](https://github.com/Celerium/Celerium.ITGlue/issues/new?template=feature_request.yml) that describes the problem & the outcome you would like.
- Discuss larger changes in an issue before you start writing code.

## Submit a pull request

1. Fork the repository & create a branch from `main`.
2. Make your change & follow the [code standards](#code-standards).
3. Add or update the Pester tests & the comment-based help.
4. Run the tests on Windows PowerShell 5.1 & PowerShell 7+ (see [Development workflow](#development-workflow)).
5. Open a pull request & complete the pull request template.

Pull requests are reviewed as time allows. Code cleanup is usually merged when the next version is released.

## Development workflow

All the build scripts are in the `build` folder. `<Version>` is the `ModuleVersion` in `Celerium.ITGlue/Celerium.ITGlue.psd1`.

```powershell
# Install or update the build & test prerequisites
./build/Install-Prerequisites.ps1

# Add a new function or regenerate the generated functions, the module specific notes below explain how
Get-Help ./build/New-Command.ps1 -Full

# Test the source module, build the module, & test the built module
./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget notBuilt
./build/Invoke-ModuleBuild.ps1 -Version <Version>
./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget built

# Regenerate the documentation in the docs folder
./build/Invoke-HelpContent.ps1
```

- Run the tests with Windows PowerShell 5.1 (`powershell.exe`) & PowerShell 7+ (`pwsh`). The CI workflow runs them on every supported platform.
- The documentation in `docs` is generated from the comment-based help. Update the help, not the markdown.
- The built module (`build/Celerium.ITGlue/<Version>`) is not committed.

## Code standards

- Use PascalCase for functions, parameters, variables, & scripts, & an approved verb (`Get-Verb`) for every function.
- Use full command names, never aliases.
- Code must run on Windows PowerShell 5.1 & PowerShell 7+. Do not use `??`, `?.`, the ternary operator, `&&` / `||`, or `ForEach-Object -Parallel`.
- Build paths with `Join-Path`.
- Commands that change state support `-WhatIf` & `-Confirm` (`SupportsShouldProcess`).
- Unit tests are offline & repeatable: mock every API request & only use made-up values. Tests that need a real API or the internet are tagged (such as `Live` or `Online`).

## Module specific notes

- `Celerium.ITGlue/Public/**` is generated from the unofficial ITGlue OpenAPI spec `docs/ITGlue-<version>.json` (the newest file is used) by `./build/New-Command.ps1`, which also updates the export lists in `Celerium.ITGlue/Celerium.ITGlue.psd1` & `docs/endpoints.csv`. Do not edit them by hand: change the spec or the generator, run the script, & commit the result. CI fails when the generated files are out of date. Files in `Public` that are not generated are moved to `build/Archive/<date>`.
- `./build/Get-ITGlueSpec.ps1` downloads the latest spec (published in the [ITGlue-OpenAPI](https://github.com/Celerium/ITGlue-OpenAPI) repository) & `./build/Compare-ITGlueSpec.ps1` shows what changed.
- To rename or combine functions, change parameters, or tweak examples, edit the maps at the top of `build/New-Command.ps1` (for example `$FunctionNameMap`, which keeps the function names of the 1.x versions, & `$ParameterAliasMap`).
- The optional `Live` tests (`tests/Live`) send read-only requests to a real IT Glue account & are skipped by default. They need `ITGLUE_API_KEY`: `./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget notBuilt -IncludeTag Live -ExcludeTag Online`.
---

Thank you! :heart:
