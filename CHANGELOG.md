# Changelog

## Unreleased

## 1.2.1

- Fix custom category parsing in Windows PowerShell 5.1.

## 1.2.0

- Add recorded undo with preview and conflict handling.
- Run sorting through a bundled PowerShell script for reliable filename handling.

- Report destination names occupied by files during preview and sorting.
- Validate category mappings before sorting and report invalid entries.
- Add regression tests for blocked destinations and the caller working directory.

## 1.1.0

- Add dry-run preview and help options.
- Add configurable extension mappings through categories.ini.
- Report moved files and support output redirection for logs.
- Add automated Windows tests, a demonstration, and an issue template.

## 1.0.0

- Initial Windows batch organizer with extension-based categories.
- Add quiet mode, duplicate skipping, and temporary-file exclusions.

