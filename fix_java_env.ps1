$jdk = 'C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot'
$maven = 'C:\ProgramData\chocolatey\lib\maven\apache-maven-3.9.16\bin'
$jdkBin = Join-Path $jdk 'bin'

if (-not (Test-Path $jdkBin)) {
    Write-Error "JDK bin path not found: $jdkBin"
    exit 1
}

Write-Output "Persisting JAVA_HOME to HKCU: $jdk"
& reg add "HKCU\Environment" /v JAVA_HOME /t REG_EXPAND_SZ /d "$jdk" /f | Out-Null

$existingPath = ''
try {
    $existingPath = (Get-ItemProperty -Path 'HKCU:\Environment' -Name Path -ErrorAction Stop).Path
} catch {
    $existingPath = ''
}

Write-Output "Existing HKCU Path length: $($existingPath.Length)"

$entries = if ($existingPath) { $existingPath -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' } } else { @() }
if (-not ($entries -contains $jdkBin)) { $entries += $jdkBin }
if (-not ($entries -contains $maven)) { $entries += $maven }
$newPathValue = ($entries -join ';').Trim(';')

Write-Output "Writing HKCU Path with JDK and Maven entries"
Set-ItemProperty -Path 'HKCU:\Environment' -Name Path -Value $newPathValue

Write-Output "Setting current process JAVA_HOME and PATH"
$env:JAVA_HOME = $jdk
$env:PATH = ($env:PATH.TrimEnd(';') + ';' + $jdkBin + ';' + $maven).Trim(';')

Write-Output "Current process JAVA_HOME=$env:JAVA_HOME"
Write-Output "Current process PATH contains JDKBin=" + ($env:PATH -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $jdkBin })
Write-Output "Current process PATH contains Maven=" + ($env:PATH -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $maven })

Write-Output '=== VERIFY BIN LOCATIONS ==='
if (Test-Path "$jdkBin\java.exe") { Write-Output 'java.exe exists in JDK bin' } else { Write-Error 'java.exe missing in JDK bin' }
if (Test-Path "$maven\mvn.cmd") { Write-Output 'mvn.cmd exists in Maven bin' } else { Write-Error 'mvn.cmd missing in Maven bin' }

Write-Output '=== VERIFY COMMANDS ==='
try {
    & where.exe java
} catch {
    Write-Output 'where.exe java failed'
}
try {
    & java -version
} catch {
    Write-Output 'java -version failed'
}
try {
    & mvn -version
} catch {
    Write-Output 'mvn -version failed'
}

Write-Output 'Done. If commands still fail, open a new PowerShell session to pick up HKCU environment changes.'
