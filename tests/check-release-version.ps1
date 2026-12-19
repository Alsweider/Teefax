param(
    [Parameter(Mandatory = $true)][string]$Binary,
    [string]$ProjectFile = (Join-Path $PSScriptRoot '..\Teefax.pro'),
    [string]$Tag
)
$ErrorActionPreference = 'Stop'
$source = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $ProjectFile).Path)
$versions = [regex]::Matches($source, '(?m)^\s*VERSION[ \t]*=[ \t]*(\d+\.\d+\.\d+)[ \t]*(?:#[^\r\n]*)?\r?$')
if ($versions.Count -ne 1) { throw 'Teefax.pro muss genau eine VERSION im Format x.y.z enthalten.' }
$expected = $versions[0].Groups[1].Value
if ($PSBoundParameters.ContainsKey('Tag') -and $Tag -cne "v$expected") {
    throw "Tag '$Tag' passt nicht zu VERSION '$expected'."
}
$exe = Get-Item -LiteralPath $Binary
$cliOutput = & $exe.FullName --version
$cliExit = $LASTEXITCODE
$cli = ($cliOutput -join [Environment]::NewLine).Trim()
if ($cliExit -ne 0 -or $cli -cne $expected) {
    throw "--version meldet '$cli' (Exit $cliExit), erwartet '$expected'."
}
$info = $exe.VersionInfo
$windowsVersion = "$expected.0"
if ($info.FileVersion -cne $windowsVersion -or $info.ProductVersion -cne $windowsVersion) {
    throw "Dateiversion '$($info.FileVersion)' und Produktversion '$($info.ProductVersion)' muessen '$windowsVersion' sein."
}
Write-Host "Versionspruefung bestanden: --version $cli; Datei- und Produktversion $windowsVersion."
