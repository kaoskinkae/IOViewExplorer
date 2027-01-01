![IOViewExplorer](Screenshots/Audits18.svg)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Criado por <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Assistência na programação · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

**macOS Tahoe 26+ · Intel · Apple Silicon**

**[Transferir a 2.2.2 · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Source.zip)

## Novidades da versão 2.2.2

O painel PCIe mostra apenas as portas raiz presentes no IOService de cada computador. As portas ocupadas aparecem a verde. O relatório TXT indica o estado de cada porta.

As portas HS e SS aparecem em linhas separadas, incluindo as livres. A contagem e o relatório TXT incluem ambos os grupos.

Consulte as novidades de cada versão antes de instalar a atualização. A aplicação guarda a sua preferência de transferência automática e atualiza o menu.

Abra **Gráficas** para ver a GPU de cada monitor, resolução, frequência, ligação e framebuffer. Expanda os detalhes para consultar os identificadores PCI e os controladores. Os resultados do VideoToolbox abrangem todo o sistema. Exporte o relatório em TXT.

Para passar da versão 1.x para a 2.2.2, instale a aplicação manualmente uma vez. As atualizações 2.x usam uma nova chave de assinatura Sparkle. Ative a verificação diária nos ajustes ou selecione **Buscar atualizações…**.

Os números inteiros aparecem em hexadecimal. Pesquise 1024 ou 0x400. Clique com o botão direito numa propriedade para copiar o nome, o valor completo ou o valor decimal.

**Portas PCIe (RP)** mostra apenas as portas raiz presentes no IOService. A tabela apresenta os dispositivos ligados, os modelos, os identificadores e os caminhos.

**Dispositivos USB ligados** mostra as portas HS e SS detetadas em linhas separadas. Verde indica uma porta ocupada e o contorno uma porta livre. O relatório TXT inclui ambas. Os dispositivos do mesmo hub partilham a porta de ligação.

🌐 **Rede** · Clique em Ethernet ou Wi-Fi para abrir os detalhes. Consulte o canal, o modo PHY e a velocidade de transmissão Wi-Fi quando disponíveis.

![Rede · Dados fictícios](Screenshots/network-182.png)

*Dados fictícios* · [📄 Relatório de rede · TXT](Examples/Network.txt) · [📦 Notas da versão](https://github.com/kaoskinkae/IOViewExplorer/releases/tag/v2.2.2)

👁️ **Privacidade** · Em Rede e Bluetooth, o olho revela o endereço MAC até fechar os detalhes. O TXT mantém o MAC oculto. Reveja os nomes e IP antes de partilhar.

🌳 **Navegação** · O menu Ir indica como mudar de nível ou avançar entre elementos do mesmo nível.

## 🔎 Porquê as auditorias?

Acompanhe um dispositivo USB desde o registo de E/S até ao relatório TXT. O IOViewExplorer lê através do IOKit o mesmo registo que o `ioreg`. Para discos e kexts também usa `diskutil` e `kmutil`.

### 🟦 Em que porta aparece o teclado?

![USB · HS03](Screenshots/usb-18.png)

**Demo Keyboard → HS03** · `0xAA300000` · [📄 Excerto TXT](Examples/USB.txt)

<details>
<summary><b>Mais exemplos · APFS + Kexts</b></summary>

### 🟢 Qual é o disco de arranque?

![APFS · disk0](Screenshots/storage-18.png)

**Orion Demo NVMe → disk0** · APFS · [📄 Excerto TXT](Examples/Storage.txt)

### 🟣 Que kext foi carregado?

![DemoAudio · 2.1.0](Screenshots/kext-18.png)

**DemoAudio → 2.1.0** · `kmutil` · [📄 Excerto TXT](Examples/Kexts.txt)

</details>

Bluetooth distingue os dispositivos ligados e desligados. Som destaca a vermelho os kexts carregados e as versões. Clique numa linha Thunderbolt / USB4 para ver os detalhes.

Procure atualizações dos kexts no GitHub. 🟢 Atualizado · 🔴 Atualização disponível · ⚪ Não verificado ou versão local superior. Transferências abre a página do autor, sem instalar kexts nem alterar a EFI.

Armazenamento mostra uma linha por disco físico com formato, capacidade total e espaço ocupado. O ponto verde identifica o disco de arranque do macOS. Um traço indica um valor indisponível.

## Auditorias

Consulte USB, monitores e conectores framebuffer, rede, Bluetooth, armazenamento, som e kexts Hackintosh. Selecione uma linha para ver detalhes ou exporte a lista pelo ícone TXT.

Use **Recarregar árvore (⌘R)** para atualizar a árvore e redesenhar as linhas. As linhas também reaparecem ao restaurar ou reabrir a janela.

Veja os dispositivos que o macOS deteta, consulte as propriedades e descubra quando se desligam.

A barra de estado conta as entradas novas (+), desligadas (−) e modificadas (~), incluindo os ramos recolhidos. Ative os ícones em Ajustes → Visualização. As imagens usam dados de exemplo.

![IOViewExplorer 1.5.1 ☀](Screenshots/Claro.png)

![IOViewExplorer 1.5.1 ☾](Screenshots/Oscuro.png)

## Por que criei o IOViewExplorer

O IORegistryExplorer 3.0.2 (14) da Apple fechou inesperadamente no meu computador Intel com macOS Tahoe 26.7.4. Comuniquei a falha à Apple. Como não recebi resposta, decidi criar o IOViewExplorer.

Queria manter a vista em árvore e ver o que mudava ao desligar um dispositivo.

**[Sugerir uma melhoria](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=idea.md) · [Comunicar um erro](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=bug.md)**

Indique as versões da aplicação e do macOS, o processador e os passos. Evite publicar dados pessoais ou cópias completas do registo.

## Novidades 1.4

A barra compacta deixa mais espaço para os dispositivos. As setas circulares junto à versão procuram atualizações. O azul indica uma pesquisa diária e o cinzento uma pesquisa manual.

## Registo e auditorias

**Auditorias → USB**

Ligue um dispositivo USB de cada vez. O TXT regista os eventos em UTC e as portas HS ou SS disponíveis.

A árvore numerada e a lista global seguem os IDs do registo. Não indicam quando os controladores arrancaram.

## Cores da árvore

| | Estado | Desde a última leitura |
|---|---|---|
| 🔴 **Vermelho** | **Desconectado** | O histórico mantém o ramo e as últimas propriedades. |
| 🟢 **Verde** | **Novo** | Foi detetada uma nova entrada. |
| 🟠 **Laranja** | **Alterado** | A entrada continua ativa. Verifica as propriedades destacadas. |
| ⚪ **Normal** | **Ativo** | Sem alterações detetadas. A cor acompanha o tema. |

## Instalação

Descarregue o ZIP Universal para Intel ou Apple Silicon. Feche a versão anterior, descomprima o ficheiro e mova a aplicação para Aplicações.

Para passar da versão 1.x para a 2.2.2, instale a aplicação manualmente uma vez. As atualizações 2.x usam uma nova chave de assinatura Sparkle. Ative a verificação diária nos ajustes ou selecione **Buscar atualizações…**.

Testada em Intel. Faltam testes da versão 2.2.2 em Apple Silicon. Assinatura local sem notarização da Apple.

## Como encontrar um dispositivo USB

Selecione `IOUSB` e ligue um dispositivo. Clique na entrada verde à esquerda para ver as propriedades à direita. Se os objetos terminados estiverem visíveis, a entrada passa a vermelho quando desligar o dispositivo.


## Qual é o relatório adequado?

### 1. Relatório completo

**Auditorias → DSDT · IOReg · PCI**

Confirme para guardar o ZIP e a pasta. DSDT.aml requer ACPI. DSDT.dsl e a cópia de texto DSDT.dst também requerem descompilação com iASL.

- `IOViewExplorer.ioreg` · `Audit.txt`
- `pcidevices.txt` · `pcidevices.json` · `pcidevices.plist` · `pcidevices.dsl`

### 2. Registo de desconexões

**Auditorias → Auditoria temporizada** · 1–60 min · TXT · UTC

> **Reveja os ficheiros antes de os partilhar. O ZIP completo pode conter números de série e identificadores privados.**

[![Ver o tutorial de auditoria de hardware](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Ver o tutorial de auditoria de hardware](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Participar nos testes USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae


## 💙 Obrigado à comunidade Hackintosh

Partilhei ideias com ambos os projetos. Obrigado ao [Hackintool](https://github.com/benbaker76/Hackintool) pela inspiração na análise USB e PCI e ao [About This Hack](https://github.com/2009-Nissan-Cube/About-This-Hack) pela clareza das fichas dos dispositivos.

**Estamos em constante evolução.**  
[💬 Partilhe um teste ou uma sugestão](https://github.com/kaoskinkae/IOViewExplorer/issues/new) · kaoskinkae · Hackintosh España
