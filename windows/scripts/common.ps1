function Test-DreamSkinPathEqual {
  param(
    [string]$Left,
    [string]$Right
  )

  if (-not $Left -or -not $Right) { return $false }
  try {
    $leftPath = [System.IO.Path]::GetFullPath($Left).TrimEnd('\')
    $rightPath = [System.IO.Path]::GetFullPath($Right).TrimEnd('\')
    return [string]::Equals($leftPath, $rightPath, [System.StringComparison]::OrdinalIgnoreCase)
  } catch {
    return $false
  }
}

function Stop-DreamSkinRecordedInjector {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory)]$State,
    [Parameter(Mandatory)][string]$ExpectedInjector,
    [Parameter(Mandatory)][string]$ExpectedNode
  )

  if (-not $State.injectorPid) { return $true }
  $processId = [int]$State.injectorPid
  $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
  if (-not $process) { return $true }

  $identityMatches = $true
  try {
    if (-not (Test-DreamSkinPathEqual $process.Path $ExpectedNode)) { $identityMatches = $false }
  } catch {
    $identityMatches = $false
  }

  if ($State.injectorExecutable -and
      -not (Test-DreamSkinPathEqual ([string]$State.injectorExecutable) $ExpectedNode)) {
    $identityMatches = $false
  }
  if ($State.injectorScript -and
      -not (Test-DreamSkinPathEqual ([string]$State.injectorScript) $ExpectedInjector)) {
    $identityMatches = $false
  }

  if ($State.injectorStartedAtUtc) {
    try {
      $recordedStart = [DateTimeOffset]::Parse([string]$State.injectorStartedAtUtc).UtcDateTime
      $actualStart = $process.StartTime.ToUniversalTime()
      if ([Math]::Abs(($actualStart - $recordedStart).TotalSeconds) -gt 2) {
        $identityMatches = $false
      }
    } catch {
      $identityMatches = $false
    }
  }

  $commandLine = $null
  try {
    $commandLine = (Get-CimInstance Win32_Process -Filter "ProcessId = $processId" -ErrorAction Stop).CommandLine
  } catch {}
  if ($commandLine) {
    if ($commandLine.IndexOf($ExpectedInjector, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
      $identityMatches = $false
    }
  } elseif (-not $State.injectorStartedAtUtc) {
    # Legacy state has no start time, so command-line identity is required before stopping its PID.
    $identityMatches = $false
  }

  if (-not $identityMatches) {
    Write-Warning "Refusing to stop PID $processId because it does not match the recorded Dream Skin injector identity."
    return $false
  }

  Stop-Process -Id $processId -Force -ErrorAction Stop
  return $true
}
