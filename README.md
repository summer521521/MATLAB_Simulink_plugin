# MATLAB Simulink Plugin

Public Codex plugin for MATLAB MCP and Simulink modeling, simulation, baseline testing, and profiler analysis workflows.

This repository is a standalone public Codex plugin package. It contains the plugin manifest, MCP launcher, workflow skills, and lightweight validation scripts. It does not include local software installations, private databases, drawings, simulation artifacts, or machine-specific configuration.

## Requirements

- MATLAB installed locally
- MATLAB MCP executable configured with MATLAB_MCP_EXE
- Optional MATLAB_ROOT and MATLAB_INITIAL_WORKING_FOLDER

## Environment

Configure only the variables that apply to your machine:

``powershell
$env:MATLAB_MCP_EXE=<path-to-matlab-mcp-core-server-win64.exe>
$env:MATLAB_ROOT=<path-to-matlab-root>
$env:MATLAB_INITIAL_WORKING_FOLDER=<optional-working-folder>
$env:MATLAB_DISPLAY_MODE=desktop
``

## Codex Plugin Layout

- .codex-plugin/plugin.json: plugin manifest
- .mcp.json: MCP server launch definition
- skills/: Codex skills shipped by this plugin
- scripts/: MCP launcher and repository validation scripts

## Local Checks

Run structural and privacy checks before sharing changes:

``powershell
.\scripts\check-plugin.ps1
.\scripts\check-repo-privacy.ps1
``

Run the launcher smoke check after configuring local environment variables:

``powershell
.\scripts\start-matlab-mcp.ps1 -Check
``

## Notes For Contributors

- Do not commit real secrets, local absolute paths, private databases, binary project files, logs, caches, DWG files, Simulink models, or generated simulation outputs.
- Keep machine-specific configuration in environment variables.
- Keep reusable workflow knowledge in skills/ and lightweight scripts in scripts/.

## Source

This standalone repository was split from codex-personal-plugins so it can be used and improved independently.
