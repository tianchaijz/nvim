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

## Lua

[StyLua](https://github.com/JohnnyMorganz/StyLua)

```
cargo install stylua
```


## Bash/Zsh

```
pip install beautysh
```
