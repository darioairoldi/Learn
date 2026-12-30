#requires -Version 7.2
$ErrorActionPreference='Stop'
foreach($script in 'roots.Tests.ps1','pipeline.Tests.ps1','build.Tests.ps1','artifacts.Tests.ps1'){
    & (Join-Path $PSScriptRoot $script)
}
