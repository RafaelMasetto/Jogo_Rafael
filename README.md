# Lâminas de Aluguel (nome provisório)

RPG tático de mercenários em pixel art, feito em **Godot 4.7**.
Você lidera uma companhia de mercenários: viaja pelo mapa-mundo, aceita contratos,
recruta gente nas tavernas e enfrenta bandos de saqueadores em batalhas por turnos.

## Como jogar

- **`jogar.cmd`**: abre o jogo (no menu principal: *Continuar*, *Nova campanha*, *Carregar*, *Sair*).
- **`editor.cmd`**: abre o projeto no editor do Godot. **F5** roda o jogo; com `scenes/battle.tscn` aberta, **F6** roda só uma batalha avulsa.

O Godot portátil fica em `tools/godot/` (fora do git). Se clonar o projeto em outro PC,
baixe o [Godot 4.7.2](https://godotengine.org/download/windows) e coloque os dois `.exe`
(o normal e o `_console`) em `tools/godot/` para os `.cmd` e os testes funcionarem,
ou só abra o `project.godot` num Godot 4.7 instalado.

### Mapa-mundo

| Ação | Como |
|---|---|
| Viajar | Clique no mapa |
| Atacar um bando | Clique no bando (você vai persegui-lo) |
| Visitar uma cidade | Clique na cidade |
| Pausar / continuar a viagem | `Espaço` |
| Acampar (o tempo passa e os feridos se curam mais rápido) | `R` |
| Mover a câmera | `WASD`, setas ou arrastar com o botão direito |
| Zoom / centralizar | Roda do mouse / `C` |
| Companhia (equipamento, bagagem, subir de nível) | `I` ou botão *Ver companhia* |
| Menu (salvar, carregar, menu principal, sair) | `Esc` |

- O tempo só passa enquanto a companhia **viaja ou acampa** (1 dia ≈ 20 segundos).
- **Salários** são pagos todo dia. Sem ouro, alguém deserta.
- **Terreno**: estrada é rápida; floresta e colinas atrasam; montanhas e lagos são intransitáveis.
- **Bandos** vagueiam e perseguem você se chegar perto. Passe o mouse para ver a força deles.
- **Cidades**: contratar recrutas na taverna, descansar na estalagem (cura todos), pegar **contratos**
  e comprar ou vender equipamento no **mercado**. Cada cidade tem um **povo** (ver *Raças*).
  Cumpra o contrato derrotando o bando marcado com ◆ e volte à cidade para receber.
- Feridos continuam feridos depois da batalha. Quem cai em combate pode ser resgatado com vida, mas **ferido**
  (ver *Batalha*); quem morre, morre de vez.

### Progressão

- **Experiência (XP)**: cada mercenário ganha 1 XP por ponto de dano causado, 20 por inimigo abatido
  e mais 20 se estiver de pé no fim de uma vitória. Níveis vão até o 11.
- **Subir de nível**: aparece um ▲ ao lado do nome. Na tela da **Companhia** (`I`), escolha
  **3 de 7 atributos** para melhorar; o tamanho de cada aumento é sorteado e aparece no botão.
  A cada nível o salário sobe 1 de ouro por dia.
- **Talentos**: cada nível também dá **1 ponto de talento**. Depois de distribuir os atributos, a Companhia
  mostra o quadro de talentos: marque um e clique *Aprender*. Alguns só liberam no nível 4 ou 6
  (aparecem trancados, com o nível). Passe o mouse num talento para ver o que ele faz.
- **Equipamento**: cada um usa uma **arma**, uma **armadura**, um **elmo** e, se a arma for de uma mão,
  um **escudo**. A armadura das peças se soma e é descontada de cada golpe recebido, mas o **peso**
  (armadura, elmo e escudo) diminui a Iniciativa.
- **Escudo**: soma à Defesa e à Def. à distância e libera a **Parede de escudos** na batalha.
  Armas de **duas mãos** (lança de guerra, machado de guerra, espadão e arcos) não deixam usar escudo:
  empunhar uma manda o escudo para a bagagem.
- **Bagagem**: o que ninguém está usando. Na Companhia, *Equipar* troca a peça (a antiga volta para a bagagem)
  e *Tirar* guarda a armadura, o elmo ou o escudo.
- **Saque**: além do ouro, os inimigos derrotados às vezes deixam armas, armaduras, elmos e escudos.
  Bandos médios e fortes às vezes aparecem com equipamento melhor (e deixam isso para trás).
- **Mercado**: o estoque muda a cada 3 dias. Ele compra o que você vender pela metade do preço.

| Arma | Dano | PA | Alcance | Mãos | Preço |
|---|---|---|---|---|---|
| Espada / Espada larga | 10-16 / 13-20 | 4 | 1 | uma | 80 / 300 |
| Espadão | 17-25 | 6 | 1 | duas | 360 |
| Lança / Lança de guerra | 8-13 / 11-17 | 5 | 1-2 | uma / duas | 60 / 260 |
| Machado / Machado de guerra | 12-18 / 16-24 | 5 / 6 | 1 | uma / duas | 70 / 280 |
| Arco / Arco longo | 8-13 / 10-16 | 5 | 2-6 / 2-7 | duas | 70 / 280 |

O **machado de guerra racha escudos**: contra ele, o escudo (e a parede de escudos) do alvo não conta.

| Armadura, elmo ou escudo | Armadura | Defesa / à distância | Peso | Preço |
|---|---|---|---|---|
| Gibão acolchoado | 1 | — | 0 | 40 |
| Couraça de couro | 2 | — | 3 | 100 |
| Cota de malha | 3 | — | 6 | 230 |
| Peitoral de placas | 5 | — | 12 | 480 |
| Capuz | 0 | — | 0 | 10 |
| Elmo de ferro | 1 | — | 1 | 80 |
| Elmo fechado | 2 | — | 3 | 220 |
| Escudo de madeira | — | +10 / +10 | 4 | 60 |
| Escudo reforçado | — | +15 / +20 | 7 | 250 |

| Talento | Nível | Efeito |
|---|---|---|
| Robusto | 2 | +10 de Vida máxima |
| Aprendiz | 2 | +20% de XP |
| Costas largas | 2 | O peso do equipamento tira só metade da Iniciativa |
| Pés ligeiros | 2 | Ataques livres contra ele acertam 25% menos |
| Escudeiro | 2 | Escudo defende 50% mais; Parede de escudos custa 2 PA a menos |
| Tiro por cima | 2 | Gente no caminho não atrapalha as flechas dele |
| Destemido | 4 | +10 de Determinação; nunca foge (no máximo fica abalado) |
| Sentinela | 4 | Os ataques livres dele acertam 15% mais |
| Olho de águia | 4 | Arcos alcançam 1 casa a mais e perdem só metade da precisão com a distância |
| Força bruta | 6 | Armas de duas mãos de corpo a corpo custam 1 PA a menos |
| Executor | 6 | +30% de dano contra quem tem menos da metade da vida |
| Grito de guerra | 6 | Habilidade (5 PA, uma vez por batalha): ele e os aliados a até 3 casas melhoram um passo na moral |

### Raças

A classe é o ofício (espadachim, lanceiro ou arqueiro) e a raça vem por cima dela: *Espadachim anão*,
*Arqueiro elfo*, *Lanceiro centauro*... A raça mexe nos atributos, no preço (o salário é sempre 10% do preço),
no visual e dá um **traço**. Passe o mouse no traço (taverna e ficha da batalha) para ler o que ele faz.

| Raça | Na taverna | Preço | Atributos | Traço |
|---|---|---|---|---|
| Humanos | comuns | x1 | - | **Versátil**: +10% de XP |
| Anões | incomuns | x1,3 | Vida +6, Determinação +15, Iniciativa -15 | **Couro grosso**: +1 de armadura natural |
| Elfos | raros | x1,6 | Pontaria +10, Iniciativa +10, Vida -4 | **Filho do bosque**: árvores não bloqueiam os ataques à distância dele |
| Centauros | raros | x1,7 | Vida +10, Defesa -5, Iniciativa +5 | **Galope**: as 2 primeiras casas de cada turno não gastam PA |
| Alados | raros | x1,7 | Iniciativa +10, Vida -4, Def. à distância -10 | **Voo** |

- **Voo** (alados): passa por cima de pedras, árvores e outras pessoas, mas não pode parar em cima delas.
  Sair de perto de um inimigo ainda dá ataque livre; se ele acertar lá no alto, o alado pousa na próxima casa livre
  do caminho. Só voa com armadura leve (gibão, couro ou nenhuma): alados que seriam de cota já vêm de couro.
  Com armadura mais pesada, anda a pé (a ficha avisa).
- **Galope** (centauros): a dica de movimento mostra quantas casas saem de graça. Centauros ocupam 1 casa, como todo mundo.
- **Povo das cidades**: além dos humanos, cada cidade tem uma raça mais comum, que aparece **4 vezes mais** na taverna.
  Depende do terreno em volta: montanhas puxam anões, florestas puxam elfos, colinas puxam alados e campo aberto
  puxa centauros. Cada raça é o povo de pelo menos uma cidade. A janela da cidade mostra o povo dela.
- A companhia inicial é humana; os saqueadores também.

### Salvar e carregar

- **`Esc`** no mapa abre o menu: salve em um dos **3 espaços manuais** ou carregue qualquer save.
- O **salvamento automático** acontece sozinho a cada novo dia, ao entrar numa cidade,
  antes e depois de cada batalha, ao voltar ao menu e ao fechar o jogo.
  *Continuar*, no menu principal, carrega o save mais recente.
- Não dá para salvar no meio de uma batalha. Se o jogo fechar durante uma luta,
  você volta para logo antes dela.
- Se a companhia for aniquilada, o automático continua sendo o de antes da última batalha.
- Os arquivos ficam em `%APPDATA%\Godot\app_userdata\Lâminas de Aluguel\saves\` (JSON, dá para abrir no Bloco de Notas).
- Saves de versões antigas continuam abrindo: quem é de classe com escudo ganha o seu, cada nível
  já subido vira um ponto de talento para escolher, todo mundo vira humano e cada cidade ganha o seu povo.

### Batalha

| Ação | Como |
|---|---|
| Andar | Clique numa casa azul |
| Atacar | Clique num inimigo marcado em vermelho |
| Ver chance de acerto / dano | Passe o mouse sobre o inimigo |
| Esperar (passar a vez para o fim da rodada) | `W` ou botão *Esperar* |
| Encerrar turno | `Espaço` ou botão *Encerrar turno* |
| Habilidades (Parede de escudos, Grito de guerra) | `1`, `2` ou os botões à esquerda, embaixo |
| Recuar da batalha | Botão *Recuar* (pede confirmação; `Esc` cancela) |

- Em cada rodada, todos agem uma vez, na ordem de **Iniciativa** (já descontado o peso do equipamento).
- No seu turno, cada combatente tem **9 PA**. Andar custa **2 PA por casa** (centauros andam 2 de graça; alados voam);
  atacar custa o valor da arma.
- **Chance de acerto** = Ataque − Defesa do alvo (com o escudo) + bônus da arma. Cada aliado colado no alvo dá **+10%** (cerco).
- **Arcos** perdem 5% por casa a partir de 4 casas de distância.
- **Dano** = dano da arma − Armadura do alvo (armadura + elmo; mínimo 1).
- **Lanças** alcançam 2 casas: dá para atacar por trás de um aliado.
- O campo de batalha depende de onde a luta acontece: **floresta** tem muitas árvores, **colinas** muitas pedras.

#### Zona de controle

- Quem tem arma de corpo a corpo "prende" as casas coladas nele (borda **âmbar** nas casas azuis).
- **Sair** de uma dessas casas dá a esse inimigo um **ataque livre** (sem gastar PA dele). Se acertar,
  o movimento é interrompido ali (você só paga os passos que deu).
- Passe o mouse numa casa azul: a dica avisa quem ataca e com que chance, e o passo arriscado aparece em laranja.
  O caminho sugerido já desvia das zonas de controle quando dá.
- Arcos e quem está fugindo não prendem ninguém. A IA também evita (ou pesa) esse risco.

#### Linha de visão

- **Árvores e pedras** bloqueiam flechas e o golpe da lança a 2 casas (raspar o canto de uma casa não conta).
  Para os **elfos**, só as pedras bloqueiam.
- Cada combatente (de qualquer lado) no meio do caminho da flecha tira **10%** da chance de acerto.

#### Moral

- Cada combatente tem **Determinação**. Em certos momentos ele faz um teste de moral
  (passa se 1d100 ≤ Determinação + bônus):
  ficar com **menos da metade da vida** depois de um golpe (+30), um **aliado cair** a até 3 casas (+30)
  ou o **chefe** do bando cair (+10, o bando inteiro testa).
- Ajustes: +5 por aliado colado, −5 por inimigo colado, ±5 por combatente a mais ou a menos que o outro lado (até ±20).
- Falhou: **Firme → Abalado** (−10% para acertar e mais fácil de ser acertado: +5%) **→ Fugindo**
  (não ataca, não prende ninguém, +20% para ser acertado e corre para a própria borda do mapa).
  Quem foge e começa o turno na borda **escapa** da batalha (vivo). Seus homens em fuga não obedecem.
- No começo do turno, quem está abalado ou fugindo (sem inimigo colado) pode se recompor;
  ver um inimigo cair por perto também devolve a coragem a quem estava abalado.
- Ícones sobre a barra de vida: **!** amarelo = abalado; **bandeira branca** = fugindo.
- Se **todos os inimigos** que restam estão fugindo, é vitória. Se todos os seus estão fugindo, a companhia **debanda** (conta como recuo).

#### Habilidades

- **Parede de escudos** (quem tem escudo; 4 PA, 2 com *Escudeiro*): **+15%** de Defesa e de Def. à distância
  até o próximo turno dele. Aparece um escudinho azul ao lado da barra de vida. Quem foge larga a parede,
  e o machado de guerra a ignora.
- **Grito de guerra** (talento; 5 PA, uma vez por batalha): ele e os aliados a até 3 casas melhoram um passo
  na moral (fugindo → abalado → firme). O **chefe dos saqueadores** já sabe gritar.
- A IA ergue a parede quando sobra PA e há inimigo a até 4 casas, e grita quando vários aliados por perto vacilam.

#### Recuar, ferimentos e morte

- **Recuar**: cada inimigo colado nos seus homens ganha um ataque livre e a batalha acaba. Sem saque e sem o XP da vitória
  (o XP do dano e dos abates fica). O bando continua no mapa só com quem sobrou, e você ganha meio dia de trégua para se afastar.
- Quem **cai** pode ter sobrevivido: **50%** de chance numa vitória, **25%** num recuo, nenhuma numa derrota total.
  O sobrevivente volta com 1 de vida e um **ferimento**:

| Ferimento | Efeito | Dias para sarar |
|---|---|---|
| Costelas quebradas | −8 de Vida máxima | 5-8 |
| Braço ferido | −10 de Ataque | 4-7 |
| Perna ferida | −15 de Iniciativa | 4-7 |
| Concussão | −8 de Defesa | 3-6 |
| Olho inchado | −10 de Pontaria | 3-6 |

- Ferimentos saram com o tempo; **acampar** ou dormir na **estalagem** conta em dobro.
  Aparecem em vermelho na Companhia, no painel do mapa e na ficha da batalha.

## Estrutura

```
project.godot                 configurações (cena inicial: menu principal; autoload Game)
scenes/main_menu.tscn         menu principal
scenes/world_map.tscn         mapa-mundo
scenes/battle.tscn            batalha
scripts/
  autoload/game.gd            estado da campanha: companhia, ouro, tempo, contratos, troca de cenas, salvar/carregar
  data/game_data.gd           armas, armaduras, escudos, classes, XP, talentos, moral, ferimentos, preços, nomes  ← balanceamento fica aqui
  data/combatant.gd           ficha de um combatente (atributos, equipamento e escudo, XP, níveis e talentos, ferimentos, salário)
  data/save_system.gd         arquivos de save (espaços, leitura/gravação segura, versão)
  world/world_state.gd        geração do mapa-mundo, caminhos e viagem
  world/world_map.gd          cena do mapa: câmera, tempo, cliques, encontros
  world/enemy_party.gd        bandos inimigos (vagar, perseguir)
  world/town.gd               cidades (recrutas, mercado e contratos)
  world/map_token.gd          peões do mapa
  battle/battle.gd            turnos, ações e regras (acerto, dano, zona de controle, moral, habilidades, recuo)
  battle/battle_grid.gd       grid, terreno, caminhos (desviando de zona de controle), linha de visão, destaques
  battle/battle_unit.gd       visual e animações de cada combatente (inclusive os ícones de moral e de parede)
  battle/battle_ai.gd         IA dos combates (inclusive a fuga e as habilidades)
  art/pixel_art.gd            sprites desenhados em código (provisórios) e a arte pronta de assets/units
  ui/ui_style.gd              estilo compartilhado da interface
  ui/main_menu.gd             menu principal
  ui/save_slots_list.gd       lista de espaços de save (menu principal e menu de pausa)
  ui/world_hud.gd             interface do mapa-mundo (inclui o menu de pausa)
  ui/company_screen.gd        tela da companhia (equipamento, bagagem, subir de nível, talentos)
  ui/market_view.gd           mercado das cidades
  ui/battle_hud.gd            interface da batalha
assets/units/                 arte pronta dos bonecos (PNG por raça e ofício)
art_source/                   imagens originais das IAs (o Godot ignora esta pasta)
tools/sprite_converter.gd     converte uma imagem "estilo pixel art" de IA num sprite de verdade
tests/save_roundtrip.tscn     teste automático de salvar e carregar
tests/progression_test.tscn   teste automático de XP, níveis, equipamento, mercado, raças na taverna e tela da companhia
tests/combat_test.tscn        teste automático de linha de visão, zona de controle, moral, ferimentos, escudos, talentos,
                              raças (voo, galope, couro grosso, filho do bosque) e recuo
```

Para criar uma arma ou armadura nova, basta uma entrada em `GameData.WEAPONS` ou `GameData.ARMORS`
(e, se quiser um visual próprio, um desenho em `PixelArt.WEAPON_SPRITES` / `BODY_ARMOR_SPRITES` / `SHIELD_SPRITES`).
Arma com `"two_handed": true` é de duas mãos; com `"ignores_shield": true`, racha escudos.
Um talento novo é uma entrada em `GameData.TALENTS` mais o efeito na regra (procure por `has_talent`).

### Arte pronta (teste com IA)

Um boneco pode trocar o desenho em código por um PNG: `assets/units/<raça>_<ofício>.png`
(virado para a direita, com a roupa do time em azul; nos inimigos o azul vira vermelho),
mais uma linha em `PixelArt.UNIT_ART` com a escala na tela. Por enquanto só o espadachim anão
tem arte pronta (feita no Pixel Engine, 32x33, escala 2), e ela ainda não muda com o equipamento.
A versão do Gemini (48x53, escala 1) e as outras tentativas do Pixel Engine, com as animações
e as folhas de comparação, ficam guardadas em `art_source/` e `art_source/pixel_engine/`.

Se existir também `assets/units/<raça>_<ofício>_idle.png`, com os quadros lado a lado e cada um do
tamanho do boneco parado, o boneco respira na batalha (um quadro a cada 0,18 s; os retratos continuam
parados). O espadachim anão tem 8 quadros, feitos com o `animate_sprite` do Pixel Engine; o boneco
parado é o 1º quadro, para os dois casarem.

O Pixel Engine (modelo `pe_image_v1`) já entrega pixel de verdade, no tamanho pedido e sem fundo:
o PNG vai direto para `assets/units/`, sem passar pelo conversor.

Para converter uma imagem de outra IA (fundo magenta chapado), guarde o original em `art_source/` e rode:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sprite_converter.gd -- ENTRADA SAIDA.png
```

O conversor descobre sozinho o tamanho do "pixel" da IA, tira o fundo, reduz a paleta (24 cores;
um 3º argumento muda isso) e acerta o contorno.

Cada parte da campanha sabe se converter para o save com `to_dict()` / `from_dict()`
(combatente, cidade, bando, mundo). Ao criar um atributo novo, inclua-o ali
(no combatente, basta pôr o nome em `SAVE_FIELDS`).

## Opções de teste

Rode com argumentos depois de `--`, por exemplo:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --path . -- --auto-travel --autoplay --speed=8 --quit-after=120 --seed=7
```

- `--auto-travel`: no mapa, a companhia caça sozinha o bando mais próximo
- `--autoplay`: a IA controla a sua companhia nas batalhas
- `--seed=N`: repete sempre o mesmo mapa e os mesmos combatentes
- `--speed=N`: acelera o jogo
- `--open-town`: abre a primeira cidade ao iniciar
- `--quit-after=S`: fecha depois de S segundos e imprime um resumo
- `--quit-on-end`: (batalha avulsa) fecha ao fim da batalha
- `--screenshot=ARQUIVO.png --screenshot-delay=S`: salva uma captura de tela e fecha
- `--new-game`: pula o menu principal e começa uma campanha nova
- `--load=ESPAÇO`: pula o menu e carrega um save (`autosave`, `slot_1`, `slot_2`, `slot_3`)
- `--save-dir=PASTA`: usa outra pasta de saves (com `--auto-travel` o padrão já é `user://saves_teste`, para o robô não sobrescrever os seus saves)
- `--open-menu=pausa|salvar|carregar|companhia`: abre essa janela ao iniciar (útil com `--screenshot`);
  `--open-town --open-menu=mercado` abre o mercado da primeira cidade
- `--retreat-round=N`: (com `--autoplay`) a companhia recua na rodada N de cada batalha
- `--battle-log`: imprime no console o registro de combate
- `--autoplay-rounds=N`: a IA joga pela companhia só nas N primeiras rodadas (para fotografar o meio de uma luta)
- `--mouse=X,Y`: na batalha, finge que o mouse está nesse ponto da tela (para fotografar as dicas)
- `--open-menu=recuar`: (batalha) abre a janela de recuo no seu primeiro turno

Para rodar só a batalha avulsa pela linha de comando: `... --path . res://scenes/battle.tscn -- --autoplay`.

Testes automáticos (usam uma pasta separada, não mexem nos seus saves):

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/save_roundtrip.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/progression_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/combat_test.tscn
```

Devem terminar com `TESTE SALVAR/CARREGAR: PASSOU`, `TESTE PROGRESSAO: PASSOU` e `TESTE COMBATE: PASSOU`.
Com `-- --vitrine`, o teste de progressão deixa no espaço 3 de `saves_teste` uma campanha de exemplo
(níveis e talentos para distribuir, escudo reforçado, um ferido, bagagem cheia) para capturas: `... -- --save-dir=user://saves_teste --load=slot_3 --open-menu=companhia`.

## Ambientação

Um misto de *low fantasy* e *mid fantasy*, com pitadas de *high fantasy*. Monstros, outras raças e magia existem,
mas a magia é poderosa e relativamente rara. Por isso, recrutas com o dom mágico são raros e bem mais caros.

- **Raças jogáveis**: humanos (a maioria), anões, elfos, centauros, alados (homens-pássaro) e fadas
  (minúsculas, de 30 a 40 cm, todas mágicas). Mais raças incomuns virão de um brainstorm futuro.
- **Facções inimigas**: orcs, goblins e mortos-vivos.
- **Feras**: lobos e aranhas gigantes.
- **Magia**: começa com o básico, limitada por cargas ou por PM, e alguns feitiços exigem tempo de conjuração.
  Depois vêm outras escolas, como a magia de sangue e a magia selvagem (que pode sair do controle).

## Próximos passos

O marco 7 (raças jogáveis) já está feito: ver *Raças*, acima.

### Marco 8: Facções e monstros (o próximo)

- **Facções**: orcs, goblins e mortos-vivos, cada uma com seus bandos, chefe e jeito de lutar
  (mortos-vivos não sentem medo nem fogem).
- **Feras**: lobos (matilhas rápidas que cercam) e aranhas gigantes (emboscada e veneno). O veneno
  traz os efeitos que duram alguns turnos.
- **Mapa**: regiões onde cada facção ou fera aparece, e contratos de caça.

### Marco 9: Magia e fadas

- **Sistema de magia**: limite por cargas ou por PM (a decidir) e tempo de conjuração em alguns feitiços.
- **Magos**: o mago recrutável é raro e caro. Entre os mortos-vivos aparece um necromante.
- **Fadas**: minúsculas e mágicas por natureza. A magia delas é de apoio (bênçãos, maldições e cura), e elas
  usam equipamento próprio (varinhas e cajados de fada). Voam e podem pousar no ombro de um aliado,
  dividindo a casa com ele: ali nenhum inimigo as alcança corpo a corpo, e o aliado ganha +10 para acertar.

### Depois

- **Mundo**: contratos de escolta e de defesa de vilas, comida, eventos com escolhas.
- **Combate, parte 2**: altura do terreno, ataques especiais por arma (golpe largo do machado, empurrão do escudo,
  tiro mirado), posicionamento antes da luta.
- **Progressão, parte 3**: mais talentos e uma árvore por papel (linha de frente, atirador, líder), traços de
  personalidade nos recrutas.
- **Raças novas**: brainstorm de mais raças incomuns, fora do padrão.
- **Arte e som definitivos** (a arte atual é provisória e fácil de trocar).
- **Opções**: volume, tela cheia, modo "homem de ferro" (um save só, sem voltar atrás).
