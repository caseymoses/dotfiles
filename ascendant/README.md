# Ascendant on macOS

Open `nvim game/main.go` or `nvim game/resources/js/pages/Welcome.tsx` from the checkout. In normal mode, press Space followed by the two letters below. The run shortcuts only apply to Ascendant game files and their terminal split. Other projects keep the existing .NET mappings.

| Keys | Shell command | Result |
| --- | --- | --- |
| Space rp | `ascendant-dev` | Open [the local game](http://127.0.0.1:8787) in your browser once the server is ready |
| Space rs | Ctrl-C | Stop the run and discard its test journal |
| Space rt | `ascendant-dev test` | Run migrations and Go tests against a fresh PostgreSQL cluster |
| Space rb | `ascendant-dev build` | Type-check and build the client and Go app into `.local/ascendant-build/` |
| Space rc | `ascendant-dev check` | Check types, build both parts, run `go vet`, migrate and test |

Save your files before running a command. The preview uses a snapshot, so stop and start it again after edits. Each launch creates an empty journal. The loopback server supplies a temporary synthetic identity on the server side. Use invented entries only. No account, real save, existing database or `.env` file is needed.

Use `gd` for definitions, `gr` for references, `K` for hover, Space rn for rename and Space ca for code actions. Space f formats the current file and organizes imports in Go. Automatic formatting on save is off inside this game because its harness checks source hashes.

## Install or restore

Use an Apple Silicon Mac with Xcode command line tools, Homebrew, Python 3.9+, Neovim 0.11+ and this dotfiles configuration. Keep `~/.local/bin` on your shell PATH.

```sh
~/dotfiles/ascendant/install.sh
cd ~/Code/ascendant
ascendant-dev setup
ascendant-dev check
```

The installer links Go 1.27.5 and the launcher in `~/.local/bin`, installs gopls and goimports, selects Homebrew Node 24 for the commands, and builds PostgreSQL 18.7 under `~/.local/share/ascendant`. The first build can take a few minutes. It starts no background service. Restart Neovim after installation. If a previous parser flags the `ignore` line in `go.mod`, run `:TSUpdateSync gomod` and restart.

Run `ascendant-dev setup` once per checkout and again after dependency changes. It verifies Go modules and installs the locked npm packages with lifecycle scripts disabled. The repository root holds `node_modules/` so TypeScript can resolve imports while `game/` stays free of generated files.

Use these commands only in a trusted local checkout. They run saved game sources on this Mac, including new files visible to Git. Worker proposals stay in the project's offline guest. This workflow does not invoke the queue, change the private preview or deploy anything.
