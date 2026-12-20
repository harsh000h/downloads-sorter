# Downloads Sorter

A Windows batch utility that organizes files beside the script into folders by extension. Preview the moves first or customize the categories with a simple settings file.

![Downloads Sorter preview](demo.gif)

## Getting started

1. Download `sort-downloads.bat` and place it in the folder you want to organize.
2. Optionally download `categories.ini` to customize the default categories.
3. Double-click the batch file to sort, or open Command Prompt in that folder and preview first.

```bat
sort-downloads.bat /dry-run
sort-downloads.bat /quiet
```

| Option | Behavior |
| --- | --- |
| `/dry-run` | Show planned moves without creating folders or moving files |
| `/quiet` | Skip the final pause |
| `/help` | Show usage |

Options can be combined. To save a run log, redirect output to a file outside the folder being sorted.

```bat
sort-downloads.bat /dry-run /quiet > "%USERPROFILE%\sort-preview.log"
```

## Categories

| Folder | Extensions |
| --- | --- |
| Videos | mp4, mkv, avi, mov, wmv, flv, webm, 3gp |
| Photos | jpg, jpeg, png, gif, bmp, webp, heic, svg |
| Documents | pdf, doc, docx, xls, xlsx, csv, ppt, pptx |
| Txt Files | txt |
| Music | mp3, wav, aac, flac, m4a, ogg |
| Zip | zip, rar, 7z, tar, gz |
| Apps | exe, msi, apk |
| Others | Other extensions and extensionless files |

## Custom categories

Place `categories.ini` beside the batch file. Add one extension and destination folder per line, omitting the leading dot.

```ini
pdf=PDFs
epub=Books
mobi=Books
```

Mappings override the defaults. Use a single folder name per destination. Lines starting with a semicolon are comments. The last mapping for an extension wins.

Use an extension without a leading dot or spaces. Invalid mappings stop the run before any files are moved.

## Behavior

- Only files directly beside the script are processed. Existing folders are left alone.
- The running script, `categories.ini`, and files ending in `.crdownload`, `.part`, or `.tmp` are skipped.
- If a destination filename already exists, the source is left in place.
- If a destination folder name is occupied by a file, the script reports the problem and returns exit code 1, including in preview mode.
- Matching is case-insensitive and uses the final extension.
- Exit code 0 indicates completion without move errors, 1 indicates a move or folder creation failure, 2 indicates an unknown option, and 3 indicates an invalid category mapping.
- Files are moved immediately during a normal run. Preview first and keep backups of important files. Automatic undo is not yet available.

## Requirements and tests

Windows with Command Prompt is required. The test suite uses Windows PowerShell and creates a disposable folder in the system temporary directory.

```powershell
.\test-sorter.ps1
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidance and [CHANGELOG.md](CHANGELOG.md) for changes.

## License

[MIT](LICENSE).
