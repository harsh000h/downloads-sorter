# Contributing

Issues and pull requests are welcome.

## Reporting a problem

Include your Windows version, example filenames, relevant category mappings, the expected result, and any messages shown by the script. Remove personal details from filenames.

## Testing changes

Run the automated tests from Windows PowerShell in the repository folder.

```powershell
.\test-sorter.ps1
```

The tests create and remove their own temporary folder. For manual testing, copy the batch file and optional categories.ini into a disposable folder with sample files. Try /dry-run before a normal run.

## Changes

Keep changes focused. Update the README and tests when changing extension mappings or command options.
