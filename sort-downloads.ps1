[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Undo,
    [switch]$Quiet,
    [switch]$Help,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Extra
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$history = Join-Path $root '.downloads-sorter'
$config = Join-Path $root 'categories.ini'
$result = 0

function Show-Usage {
    Write-Output 'Usage: sort-downloads.bat [/dry-run] [/undo] [/quiet] [/help]'
    Write-Output '  /dry-run  Preview sorting or undo without changing files.'
    Write-Output '  /undo     Restore the most recent unfinished sorting run.'
    Write-Output '  /quiet    Skip the final pause.'
}

function Test-FolderName([string]$Name) {
    return ($Name -and $Name -ne '.' -and $Name -ne '..' -and
        $Name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -lt 0 -and
        $Name -notmatch '[. ]$')
}

function Get-Mappings {
    $map = @{}
    $groups = @{
        Videos = 'mp4 mkv avi mov wmv flv webm 3gp'
        Photos = 'jpg jpeg png gif bmp webp heic svg'
        Documents = 'pdf doc docx xls xlsx csv ppt pptx'
        'Txt Files' = 'txt'
        Music = 'mp3 wav aac flac m4a ogg'
        Zip = 'zip rar 7z tar gz'
        Apps = 'exe msi apk'
    }
    foreach ($group in $groups.Keys) {
        foreach ($ext in $groups[$group].Split(' ')) { $map[$ext] = $group }
    }
    if (Test-Path -LiteralPath $config -PathType Leaf) {
        foreach ($line in [IO.File]::ReadAllLines($config)) {
            $line = $line.Trim()
            if (-not $line -or $line.StartsWith(';')) { continue }
            $parts = $line.Split(@('='), 2)
            if ($parts.Count -ne 2 -or $parts[0] -notmatch '^[a-zA-Z0-9_-]+$' -or
                -not (Test-FolderName $parts[1])) {
                throw "Invalid category mapping: $line"
            }
            $map[$parts[0]] = $parts[1]
        }
    }
    return $map
}

function Restore-Run {
    if (-not (Test-Path -LiteralPath $history -PathType Container)) {
        Write-Output 'No sorting history to undo.'
        return 0
    }
    $journal = Get-ChildItem -LiteralPath $history -Filter '*.jsonl' -File |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $journal) {
        Write-Output 'No sorting history to undo.'
        return 0
    }
    $lines = [IO.File]::ReadAllLines($journal.FullName)
    [array]::Reverse($lines)
    $status = 0
    foreach ($line in $lines) {
        try {
            $entry = $line | ConvertFrom-Json
            if (-not (Test-FolderName $entry.name) -or -not (Test-FolderName $entry.folder)) {
                throw 'Invalid history entry.'
            }
            $source = Join-Path $root $entry.name
            $destination = Join-Path (Join-Path $root $entry.folder) $entry.name
            if (-not (Test-Path -LiteralPath $destination -PathType Leaf)) {
                if (Test-Path -LiteralPath $source -PathType Leaf) {
                    $existing = Get-Item -LiteralPath $source
                    if ($existing.Length -eq $entry.length -and $existing.LastWriteTimeUtc.Ticks -eq $entry.ticks) {
                        Write-Output "Already restored: $($entry.name)"
                        continue
                    }
                }
                throw 'Moved file is missing.'
            }
            if (Test-Path -LiteralPath $source) { throw 'Original location is occupied.' }
            $file = Get-Item -LiteralPath $destination
            if ($file.Length -ne $entry.length -or $file.LastWriteTimeUtc.Ticks -ne $entry.ticks) {
                throw 'Moved file has changed.'
            }
            if ($DryRun) {
                Write-Output "Would restore `"$($entry.name)`" from `"$($entry.folder)`""
            } else {
                [IO.File]::Move($destination, $source)
                Write-Output "Restored `"$($entry.name)`""
            }
        } catch {
            Write-Output "Could not restore: $($_.Exception.Message)"
            $status = 1
        }
    }
    if (-not $DryRun -and $status -eq 0) {
        [IO.File]::Move($journal.FullName, ($journal.FullName + '.undone'))
    }
    return $status
}

function Sort-Files {
    param([hashtable]$Map)
    $journalPath = $null
    $status = 0
    foreach ($file in Get-ChildItem -LiteralPath $root -File) {
        if ($file.Name -in @('sort-downloads.bat', 'sort-downloads.ps1', 'categories.ini') -or
            $file.Extension -in @('.crdownload', '.part', '.tmp')) { continue }
        $ext = $file.Extension.TrimStart('.')
        $folder = 'Others'
        if ($Map.ContainsKey($ext)) { $folder = $Map[$ext] }
        $dir = Join-Path $root $folder
        $destination = Join-Path $dir $file.Name
        try {
            if ((Test-Path -LiteralPath $dir) -and -not (Test-Path -LiteralPath $dir -PathType Container)) {
                throw "Destination is not a folder: $folder"
            }
            if (Test-Path -LiteralPath $destination) {
                Write-Output "Skipped existing destination: $($file.Name)"
                continue
            }
            if ($DryRun) {
                Write-Output "Would move `"$($file.Name)`" to `"$folder\`""
                continue
            }
            if (-not $journalPath) {
                [IO.Directory]::CreateDirectory($history) | Out-Null
                $journalPath = Join-Path $history ((Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssfffffffZ') + '-' + [guid]::NewGuid().ToString('N') + '.jsonl')
                [IO.File]::WriteAllText($journalPath, '')
            }
            [IO.Directory]::CreateDirectory($dir) | Out-Null
            $entry = @{ name = $file.Name; folder = $folder; length = $file.Length; ticks = $file.LastWriteTimeUtc.Ticks }
            [IO.File]::Move($file.FullName, $destination)
            try {
                $record = ($entry | ConvertTo-Json -Compress) + [Environment]::NewLine
                [IO.File]::AppendAllText($journalPath, $record, (New-Object Text.UTF8Encoding($false)))
            } catch {
                [IO.File]::Move($destination, $file.FullName)
                throw 'Could not record the move; the file was restored.'
            }
            Write-Output "Moved `"$($file.Name)`" to `"$folder\`""
        } catch {
            Write-Output "Could not move `"$($file.Name)`": $($_.Exception.Message)"
            $status = 1
        }
    }
    return $status
}

if ($Extra) {
    Write-Output "Unknown option: $($Extra -join ' ')"
    Show-Usage
    exit 2
}
if ($Help) { Show-Usage; exit 0 }
try {
    if ($Undo) {
        $result = Restore-Run | ForEach-Object { if ($_ -is [int]) { $_ } else { Write-Host $_ } }
    } else {
        try { $map = Get-Mappings } catch {
            Write-Output $_.Exception.Message
            exit 3
        }
        $result = Sort-Files $map | ForEach-Object { if ($_ -is [int]) { $_ } else { Write-Host $_ } }
    }
} catch {
    Write-Output $_.Exception.Message
    $result = 1
}
if (-not $Quiet) {
    Write-Host 'Finished. Review any messages above.'
    Read-Host 'Press Enter to close' | Out-Null
}
exit ([int]$result)
