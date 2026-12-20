[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('downloads-sorter-test-' + [guid]::NewGuid().ToString('N'))
$batch = Join-Path $testRoot 'sort-downloads.bat'

function Assert-Condition {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

function Write-Sample {
    param([string]$RelativePath, [string]$Content = 'sample')
    [System.IO.File]::WriteAllText((Join-Path $testRoot $RelativePath), $Content)
}

function Test-Sample {
    param([string]$RelativePath)
    return Test-Path -LiteralPath (Join-Path $testRoot $RelativePath) -PathType Leaf
}

try {
    New-Item -ItemType Directory -Path $testRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'sort-downloads.bat') -Destination $batch
    New-Item -ItemType Directory -Path (Join-Path $testRoot 'Documents') | Out-Null
    Write-Sample 'Documents\duplicate.pdf' 'original'
    Write-Sample 'duplicate.pdf' 'new'
    Write-Sample 'video.MP4'
    Write-Sample 'photo.jpg'
    Write-Sample 'notes.txt'
    Write-Sample 'song.mp3'
    Write-Sample 'archive.zip'
    Write-Sample 'app.exe'
    Write-Sample 'unknown.xyz'
    Write-Sample 'noextension'
    Write-Sample 'pending.crdownload'
    Write-Sample 'partial.part'
    Write-Sample 'temp.tmp'
    Write-Sample 'Hello & world!.pdf'
    Write-Sample '100% done.png'
    $unicodeName = ([string][char]0x00E9) + '.pdf'
    Write-Sample $unicodeName
    Write-Sample 'categories.ini' "; Custom mappings`r`nxyz=Research`r`n"

    $preview = & $batch /dry-run /quiet
    Assert-Condition ($LASTEXITCODE -eq 0) 'Preview returned an error.'
    Assert-Condition (($preview -join "`n").Contains('Would move')) 'Preview did not report planned moves.'
    Assert-Condition (Test-Sample 'video.MP4') 'Preview moved a source file.'
    Assert-Condition (-not (Test-Path -LiteralPath (Join-Path $testRoot 'Videos'))) 'Preview created a folder.'
    Assert-Condition (-not (Test-Path -LiteralPath (Join-Path $testRoot 'Research'))) 'Preview created a custom folder.'

    & $batch /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Sorting returned an error.'
    foreach ($path in @('Videos\video.MP4','Photos\photo.jpg','Txt Files\notes.txt','Music\song.mp3','Zip\archive.zip','Apps\app.exe','Research\unknown.xyz','Others\noextension','Documents\Hello & world!.pdf','Photos\100% done.png',('Documents\' + $unicodeName))) {
        Assert-Condition (Test-Sample $path) ("Missing destination: " + $path)
    }
    foreach ($path in @('sort-downloads.bat','categories.ini','duplicate.pdf','pending.crdownload','partial.part','temp.tmp')) {
        Assert-Condition (Test-Sample $path) ("Expected source was changed: " + $path)
    }
    Assert-Condition ([System.IO.File]::ReadAllText((Join-Path $testRoot 'Documents\duplicate.pdf')) -eq 'original') 'Duplicate destination was overwritten.'
    & $batch /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Repeat run returned an error.'
    & $batch /unknown | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 2) 'Unknown option should return 2.'
    Write-Output 'All Downloads Sorter tests passed.'
}
finally {
    $fullRoot = [System.IO.Path]::GetFullPath($testRoot)
    $tempParent = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath()).TrimEnd('\')
    if ([System.IO.Path]::GetDirectoryName($fullRoot) -eq $tempParent -and [System.IO.Path]::GetFileName($fullRoot).StartsWith('downloads-sorter-test-') -and (Test-Path -LiteralPath $fullRoot)) {
        Remove-Item -LiteralPath $fullRoot -Recurse -Force
    }
}
