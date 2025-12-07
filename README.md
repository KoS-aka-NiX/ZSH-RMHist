<p align="center">
  <img src="images/zsh-logo.png" width="110" />
  <img src="images/terminal-dark.png" width="110" />
  <img src="images/linux-tux.png" width="110" />
</p>

<h1 align="center">zsh-rmhist</h1>

<p align="center">
  A safe and extensible Zsh history cleaner with pattern deletion, line deletion,<br>
  dry-run mode, automatic rotating backups, and zero dependencies.
</p>

---

# 🌍 Multilingual Versions

This project provides **two separate command-line tools**:

| Script        | Language  | Description |
|--------------|-----------|-------------|
| `rmhist`     | English 🇬🇧 | Main / official version |
| `rmhist-fr`  | French 🇫🇷  | Full French version (help + messages) |

Both scripts share the exact same features and behavior.

---

# 🚀 Features

### • Delete by string
```bash
rmhist "password"
```

### • Delete multiple patterns
```bash
rmhist "token=" "ssh root@" "curl https://"
```

### • Delete by line number
```bash
rmhist -l 21097
```

### • Dry-run preview mode (no changes applied)
```bash
rmhist -n "password"
rmhist -n -l 10545
```

### • Automatic backups
Backups are created under:

```
~/.zsh_history_backups/
```

Only the **10 most recent** backups are kept (configurable).

### • Auto-reload Zsh history
After each cleanup:

```bash
fc -R ~/.zsh_history
```

Your session always stays in sync.

---

# 📦 Installation

### 1️⃣ Clone the repository
```bash
git clone https://github.com/<YOUR_USERNAME>/zsh-rmhist.git
cd zsh-rmhist
```

### 2️⃣ Install the script
```bash
mkdir -p ~/scripts
cp rmhist ~/scripts/
chmod +x ~/scripts/rmhist
```

### 3️⃣ Add alias to `.zshrc`
```bash
alias rmhist="$HOME/scripts/rmhist"
```

Reload Zsh:
```bash
source ~/.zshrc
```

---

# 🧪 Usage Examples

### Delete entries containing a string
```bash
rmhist "curl https://api"
```

### Delete a specific line (by number)
```bash
rmhist -l 1287
```

### Preview (safe mode)
```bash
rmhist -n "password"
```

### Show help
```bash
rmhist --help"
```

---

# 📁 Backup Rotation

Example backup file:
```
zsh_history.20251207-145320
```

Backups are rotated automatically; only recent files are kept.

---

# 🛡️ Safety Notes

- Multiple Zsh terminals may rewrite history while editing.  
- Always use **dry-run mode** for wide or sensitive patterns.  
- Only the file pointed to by `$HISTFILE` is modified.  
- The history of your active session is reloaded automatically.

---

# 🤝 Contributing

Pull requests are welcome.

Possible enhancements:

- Fuzzy pattern matching  
- Regex engine  
- Interactive UI  
- Protected keywords  
- Direct restore from backups  

---

# 📜 License

This project is licensed under the MIT License.  
See the **LICENSE** file for full details.
