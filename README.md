<p align="center"><img src="bin/assets/logo.png" alt="VICY67 - GelattoGames" width="360"></p>

# VICY67

Launcher da **GelattoGames** (Silveira Software) para jogar com as melhores features do Larp e do VODKA, unidas e otimizadas, em português, com geração de quadros **MFG Super Motion até 6x** nas RTX 2000/3000.

Fork do [StivenLVDK v3.8](https://github.com/Stiven0101/StivenLVDK/releases/tag/v3.8) (Stiven Melo, GPL-3.0), com nome, logo, cores e distribuição próprios.

## Para jogar

1. Baixe o `VICY67-vX.Y.zip` em **[Releases](https://github.com/GelattoGames/VICY67/releases/latest)** (o "Source code" não traz os binários).
2. Extraia numa pasta num SSD.
3. Abra **`VICY67 Launcher.exe`**, escolha a pasta do jogo (a que tem `game_scarlett_master.exe`) e clique em **JOGAR**.

Dentro do jogo: **F10** abre as configurações gráficas, **F9** mostra o FPS.

Detalhes de todas as opções: [LEIA-VICY67.txt](LEIA-VICY67.txt).

## O que tem

| Gerador | Placas | Multiplicador |
|---|---|---|
| MFG Super Motion (DLSS FG liberado, dlssg_sm86) — recomendado | RTX 20/30 | 2x a 6x |
| DLSS FG nativo | RTX 40/50 | até 6x (RTX 50) |
| FSR 3 FG | NVIDIA e AMD | 2x |
| MVFG / XeSS FG | AMD (experimental) | 2x a 6x / 2x |

O launcher detecta a placa: NVIDIA abre o VODKA (`bin\vodka.exe`), AMD abre o larp-amd (`bin\larp-amd\larp.exe`).

## Estrutura

- `bin\launcher.ps1` — o launcher (WPF); `VICY67 Launcher.exe` só o abre sem console (fonte em `bin\assets\launcher-exe.cs`).
- `bin\launch.ps1` — abre o jogo com o núcleo certo e as variáveis de cada gerador.
- `bin\placa.ps1` — detecção da placa de vídeo.
- `padrao-vicy67\` — configurações padrão usadas por "Restaurar padrão".
- Binários (`*.exe`, `*.dll`) ficam fora do git e vão no zip da Release.

## Montar uma Release

```powershell
Compress-Archive -Path * -DestinationPath ..\VICY67-v1.3.zip
```

Rode numa cópia limpa do pacote, sem `cache\`, `logs\`, `game-dir.txt` e `bin\launcher.json`.

Para todo mundo receber a versão nova:

1. Suba `$appVersion` em `bin\launcher.ps1` (ex.: `'1.3'`).
2. Publique uma Release com a tag `v1.3` e o zip `VICY67-v1.3.zip` em Assets (o nome precisa começar com `VICY67-` e terminar em `.zip`).

A partir da v1.2, o launcher confere a Release mais nova ao abrir. Se ela for mais nova, ele baixa o zip, fecha, copia os arquivos por cima e abre de novo. Os arquivos de cada PC ficam como estão: `options.ini`, `bindings.ini`, `controls.ini`, as configurações do jogo em `data\`, saves, cache de shaders, logs, pasta do jogo e `bin\launcher.json`. Quem está na v1.0 ou na v1.1 precisa baixar a v1.2 uma vez à mão.

## Créditos e licença

GPL-3.0 ([LICENSE](LICENSE)). Baseado em:

- [StivenLVDK](https://github.com/Stiven0101/StivenLVDK) — Stiven Melo, GPL-3.0
- [Larp](https://github.com/larpcity/larp) — LarpCity, GPL-3.0-or-later
- [larp-amd](https://github.com/iceboerg00/larp-amd) — iceboerg00, GPL-3.0-or-later
- [VODKA](https://github.com/skuza-oss/vodka) — skuza, GPL-3.0-or-later
- [dlssg_for_sm86](https://github.com/sdli1995/dlssg_for_sm86) — sdli1995, MIT
- NVIDIA Streamline/DLSS, Intel XeSS (licenças em `bin\`)

As mudanças nos núcleos estão em `bin\licencas-vodka\fonte-stivenlarp\` e `bin\larp-amd\stivenlvdk-larp.patch`. Veja [BUILD.txt](BUILD.txt).

VICY67 não é afiliado à Rockstar Games nem à Take-Two. Use com uma cópia legal do jogo.
