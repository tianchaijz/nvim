My Neovim Config
====

## Docs

[Nvim API](https://neovim.io/doc/user/api.html)

## Tree-sitter on NixOS

This config uses Neovim 0.12 or later. Installing or updating language parsers
requires the Tree-sitter CLI 0.26.1 or later, a C compiler, `curl`, and `tar`.
Add the tools to your NixOS configuration and rebuild.

```nix
environment.systemPackages = with pkgs; [ tree-sitter gcc curl gnutar ];
```

You can also start Neovim in a temporary environment.

```sh
nix shell nixpkgs#tree-sitter nixpkgs#gcc nixpkgs#curl nixpkgs#gnutar -c nvim
```

On startup the config installs missing parsers when `tree-sitter` is on
`PATH`. To check the CLI version, run `tree-sitter --version`.

## Formatting on save

Install the tools for the file types you edit. To inspect the formatters
available to the current buffer, run `:ConformInfo`.

| File type | Executables |
| --- | --- |
| Go | `goimports`, `gofmt` |
| Rust | `rustfmt` |
| Lua | `stylua` with a project `stylua.toml` or `.stylua.toml` |
| C and C++ | `clang-format` |
| CMake | `cmake-format` |
| Shell scripts with filetype `sh` | `shfmt`, `shellcheck`, `patch` |
| TOML | `taplo` |

When available, `codespell` runs for all file types.
