# Downloads Sorter

A small Windows batch utility that organizes files beside the script into folders by extension. It runs locally and needs no installation.

## Getting started

1. Download sort-downloads.bat.
2. Place it in the folder you want to organize, such as Downloads.
3. Double-click it. Review the resulting folders afterward.

For scheduled or command-line use, run:

    sort-downloads.bat /quiet

The /quiet option suppresses the final pause. Errors and skipped duplicates are still displayed.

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
| Others | All other extensions and extensionless files |

## Behavior and precautions

- Only files directly beside the script are processed. Existing folders are left alone.
- The running script and files ending in .crdownload, .part, or .tmp are skipped.
- If a destination filename already exists, the source is left in place.
- Files are moved, so try it in a test folder first and keep backups of important files.
- Extension matching is case-insensitive. File contents are not inspected.
- Exit code 0 indicates completion without move errors. Exit code 1 indicates a move or folder creation failure.

## Requirements

Windows with Command Prompt (cmd.exe). No administrator access is normally needed if you can write to the target folder.

## Contributing

See CONTRIBUTING.md for testing and contribution instructions.

## Publishing

See PUBLISHING.md for suggested repository settings and Git commands.

## License

MIT. See LICENSE.
