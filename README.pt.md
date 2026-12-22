![IOViewExplorer](Screenshots/Header.png)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Criado por <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Assistência na programação · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

# IOViewExplorer 1.5.1

Use **Recarregar árvore (⌘R)** para atualizar a árvore e redesenhar as linhas. As linhas também reaparecem ao restaurar ou reabrir a janela.

Veja os dispositivos que o macOS deteta, consulte as propriedades e descubra quando se desligam.

**macOS Tahoe 26+ · Intel · Apple Silicon (M1)**

**[Transferir a 1.5.1 · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.5.1/IOViewExplorer-1.5.1-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.5.1/IOViewExplorer-1.5.1-Source.zip)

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

As propriedades permanecem visíveis durante a atualização. Compare duas capturas no menu Ficheiro e consulte o relatório HTML privado. A auditoria USB regista ligações e desconexões. O ZIP protegido exclui capturas, tabelas ACPI e identificadores pessoais. Reveja os dados antes de os partilhar.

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

Se utiliza a versão 1.0, instale a nova versão manualmente. Na versão 1.1 / 1.2 / 1.3 / 1.4, escolha **IOViewExplorer → Buscar atualizações…**.

Os testes foram realizados em Intel. Um utilizador confirmou o funcionamento num Mac M1. A Apple não autenticou a aplicação e o macOS pode bloquear a abertura.

## Como encontrar um dispositivo USB

Selecione `IOUSB` e ligue um dispositivo. Clique na entrada verde à esquerda para ver as propriedades à direita. Se os objetos terminados estiverem visíveis, a entrada passa a vermelho quando desligar o dispositivo.


## Qual é o relatório adequado?

### 1. Relatório completo

No registo em tempo real, clique com o botão direito num dispositivo e escolha **Exportar auditoria…**. O ZIP inclui um resumo, uma cópia do registo e a lista dos dispositivos PCI de todo o Mac.

### 2. Apenas dispositivos PCI

Escolha **Exportar PCI sem números de série…** para obter dois ficheiros, TXT e JSON.

### 3. Registo de desconexões

Escolha **Auditoria temporizada** no menu do registo. Defina uma duração de 1 a 60 minutos e escolha onde guardar o TXT. O TXT regista apenas as entradas que desapareceram. Consulte o histórico para ver as novas entradas e as alterações.

> **Reveja os ficheiros antes de os partilhar. O ZIP completo pode conter números de série e identificadores privados.**

[![Ver o tutorial de auditoria de hardware](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Ver o tutorial de auditoria de hardware](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Participar nos testes USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae
