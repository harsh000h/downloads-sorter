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
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'sort-downloads.ps1') -Destination $testRoot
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

    # Exercise the engine in the current host as well as through the batch wrapper.
    & (Join-Path $testRoot 'sort-downloads.ps1') -DryRun -Quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Direct PowerShell preview returned an error.'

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
    $photo = Join-Path $testRoot 'Photos\photo.jpg'
    $originalBytes = [IO.File]::ReadAllBytes($photo)
    $originalTime = [IO.File]::GetLastWriteTimeUtc($photo)
    [IO.File]::WriteAllText($photo, 'changed since sorting')
    & $batch /undo /dry-run /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 1) 'Undo preview should flag a modified file.'
    Assert-Condition ([IO.File]::ReadAllText($photo) -eq 'changed since sorting') 'Undo preview changed a modified file.'
    [IO.File]::WriteAllBytes($photo, $originalBytes)
    [IO.File]::SetLastWriteTimeUtc($photo, $originalTime)

    & $batch /undo /dry-run /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Undo preview returned an error.'
    Assert-Condition (Test-Sample 'Videos\video.MP4') 'Undo preview changed a file.'
    Write-Sample 'video.MP4' 'conflict'
    & $batch /undo /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 1) 'Undo should report an occupied original location.'
    Assert-Condition ([IO.File]::ReadAllText((Join-Path $testRoot 'video.MP4')) -eq 'conflict') 'Undo overwrote a file.'
    Remove-Item -LiteralPath (Join-Path $testRoot 'video.MP4')
    & $batch /undo /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Undo retry returned an error.'
    Assert-Condition (Test-Sample 'video.MP4') 'Undo did not restore the video.'
    Assert-Condition (Test-Sample 'Hello & world!.pdf') 'Undo did not restore a special filename.'
    & $batch /undo /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Empty undo returned an error.'

    & $batch /unknown | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 2) 'Unknown option should return 2.'

    $blocked = Join-Path $testRoot 'blocked'
    New-Item -ItemType Directory -Path $blocked | Out-Null
    $blockedBatch = Join-Path $blocked 'sort-downloads.bat'
    Copy-Item -LiteralPath $batch -Destination $blockedBatch
    Copy-Item -LiteralPath (Join-Path $testRoot 'sort-downloads.ps1') -Destination $blocked
    [System.IO.File]::WriteAllText((Join-Path $blocked 'categories.ini'), 'pdf=categories.ini')
    [System.IO.File]::WriteAllText((Join-Path $blocked 'sample.pdf'), 'sample')
    & $blockedBatch /dry-run /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 1) 'Preview should report a destination that is a file.'
    & $blockedBatch /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 1) 'Sorting should report a destination that is a file.'
    Assert-Condition (Test-Path -LiteralPath (Join-Path $blocked 'sample.pdf') -PathType Leaf) 'Blocked source was moved.'

    $custom = Join-Path $testRoot 'custom'
    New-Item -ItemType Directory -Path $custom | Out-Null
    $customBatch = Join-Path $custom 'sort-downloads.bat'
    Copy-Item -LiteralPath $batch -Destination $customBatch
    Copy-Item -LiteralPath (Join-Path $testRoot 'sort-downloads.ps1') -Destination $custom
    [System.IO.File]::WriteAllLines((Join-Path $custom 'categories.ini'), @('pdf=PDFs', 'pdf=Paperwork'))
    [System.IO.File]::WriteAllText((Join-Path $custom 'sample.pdf'), 'sample')
    & $customBatch /quiet | Out-Null
    Assert-Condition ($LASTEXITCODE -eq 0) 'Custom sorting returned an error.'
    Assert-Condition (Test-Path -LiteralPath (Join-Path $custom 'Paperwork\sample.pdf') -PathType Leaf) 'Last custom mapping did not override the default.'

    $invalid = Join-Path $testRoot 'invalid'
    New-Item -ItemType Directory -Path $invalid | Out-Null
    $invalidBatch = Join-Path $invalid 'sort-downloads.bat'
    Copy-Item -LiteralPath $batch -Destination $invalidBatch
    Copy-Item -LiteralPath (Join-Path $testRoot 'sort-downloads.ps1') -Destination $invalid
    [System.IO.File]::WriteAllLines((Join-Path $invalid 'categories.ini'), @('pdf=Books\Nested', 'txt=Text'))
    [System.IO.File]::WriteAllText((Join-Path $invalid 'sample.txt'), 'sample')
    foreach ($mode in @('/dry-run', '/quiet')) {
        & $invalidBatch $mode /quiet | Out-Null
        Assert-Condition ($LASTEXITCODE -eq 3) 'Invalid mappings should return exit code 3.'
        Assert-Condition (Test-Path -LiteralPath (Join-Path $invalid 'sample.txt') -PathType Leaf) 'Invalid configuration should prevent all moves.'
    }

    $callerFolder = Join-Path $testRoot 'caller'
    New-Item -ItemType Directory -Path $callerFolder | Out-Null
    $caller = Join-Path $callerFolder 'caller.cmd'
    $callerLines = @('@echo off', 'cd /d "%~dp0"', 'set "before=%CD%"', 'call "..\sort-downloads.bat" /dry-run /quiet >nul', 'if /i not "%CD%"=="%before%" exit /b 1', 'exit /b 0')
    [System.IO.File]::WriteAllLines($caller, $callerLines)
    & $caller
    Assert-Condition ($LASTEXITCODE -eq 0) 'The batch script changed the caller working directory.'
    Write-Output 'All Downloads Sorter tests passed.'
}
finally {
    $fullRoot = [System.IO.Path]::GetFullPath($testRoot)
    $tempParent = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath()).TrimEnd('\')
    if ([System.IO.Path]::GetDirectoryName($fullRoot) -eq $tempParent -and [System.IO.Path]::GetFileName($fullRoot).StartsWith('downloads-sorter-test-') -and (Test-Path -LiteralPath $fullRoot)) {
        Remove-Item -LiteralPath $fullRoot -Recurse -Force
    }
}


