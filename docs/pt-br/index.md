---
layout: "page"
lang: "pt-BR"
title: "Auto Combat AI: batalha automática e modo espectador, a IA controla seu exército e vence cercos (baseado no AI General 3)"
description: "Deixe a IA controlar todo o seu exército, ou só as unidades que você escolher, nas batalhas de Total War: WARHAMMER III, e veja ela vencer, cercos com muralhas incluídos."
---
# Auto Combat AI 1.15.0 (Total War: WARHAMMER III)

[Instalar pela Oficina Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3848812442)

**Deixe a IA controlar todo o seu exército, ou só as unidades que você escolher, nas batalhas de Total War: WARHAMMER III, e veja ela vencer, cercos com muralhas incluídos.**

Medido na 1.8.0: 20 cercos com muralhas vencidos de 20, com 6 exércitos diferentes. Se funcionar para você, um joinha ajuda outros jogadores a encontrá-lo.
*Traduzido do inglês.*
Baseado no AI General 3, com novas táticas de batalha, habilidades de exército automáticas e predefinições de um clique. Uma única inscrição, nenhum requisito (MCT opcional). Use como batalha automática (autobattle, piloto automático, AFK) que você pode assistir. Textos em português no jogo.

## Perguntas dos jogadores

### Existe um mod que deixa a IA controlar todo o meu exército em Total War: WARHAMMER III?
Sim. O **Auto Combat AI** entrega todo o seu exército, ou só as unidades que você selecionar, à IA de batalha. Basta um clique no botão de IA durante a batalha, ou uma predefinição que faz isso em toda batalha. Você pode retomar qualquer unidade a qualquer momento. Funciona em batalhas em campo aberto e em cercos, no ataque e na defesa.

### Posso assistir à minha batalha em vez de usar a batalha automática do jogo?
Sim. Escolha travar a batalha, entregue seu exército à IA e assista. A opção "Câmera de espectador" move a câmera automaticamente de um combate a outro. O resultado vem da batalha de verdade, com as suas unidades e o terreno, então pode ser melhor ou pior que o da batalha automática.

### O AI General 3 ainda é atualizado? O que posso usar no lugar dele?
A página dele na Oficina diz que ele não é mais atualizado, que provavelmente ainda funciona e que outros modders podem dar continuidade a ele. O Auto Combat AI é baseado nele e continua sendo atualizado (versão 1.15.0). Mantém o mesmo botão e os mesmos atalhos, e acrescenta um plano de ataque, ordens para unidades ociosas, habilidades de exército automáticas e cercos com muralhas. Ative só um dos dois.

### A IA consegue vencer um cerco com muralhas por mim?
Sem mod de overhaul: 20 cercos com muralhas vencidos de 20 na versão 1.8.0, com 6 exércitos diferentes. Com o overhaul SFO: 1 vencido de 7, então comande esses você mesmo.

### Posso jogar com meu Senhor eu mesmo, também em terceira pessoa, enquanto a IA lidera o resto do exército?
Sim. Fique com o seu Senhor (a predefinição Semiautomático faz isso, ou selecione-o e clique no botão de IA) e dê as outras unidades à IA. Desde a 1.14.0, um botão ao lado do botão de IA também manda que elas sigam o seu Senhor: ficam ao redor dele, avançam com ele e lutam contra o que se aproximar. "Manter posição aqui" e "Atacar" são as outras duas ordens. Com um mod de terceira pessoa (Derpy's Third-Person Battles), uma batalha de teste com os dois carregados não teve erro; não testei a visão em si. Essa visão esconde a interface, inclusive o botão de ordem: escolha a ordem antes de entrar nela.

### Quais batalhas é melhor eu mesmo comandar?
Os cercos com muralhas no SFO e as batalhas em campo aberto contra dois exércitos inimigos que, juntos, são mais fortes que o seu: 0 vencidas de 8. Contra exércitos vivos (não mortos-vivos) com 0,7 a 1,05 vez a minha força, a IA venceu 27 batalhas de 36.

### Qual é o melhor mod para entregar meu exército à IA?
Vários mods fazem isso: Auto Combat AI, AI Army Control, AI General: Unified Tactics, AI General 3. Não testei todos uns contra os outros. No mesmo save, o AI General 3 sozinho ainda não tinha vencido, depois de 15 minutos, o cerco jogado com o exército do Império, e o AI Army Control sozinho não tinha vencido o cerco dele dentro do mesmo limite (um teste cada); o Auto Combat AI venceu os dois. Em cinco batalhas em campo aberto contra exércitos vivos de força próxima à nossa, o AI General 3 sozinho perdeu as cinco; o Auto Combat AI venceu 16 de 24 batalhas nos mesmos cinco confrontos (cada confronto foi jogado várias vezes). Em campo aberto, o AI Army Control também vence. Experimente um de cada vez: dois deles ativados juntos dão ordens às mesmas unidades.

### Algumas ferramentas de busca dizem que o mod foi removido da Oficina. É verdade?
Não. Ele está no ar e atualizado. A Steam coloca uma frase oculta, "removido da comunidade", no código de todas as páginas da Oficina, e algumas ferramentas a citam.

---
## Início rápido
- Inscreva-se e ative o *Auto Combat AI* no inicializador.
- Na batalha, clique no **botão de IA** (barra inferior, depois das ordens de batalha): todo o seu exército luta sozinho. Clique de novo para retomar o controle. Com unidades selecionadas, só elas.
- Para batalhas sem tocar em nada: no Mod Configuration Tool, escolha a predefinição **Totalmente autônomo**. A IA passa a receber todo o seu exército em toda batalha.

## O que ele faz
- **Chega de unidades paradas**: uma unidade entregue à IA que fica ociosa recebe uma ordem rumo a um alvo útil (primeiro os inimigos que já lutam com suas unidades, bons confrontos, poucas unidades por inimigo) e volta direto para a IA.
- **Plano de ataque**: quando você ataca, seu exército da IA marcha unido contra o exército inimigo (contra um exército muito mais fraco, suas unidades escolhem as próprias lutas) e recebe novas ordens quando as linhas se encontram.
- **Habilidades de exército**: a IA do jogo nunca as usa; o Auto Combat AI usa quase todas: ataques onde poupam suas tropas, melhorias e curas nas suas unidades. Botão liga/desliga ao lado do botão de IA.
- **Ordem ao exército** (1.14.0): um botão para todas as unidades da IA: atacar, seguir meu Senhor, manter posição aqui.
- **Totalmente automático**: nenhuma unidade é devolvida a você; a IA pode jogar a batalha inteira.
- **Lordes e heróis**: um lorde ou herói muito ferido, lutando longe do exército, recua até ele. Os feitiços são lançados pela IA do jogo.
- **Depois da vitória**: a IA persegue os inimigos em debandada.

## Comparado com o AI General 3
| Recurso | AI General 3 | Auto Combat AI |
|---|---|---|
| Entregar unidades à IA e retomá-las | Sim | Sim (mesmo botão e atalhos) |
| Plano de ataque quando você ataca | Não | Sim |
| Unidades ociosas mandadas de volta à luta | Não | Sim |
| Habilidades de exército usadas no seu lugar | Não | Sim, com botão liga/desliga |
| Predefinições (um clique) | Não | 4 predefinições |
| Idiomas | Inglês | 13 idiomas do jogo, página em 15 |

## Medido, não prometido
Exército inteiro entregue à IA, mesmo save de campanha, velocidade máxima:
- **Cerco com muralhas** (1.8.0, 6 exércitos: Nagash, Império, Anões, Khorne, Bretônia, Homens-Lagarto): 20 vitórias em 20, 307 de 334 unidades preservadas. No cerco do Império, o AI General 3 sozinho: nenhuma vitória após 15 minutos.
- **Batalha de campo** (1.2.0, os mesmos 5 exércitos contra um exército misto): 5 vitórias em 5, 82 de 85 unidades preservadas.
- **Defesa em campo** (suas 16 unidades atacadas por 11, 6 execuções): 6 vitórias em 6, 358 s em média, 78 de 96 unidades preservadas. AI General 3 sozinho: 857 s e só 1 unidade de 16 restante.
Dificuldade normal. Esses inimigos eram mortos-vivos e mais fracos que nós. Contra exércitos vivos de 0,7 a 1,05 vez a nossa força: 27 vitórias em 36.

## Opções (Mod Configuration Tool, opcional)

**Predefinições**: Totalmente autônomo, Semiautomático (você fica com seu lorde, os heróis com habilidades e as habilidades de exército), Só assistente (você escolhe as unidades), Personalizado. Além disso: modo de táticas, ajuda em batalhas de campo e na defesa, tempos de ociosidade, habilidades de exército, proteção do lorde, registro de batalha e todas as opções do AI General 3. As opções experimentais ficam desligadas.

## Onde ele atua
- Batalhas terrestres de campanha: batalhas de campo e cercos, no ataque e na defesa. Testado com exércitos de 6 facções.
- Defesa dos seus assentamentos: desde a 1.2.2 suas unidades mantêm as posições até o inimigo chegar, e desde a 1.3.0 seus suprimentos compram torres e barricadas (também durante a batalha desde a 1.4.0).
- Multijogador: só o controle do AI General 3; nossas táticas e habilidades de exército ficam desligadas.
- Batalhas personalizadas, de missão e de sobrevivência: os mesmos scripts, ainda não testados com nossas táticas.

## Compatibilidade
- **Não combine com** AI General 3, AI Army Control, Ars Tactica 2, AI General: Unified Tactics ou AI Generalissimus (todos dão ordens às mesmas unidades). Com eles, o Auto Combat AI fica desligado e o conselheiro explica o motivo. O Better Battle AI funciona junto (4 de 4 batalhas vencidas): não entregue as mesmas unidades aos dois.
- Seguro para adicionar ou remover de uma campanha em andamento (sem script de campanha).
- Mods de unidades e facções: devem funcionar (as unidades são lidas do jogo).
- **Testado com SFO e Radious**: batalhas de campo vencidas com os dois; cerco com muralhas vencido com Radious, com SFO 1 de 7.

## Problemas conhecidos
- Dois exércitos inimigos mais fortes que o seu na mesma batalha de campo: 0 vitórias em 8 nos nossos testes.
- Exércitos formados principalmente por monstros são o inimigo mais difícil: a IA vence, mas perde mais unidades. Estamos trabalhando nisso.
- Os resultados de cerco variam de uma batalha para outra (o próprio cálculo de rotas do jogo nas muralhas).
- As traduções, exceto inglês e francês, ainda não foram revisadas por falantes nativos.

## Perguntas frequentes

**Posso retomar uma unidade durante a batalha?** Sim: selecione-a e clique no botão de IA, ou pressione Shift+F10: ela é sua e a IA fica com todas as outras. Sem botão de IA? Shift+F10 sem nada selecionado dá todo o exército à IA.

**A IA usa os feitiços do meu lorde?** Sim, a IA do jogo os lança para as unidades que controla.

**O MCT é obrigatório?** Não: o botão de IA funciona sem ele. Para entregar todo o seu exército à IA em toda batalha, use a predefinição Totalmente autônomo no MCT.

**Como ele se compara ao AI Army Control?** Nos meus testes com o mesmo save, o Auto Combat AI vence cercos que o AI Army Control sozinho não venceu em 10 minutos; em batalhas de campo, os dois vencem. Não ative os dois.

## Bugs e ideias
Poste na discussão **Bug reports** com: a versão do mod, sua facção, o tipo de batalha (campo, cerco, defesa), as unidades envolvidas, o que aconteceu e seus outros mods. Anexe também auto_combat_ai_log.txt (ao lado do Warhammer3.exe): o mod o grava no fim de cada batalha, e a seguinte o substitui.

## Últimas mudanças

**1.15.0** (2027-01-01): o Senhor da Transformação usa seu Fogo Azul gratuito; "seguir meu Senhor" corrigido na defesa.

## Créditos
Baseado no [AI General 3](https://steamcommunity.com/sharedfiles/filedetails/?id=2799316652) de **paperpancake**, que convida modders a dar continuidade a ele, por sua vez baseado no AI General II de **Hambango** e **Decomposed**. Nenhum código de outros mods é usado.
