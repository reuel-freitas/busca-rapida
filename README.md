# Busca Rápida

Aperte **Alt + Espaço** em qualquer lugar do Windows, digite parte do nome e aperte **Enter**. Ele mostra só os seus apps: nada de resultados da web, propagandas ou "recomendados".

*[English below](#english)*

![Busca Rápida](docs/screenshot.png)

## Como instalar

1. **[Clique aqui para baixar o BuscaRapida.exe](https://github.com/reuel-freitas/busca-rapida/releases/latest/download/BuscaRapida.exe)**
2. Abra o arquivo baixado.
3. Pronto. Vai aparecer uma mensagem confirmando a instalação.

Não precisa de senha de administrador. O app já abre sozinho quando o Windows liga.

### "O Windows protegeu o computador"

O app é novo e não tem assinatura digital paga, por isso o Windows pode mostrar esse aviso na primeira vez:

1. Clique em **Mais informações**.
2. Clique em **Executar assim mesmo**.

Se o navegador disser que o arquivo "não é baixado com frequência", clique nos **três pontinhos** ao lado do download e escolha **Manter**.

## Como usar

| Tecla | O que faz |
|---|---|
| **Alt + Espaço** | Abre ou fecha a busca |
| Digitar | Filtra os apps (pode ser só um pedaço: `vsc` acha *Visual Studio Code*) |
| **↑ ↓** | Escolhe o app |
| **Enter** ou clique | Abre o app |
| **Ctrl + Enter** | Abre como administrador |
| **Esc** | Fecha |

Os apps que você mais usa vão subindo na lista.

## Quais apps aparecem

Você não precisa criar atalhos. Além de tudo que está no menu Iniciar, ele encontra sozinho:

- jogos instalados pela **Steam** e pela **Epic Games**;
- programas instalados que não criaram atalho;
- apps **portáteis**, aqueles que são só um `.exe` em Downloads, na Área de Trabalho ou em outra pasta do computador.

Quando você instala, baixa ou copia um app, ele entra na busca em poucos segundos. Quando apaga, ele sai. Instaladores e desinstaladores ficam de fora.

Se algum app não aparecer, crie um atalho dele no menu Iniciar: tudo que está lá entra na busca.

## Desinstalar

Clique com o botão direito no ícone da **lupa** perto do relógio (se não aparecer, clique na setinha **^**) e escolha **Desinstalar**.

---

## English

Press **Alt + Space** anywhere in Windows, type part of an app's name and hit **Enter**. It shows only your apps: no web results, no ads, no "recommended".

### Install

1. **[Download BuscaRapida.exe](https://github.com/reuel-freitas/busca-rapida/releases/latest/download/BuscaRapida.exe)**
2. Open the downloaded file. A message confirms the installation.

No admin rights needed, and it starts automatically with Windows.

If Windows shows **"Windows protected your PC"**, click **More info** → **Run anyway**. The app isn't signed with a paid certificate, so Windows warns about it the first time.

### Use

**Alt + Space** opens/closes · type to filter · **↑ ↓** select · **Enter** or click opens · **Ctrl + Enter** runs as admin · **Esc** closes.

### Which apps show up

No shortcuts needed. Besides everything in the Start menu, it finds **Steam** and **Epic Games** titles, installed programs that never created a shortcut, and **portable** apps (a lone `.exe` in Downloads, on the Desktop or in any other local folder). New apps show up within seconds, and deleted ones go away. Installers and uninstallers are left out.

If an app is missing, create a Start menu shortcut for it: everything there is searchable.

### Uninstall

Right-click the **magnifier** icon near the clock → **Desinstalar** (Uninstall).

---

## Para desenvolvedores / For developers

Feito em [AutoHotkey v2](https://www.autohotkey.com/). O app começa em [`BuscaRapida.ahk`](BuscaRapida.ahk) e o resto do código fica em [`src`](src):

| Onde | O que tem |
|---|---|
| [`Config.ahk`](src/Config.ahk) | Tudo que dá para personalizar: atalho, cores, transparência do vidro e pastas extras |
| [`discovery`](src/discovery) | Como os apps são encontrados: menu Iniciar, Steam, Epic, registro do Windows e varredura dos discos |
| [`indexing`](src/indexing) | Quando procurar: o índice, os avisos do Windows sobre mudanças e o processo auxiliar |
| [`ui`](src/ui) | A janela, a lista, os ícones e o menu perto do relógio |

- **Rodar sem compilar:** instale o AutoHotkey v2 e abra o `BuscaRapida.ahk`.
- **Rodar os testes:** `.\test.ps1`. Eles usam pastas e chaves de registro temporárias e não abrem nenhum app.
- **Gerar o .exe:** rode `.\build.ps1` (requer o [Ahk2Exe](https://github.com/AutoHotkey/Ahk2Exe/releases)). O arquivo sai em `dist\BuscaRapida.exe`.

### Como a descoberta funciona

A varredura roda num processo separado (`BuscaRapida.exe /index`), para a janela nunca travar. O resultado fica em `index.tsv`, ao lado do executável, e o `index.log` resume a última execução. A varredura completa acontece ao abrir o app e a cada 6 horas; entre uma e outra, só o que mudou é revisto.

O que fica de fora, de propósito ou por limitação:

- Programas de terminal e scripts (`.bat`, `.ps1`). Para incluí-los, use `EXTRA_DIRS` no `Config.ahk`.
- Discos de rede. Pendrives e HDs externos são varridos ao ser conectados e nas varreduras completas, mas não são vigiados: isso impediria "remover com segurança".
- Numa pasta com DLLs, só o programa principal aparece. Os outros executáveis quase sempre são auxiliares dele.
- Programas com o mesmo nome aparecem uma vez só.
- Portáteis empacotados como instalador (NSIS, 7-Zip, WiX), a não ser que se identifiquem como portáteis.
- Pastas do Windows, caches, temporários e pacotes de desenvolvimento. A lista está em [`FolderRules.ahk`](src/discovery/FolderRules.ahk).

## Licença / License

[MIT](LICENSE)
