# zsh-rmhist
![ZSH Logo](images/zsh-logo.png)

A safe and extensible **Zsh history cleaner** featuring:

- 🧹 Remove entries by **string match**
- 🔍 Remove entries by **line number**
- 🧪 **Dry-run mode** (preview without modifying anything)
- ♻️ **Automatic rotating backups**
- 🔄 Reloads history into the active Zsh session
- ⚡ Pure Zsh, zero external dependencies

Perfect for cleaning accidental secrets, API tokens, SSH commands, or any sensitive content from your Zsh history.
![Terminal Icon](images/terminal-dark.png)

---

## 🚀 Features

### ✔ Delete by string
```bash
rmhist "password"
✔ Delete multiple patterns
bash
Copier le code
rmhist "token=" "ssh root@" "curl https://"
✔ Delete by line number
bash
Copier le code
rmhist -l 21097
✔ Dry-run mode (safe preview)
bash
Copier le code
rmhist -n "password"
rmhist -n -l 10545
✔ Automatic backups
Backups are created under:

bash
Copier le code
~/.zsh_history_backups/
Only the 10 most recent backups are kept (configurable).

✔ Reloads Zsh history seamlessly
After each cleanup, the script automatically runs:

bash
Copier le code
fc -R ~/.zsh_history
Your current shell session stays in sync.

📦 Installation
1. Clone the repository
bash
Copier le code
git clone https://github.com/<YOUR_USERNAME>/zsh-rmhist.git
cd zsh-rmhist
2. Install the script
bash
Copier le code
mkdir -p ~/scripts
cp rmhist ~/scripts/
chmod +x ~/scripts/rmhist
3. Add alias to .zshrc
zsh
Copier le code
alias rmhist="$HOME/scripts/rmhist"
Reload:

bash
Copier le code
source ~/.zshrc
🧪 Usage Examples
Delete entries containing a string
bash
Copier le code
rmhist "curl https://api"
Delete a line by number
bash
Copier le code
rmhist -l 1287
Preview only (no changes)
bash
Copier le code
rmhist -n "password"
rmhist -n -l 21097
Full help
bash
Copier le code
rmhist --help
📁 Backup Rotation
Backups are stored inside:

bash
Copier le code
~/.zsh_history_backups/
Example backup:

Copier le code
zsh_history.20251207-145320
Older backups are deleted automatically to keep only MAX_BACKUPS (default: 10).

🛡️ Safety Notes
If multiple Zsh terminals are open, another shell could rewrite history after cleanup.

Always run a dry-run for complex patterns.

The script only modifies the file pointed by $HISTFILE.
![Linux Tux](images/linux-tux.png)

🤝 Contributing
PRs are welcome!
Ideas for future enhancements:

fuzzy matching

regex modes

interactive UI

protected keywords

restore command from backup