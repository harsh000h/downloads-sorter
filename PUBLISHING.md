# Publishing to GitHub

## Repository settings

- Suggested name: downloads-sorter
- Description: A Windows batch utility that organizes downloaded files into folders by extension.
- Suggested topics: windows, batch, cmd, file-organizer, downloads, automation
- Suggested visibility: Public
- License: MIT, if you have the right to distribute the code under that license.

Before publishing, review the license attribution and replace the contributor name with your preferred copyright holder. Review the script and documentation for any personal information.

## Create the repository

1. Create an empty repository on GitHub using the suggested name or your preferred name.
2. Leave the option to add a README, license, and .gitignore unchecked because these files are included here.
3. Open a terminal in this project folder.
4. Run the commands below, replacing YOUR-USERNAME with your GitHub username.

    git init
    git add .
    git commit -m "Initial release of Downloads Sorter"
    git branch -M main
    git remote add origin https://github.com/YOUR-USERNAME/downloads-sorter.git
    git push -u origin main

If Git asks for your identity, configure your preferred name and email before committing. GitHub may ask you to authenticate when pushing.

## After publishing

Check that the README renders correctly and that the batch file and license are visible. Add the description and topics in the repository settings. Consider creating a release when you want a versioned download.
