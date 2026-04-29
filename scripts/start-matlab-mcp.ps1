param(
  [switch]$Check
)

$ErrorActionPreference = "Stop"

function Fail([string]$Message) {
  [Console]::Error.WriteLine($Message)
  exit 1
}

function Assert-Path([string]$Name, [string]$PathValue, [string]$PathType) {
  if ([string]::IsNullOrWhiteSpace($PathValue)) {
    Fail "$Name is not set."
  }
  if (-not (Test-Path -LiteralPath $PathValue -PathType $PathType)) {
    Fail "$Name does not exist: $PathValue"
  }
}

$mcpExe = $env:MATLAB_MCP_EXE
Assert-Path "MATLAB_MCP_EXE" $mcpExe "Leaf"

$arguments = @()

if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_ROOT)) {
  Assert-Path "MATLAB_ROOT" $env:MATLAB_ROOT "Container"
  $arguments += "--matlab-root=$($env:MATLAB_ROOT)"
}

if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_INITIAL_WORKING_FOLDER)) {
  Assert-Path "MATLAB_INITIAL_WORKING_FOLDER" $env:MATLAB_INITIAL_WORKING_FOLDER "Container"
  $arguments += "--initial-working-folder=$($env:MATLAB_INITIAL_WORKING_FOLDER)"
}

$disableTelemetry = if ([string]::IsNullOrWhiteSpace($env:MATLAB_DISABLE_TELEMETRY)) { "true" } else { $env:MATLAB_DISABLE_TELEMETRY }
$initializeOnStartup = if ([string]::IsNullOrWhiteSpace($env:MATLAB_INITIALIZE_ON_STARTUP)) { "true" } else { $env:MATLAB_INITIALIZE_ON_STARTUP }
$displayMode = if ([string]::IsNullOrWhiteSpace($env:MATLAB_DISPLAY_MODE)) { "desktop" } else { $env:MATLAB_DISPLAY_MODE }

$arguments += "--disable-telemetry=$disableTelemetry"
$arguments += "--initialize-matlab-on-startup=$initializeOnStartup"
$arguments += "--matlab-display-mode=$displayMode"

if ($Check) {
  Write-Output "OK: MATLAB_MCP_EXE"
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_ROOT)) { Write-Output "OK: MATLAB_ROOT" }
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_INITIAL_WORKING_FOLDER)) { Write-Output "OK: MATLAB_INITIAL_WORKING_FOLDER" }
  Write-Output "OK: MATLAB MCP wrapper arguments are valid."
  exit 0
}

& $mcpExe @arguments
if ($LASTEXITCODE -ne $null) {
  exit $LASTEXITCODE
}
