$jdk = 'C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot'
$maven = 'C:\ProgramData\chocolatey\lib\maven\apache-maven-3.9.16\bin'

Write-Output "Checking JDK path: $jdk"
Write-Output "Checking Maven bin: $maven"

if (-not (Test-Path $jdk)) {
    Write-Error "JDK path not found: $jdk"
    exit 1
}

if (-not (Test-Path $maven)) {
    Write-Error "Maven bin path not found: $maven"
    exit 1
}

$currentJavaHome = [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User')
Write-Output "Current user JAVA_HOME: $currentJavaHome"

[Environment]::SetEnvironmentVariable('JAVA_HOME', $jdk, 'User')

$pathValue = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $pathValue) {
    $pathValue = ''
}

$jdkBin = Join-Path $jdk 'bin'
if (-not ($pathValue -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $jdkBin })) {
    $pathValue = ($pathValue.TrimEnd(';') + ';' + $jdkBin).Trim(';')
}

if (-not ($pathValue -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $maven })) {
    $pathValue = ($pathValue.TrimEnd(';') + ';' + $maven).Trim(';')
}

[Environment]::SetEnvironmentVariable('Path', $pathValue, 'User')

Write-Output "New user JAVA_HOME: " + [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User')
Write-Output "New user PATH contains JDK bin: " + ($pathValue -like '*jdk-21.0.11.10-hotspot*')
Write-Output "New user PATH contains Maven bin: " + ($pathValue -like '*apache-maven-3.9.16*')

$m2Dir = Join-Path $env:USERPROFILE '.m2'
if (-not (Test-Path $m2Dir)) {
    New-Item -ItemType Directory -Path $m2Dir | Out-Null
}

$settingsFile = Join-Path $m2Dir 'settings.xml'
if (-not (Test-Path $settingsFile)) {
    @"
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0 https://maven.apache.org/xsd/settings-1.0.0.xsd">
  <localRepository>${user.home}\.m2\repository</localRepository>
</settings>
"@ | Set-Content -Path $settingsFile -Encoding UTF8
    Write-Output "Created $settingsFile"
} else {
    Write-Output "Existing $settingsFile"
}

Write-Output 'Done. Open a new shell to use updated JAVA_HOME and PATH.'
