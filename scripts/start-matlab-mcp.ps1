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

function Add-ExtensionFileArguments([string]$Name, [string]$PathList) {
  if ([string]::IsNullOrWhiteSpace($PathList)) {
    return
  }

  $separator = [System.IO.Path]::PathSeparator
  $paths = @($PathList -split [regex]::Escape([string]$separator) |
    ForEach-Object { $_.Trim() } |
    Where-Object { -not [string]::IsNullOrWhiteSpace($_) })

  foreach ($path in $paths) {
    Assert-Path $Name $path "Leaf"
    $script:arguments += "--extension-file=$path"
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

Add-ExtensionFileArguments "MATLAB_EXTENSION_FILE" $env:MATLAB_EXTENSION_FILE
Add-ExtensionFileArguments "MATLAB_EXTENSION_FILES" $env:MATLAB_EXTENSION_FILES

if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_LOG_FOLDER)) {
  Assert-Path "MATLAB_LOG_FOLDER" $env:MATLAB_LOG_FOLDER "Container"
  $arguments += "--log-folder=$($env:MATLAB_LOG_FOLDER)"
}

$disableTelemetry = if ([string]::IsNullOrWhiteSpace($env:MATLAB_DISABLE_TELEMETRY)) { "true" } else { $env:MATLAB_DISABLE_TELEMETRY }
$initializeOnStartup = if ([string]::IsNullOrWhiteSpace($env:MATLAB_INITIALIZE_ON_STARTUP)) { "false" } else { $env:MATLAB_INITIALIZE_ON_STARTUP }
$displayMode = if ([string]::IsNullOrWhiteSpace($env:MATLAB_DISPLAY_MODE)) { "nodesktop" } else { $env:MATLAB_DISPLAY_MODE }

$arguments += "--disable-telemetry=$disableTelemetry"
$arguments += "--initialize-matlab-on-startup=$initializeOnStartup"
$arguments += "--matlab-display-mode=$displayMode"

if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_SESSION_MODE)) {
  $arguments += "--matlab-session-mode=$($env:MATLAB_SESSION_MODE)"
}

if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_LOG_LEVEL)) {
  $arguments += "--log-level=$($env:MATLAB_LOG_LEVEL)"
}

if ($env:MATLAB_SETUP_MATLAB -eq "true") {
  $arguments += "--setup-matlab"
}

if ($Check) {
  Write-Output "OK: MATLAB_MCP_EXE"
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_ROOT)) { Write-Output "OK: MATLAB_ROOT" }
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_INITIAL_WORKING_FOLDER)) { Write-Output "OK: MATLAB_INITIAL_WORKING_FOLDER" }
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_EXTENSION_FILE)) { Write-Output "OK: MATLAB_EXTENSION_FILE" }
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_EXTENSION_FILES)) { Write-Output "OK: MATLAB_EXTENSION_FILES" }
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_LOG_FOLDER)) { Write-Output "OK: MATLAB_LOG_FOLDER" }
  Write-Output "OK: MATLAB_INITIALIZE_ON_STARTUP=$initializeOnStartup"
  Write-Output "OK: MATLAB_DISPLAY_MODE=$displayMode"
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_SESSION_MODE)) { Write-Output "OK: MATLAB_SESSION_MODE=$($env:MATLAB_SESSION_MODE)" }
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_LOG_LEVEL)) { Write-Output "OK: MATLAB_LOG_LEVEL=$($env:MATLAB_LOG_LEVEL)" }
  if ($env:MATLAB_SETUP_MATLAB -eq "true") { Write-Output "OK: MATLAB_SETUP_MATLAB=true" }
  Write-Output "OK: MATLAB MCP wrapper arguments are valid."
  exit 0
}

& $mcpExe @arguments
if ($LASTEXITCODE -ne $null) {
  exit $LASTEXITCODE
}
