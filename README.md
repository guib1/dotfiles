# dotfiles

Meu Arch Linux com **Hyprland** (config em Lua, 0.57+), atalhos no estilo **Omarchy** e o shell **[Serpantinum](https://serpantinum.dev)** (Quickshell) cuidando da barra, notificações, lançador, lock e clipboard.

## Destaques

- Atalhos iguais aos do Omarchy, mais **WASD como setas** com `SUPER` (bom para teclado 60%)
- **Workspaces separadas por monitor**: cada monitor tem suas próprias 1–10, também na barra
- `SUPER + Q` fecha o painel do Serpantinum aberto ou, se não houver, a janela ativa
- **Bordas das janelas seguem o tema do Serpantinum** automaticamente (preset ou cores do wallpaper)
- Nautilus com o visual do Omarchy (Adwaita escuro, leve transparência, diálogos flutuantes)

## Estrutura

```
config/
  hypr/
    hyprland.lua      # principal: monitores, visual, input; carrega os módulos abaixo
    bindings.lua      # atalhos estilo Omarchy (+ WASD)
    workspaces.lua    # workspaces por monitor (blocos de 10 por monitor)
    apps.lua          # regras de janela (Nautilus, diálogos, TUIs flutuantes)
    serpantinum.lua   # inicia o Serpantinum e aponta as binds para os painéis dele
    theme-borders.lua # bordas das janelas com as cores do tema do Serpantinum
  serpantinum/
    settings.json     # configurações do shell (tema, barra, dock...)
packaging/
  serpantinum/        # PKGBUILD do Serpantinum (release oficial, sem conflito com Nautilus)
install.sh            # cria os symlinks em ~/.config e aplica o tema GTK
```

## Instalação num PC novo

```sh
# 1. Dependências base
sudo pacman -S --needed git base-devel hyprland kitty firefox neovim \
  nautilus sushi gvfs-mtp gvfs-smb wl-clipboard grim slurp playerctl \
  wireplumber blueman ttf-jetbrains-mono-nerd

# 2. Dotfiles
git clone git@github.com:guib1/dotfiles.git ~/dotfiles

# 3. Serpantinum (gera o pacote e instala com as dependências)
cd ~/dotfiles/packaging/serpantinum && makepkg -si
sudo systemctl enable --now power-profiles-daemon

# 4. Links e tema
cd ~/dotfiles && ./install.sh
```

Opcionais usados por alguns atalhos: `hyprpicker btop tmux gnome-calculator brightnessctl`

Arquivos existentes em `~/.config` são movidos para `*.backup-<data>` antes de criar os links.

> **Monitores:** `hypr/hyprland.lua` e `hypr/workspaces.lua` têm os meus monitores
> (Gigabyte GS25F2 + AOC 2250W). Em outro PC, ajuste os nomes/descrições
> (veja `hyprctl monitors`) e os blocos em `serpantinum/settings.json` → `bar.workspaces`.

## Atalhos

### Shell (Serpantinum)

| Atalho | Ação |
|---|---|
| `SUPER + SPACE` | Lançador de apps |
| `SUPER + ALT + SPACE` | Configurações do Serpantinum |
| `SUPER + CTRL + SPACE` | Seletor de wallpaper |
| `SUPER + SHIFT + CTRL + SPACE` | Tema / aparência |
| `SUPER + SHIFT + SPACE` | Esconder barra automaticamente |
| `SUPER + ESC` | Painel do sistema (energia, recursos) |
| `SUPER + K` | Lista de atalhos |
| `SUPER + CTRL + V` | Histórico do clipboard |
| `SUPER + COMMA` | Central de notificações (`+SHIFT` limpa, `+CTRL` não perturbe) |
| `SUPER + CTRL + M` | Mixer de áudio |
| `SUPER + ALT + M` / `SUPER + ALT + C` | Player de música / Calendário |
| `SUPER + CTRL + I` | Liga/desliga bloqueio por inatividade |
| `SUPER + CTRL + L` | Bloquear tela |
| `PRINT` / `SHIFT + PRINT` / `CTRL + PRINT` | Print de área / tela inteira / com editor |

### Janelas e workspaces

| Atalho | Ação |
|---|---|
| `SUPER + Q` | Fechar painel ou janela |
| `SUPER + WASD` / setas | Mover foco |
| `SUPER + SHIFT + WASD` | Trocar janela de lugar (mosaico) ou mover (flutuante) |
| `SUPER + arrastar` (esq. / dir.) | Mover / redimensionar janela com o mouse |
| `SUPER + SHIFT + CTRL + WASD` | Mandar janela para outro monitor |
| `SUPER + 1..0` | Workspace do monitor focado |
| `SUPER + SHIFT + 1..0` | Mover janela para workspace |
| `SUPER + TAB` / scroll | Próxima workspace do monitor |
| `SUPER + T` / `F` / `O` | Flutuar / tela cheia / destacar (float + pin) |
| `SUPER + E` | Scratchpad |
| `SUPER + G` | Agrupar janelas (abas) |
| `SUPER + - / =` | Redimensionar |

### Apps

| Atalho | Ação |
|---|---|
| `SUPER + RETURN` | Terminal (kitty) |
| `SUPER + SHIFT + B` | Navegador (firefox) |
| `SUPER + SHIFT + F` | Arquivos (Nautilus) |
| `SUPER + SHIFT + N` | Editor (neovim) |
| `SUPER + SHIFT + I` | ChatGPT |
| `SUPER + SHIFT + Y` | YouTube |

## Configurando o Serpantinum

```sh
serpantinum config get bar                  # ver uma opção
serpantinum config set bar.position bottom  # mudar (vale na hora)
serpantinum config edit                     # editar o settings.json
serpantinum set theme preset <nome>         # presets: serpantinum info theme presets
serpantinum restart                         # reiniciar o shell
serpantinum --help                          # qualquer comando aceita --help
```

Ou pela interface: `SUPER + ALT + SPACE`. Tudo é salvo em `config/serpantinum/settings.json`.

## Privacidade

O Serpantinum grava IP/cidade/operadora em `settings.json` (para o clima). Um filtro do git
(`.gitattributes` + `install.sh`) remove esse bloco a cada commit, então ele nunca vai para o repositório.
O ping diário anônimo está desligado (`general.dailyPing: false`).

## Atualizando o Serpantinum

Edite `pkgver` e o primeiro `sha256sums` em `packaging/serpantinum/PKGBUILD`
(release em https://github.com/ilyamiro/serpantinum/releases) e rode `makepkg -si` na pasta.
