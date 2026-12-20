# dotfiles

Configuração do meu Arch Linux com Hyprland (config em Lua, 0.57+), com atalhos no estilo Omarchy.

## Estrutura

```
config/
  hypr/
    hyprland.lua   # config principal (monitores, visual, input, autostart)
    bindings.lua   # atalhos estilo Omarchy (+ WASD como setas com SUPER)
    apps.lua       # regras de janela por app (Nautilus, diálogos, TUIs)
install.sh         # cria os symlinks em ~/.config e aplica o tema GTK
```

## Instalação

```sh
git clone <url-do-repo> ~/dotfiles
cd ~/dotfiles
./install.sh
```

Arquivos existentes em `~/.config` são movidos para `*.backup-<data>` antes de criar os links.

## Dependências

```sh
sudo pacman -S hyprland hyprlock hypridle waybar mako kitty firefox fuzzel \
  nautilus sushi gvfs-mtp gvfs-smb cliphist wl-clipboard grim slurp \
  playerctl wireplumber neovim blueman
```

Opcionais: `hyprpicker pavucontrol btop hyprsunset tmux gnome-calculator brightnessctl`

## Atalhos principais

| Atalho | Ação |
|---|---|
| `SUPER + RETURN` | Terminal |
| `SUPER + SPACE` | Lançador de apps |
| `SUPER + Q` | Fechar janela |
| `SUPER + WASD` / setas | Mover foco |
| `SUPER + SHIFT + WASD` | Trocar janela de lugar |
| `SUPER + 1..0` | Workspace |
| `SUPER + SHIFT + F` | Gerenciador de arquivos |
| `SUPER + SHIFT + B` | Navegador |
| `SUPER + E` | Scratchpad |
| `SUPER + ESC` | Menu do sistema |
| `SUPER + K` | Lista de atalhos |
