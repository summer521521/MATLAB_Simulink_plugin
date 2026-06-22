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

function Find-MatlabMcpExecutable([string]$Directory) {
  if ([string]::IsNullOrWhiteSpace($Directory)) {
    return $null
  }
  if (-not (Test-Path -LiteralPath $Directory -PathType Container)) {
    Fail "MATLAB_MCP_HOME does not exist: $Directory"
  }

  $candidateNames = @(
    "matlab-mcp-server-windows-x64.exe",
    "matlab-mcp-core-server-win64.exe"
  )
  foreach ($name in $candidateNames) {
    $candidate = Join-Path $Directory $name
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
      return $candidate
    }
  }

  Fail "MATLAB MCP executable was not found in MATLAB_MCP_HOME: $Directory"
}

function Resolve-MatlabMcpExecutable {
  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_MCP_EXE)) {
    Assert-Path "MATLAB_MCP_EXE" $env:MATLAB_MCP_EXE "Leaf"
    return $env:MATLAB_MCP_EXE
  }

  if (-not [string]::IsNullOrWhiteSpace($env:MATLAB_MCP_HOME)) {
    return Find-MatlabMcpExecutable $env:MATLAB_MCP_HOME
  }

  $userExe = [Environment]::GetEnvironmentVariable("MATLAB_MCP_EXE", "User")
  if (-not [string]::IsNullOrWhiteSpace($userExe)) {
    Assert-Path "MATLAB_MCP_EXE" $userExe "Leaf"
    return $userExe
  }

  $userHome = [Environment]::GetEnvironmentVariable("MATLAB_MCP_HOME", "User")
  if (-not [string]::IsNullOrWhiteSpace($userHome)) {
    return Find-MatlabMcpExecutable $userHome
  }

  Fail "MATLAB MCP executable was not found. Set MATLAB_MCP_EXE or MATLAB_MCP_HOME."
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

$mcpExe = Resolve-MatlabMcpExecutable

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
  Write-Output "OK: MATLAB_MCP_EXE=$mcpExe"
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
