# Relatorio -- Duas fases que se ligam

Jogos Digitais II - Endrik Perin
Projeto Godot 4.7.2 - viewport 640x360 - tiles de 16 px

> Falta so o link do video, no fim do arquivo.

---

## 1. As duas fases

**Fase 1 -- Campo aberto (Grassland).**
130 tiles de largura (2080 px, 3,25 telas). O jogador sai da beira da agua, atravessa
tres blocos de chao separados por pocas, sobe a escada de plataformas ate a montanha,
passa por dentro dela e segue por um planalto ate a casa, que marca o fim.
Escolhi campo aberto para a primeira porque ela e a fase que ensina: tudo que o jogo
vai cobrar depois -- medir um vao, subir por plataforma, desconfiar de uma parede --
aparece aqui uma vez cada, em terreno limpo e sem pressa.
Decisao de desenho: o percurso e horizontal e recortado em blocos separados por
vaos, porque o personagem nao tem pulo duplo nem altura variavel -- todo pulo tem
exatamente 45,9 px de altura e 122 px de alcance. Com o pulo fixo, o vao vira a
unica ferramenta de ritmo que sobra.

**Fase 2 -- Floresta de outono (Autumn Forest).**
130 tiles de largura e 44 de altura. O jogador corre para a direita por um terreno de
degraus de 2 tiles ate encontrar um paredao. A unica passagem e uma fresta de duas
linhas ao nivel do chao, que da num poco de 592 px de altura. A saida fica la em cima,
e leva de volta ao comeco da fase 1 -- o percurso fecha em circulo, como se o jogo
tivesse recomecado.
Escolhi floresta de outono pelo contraste: sai do azul e do verde e entra no laranja e
no vinho, e da para perceber que trocou de lugar antes mesmo de andar. E e a fase que
cobra, porque o poco do fim pede o pulo bem medido dezoito vezes seguidas.
Decisao de desenho: e a fase que sobe. As plataformas ficam a no maximo 2 tiles
uma da outra, porque 3 tiles nao e dificil, e impossivel -- o pulo alcanca
2,87 tiles e falta literalmente 2 px para o terceiro.

A troca de tileset nao foi so de paleta, e isso decidiu qual fase sobe. As placas de
fundo da Grassland sao ceu, nuvens e uma linha de colinas: um horizonte. As da Autumn
sao quatro fileiras de arvore e uma copa, empilhadas em altura. Um cenario que tem
camadas *em altura* e o que da para ler quando a camera sobe -- por isso a subida
ficou na fase 2.

---

## 2. O parallax

Nenhuma camada de fundo usa as placas do pacote como estao. Cada uma e uma imagem
gerada para aquela fase, com o tamanho tirado da propria fase.

O motivo e de proporcao. As placas do pacote tem 288x208 px. O cenario da fase 1 tem
2080x464 px e o da fase 2 tem 2080x800. Repetir uma figura de 288 px ao longo de
2080 px poe a repeticao a vista, e na vertical a figura simplesmente acabava: em certas
alturas de camera sobrava vazio atras do cenario.

Cada camada agora tem exatamente o tamanho da janela que a camera consegue revelar
*naquela camada*:

```
largura = (limite_direito  - 640) * motion_scale.x + 640
altura  = (limite_inferior - 360) * motion_scale.y + 360
```

Os limites sao os mesmos que `nivel.gd` calcula em execucao, a partir do
`get_used_rect()` do terreno. Duas consequencias: o fundo fica proporcional a fase por
construcao -- camada lenta gera imagem pequena, camada rapida gera imagem grande -- e
nao existe posicao de camera capaz de revelar um pedaco nao pintado.

O `ColorRect` da segunda versao continua no projeto, num `CanvasLayer` de camada -101,
com a cor da placa de fundo do pacote. Depois do redimensionamento ele e redundante --
as camadas ja cobrem tudo -- mas custa um no e garante que um erro de conta futuro
apareca como ceu, e nao como o cinza do vazio.

**Fase 1** -- cenario de 2080x464 px

| Camada | motion_scale | Imagem gerada |
|---|---|---|
| Ceu | (0.05, 0.05) | 712x366 px |
| NuvensAltas | (0.14, 0.12) | 842x374 px |
| MontanhasBrancas | (0.3, 0.24) | 1072x456 px |
| Colinas | (0.52, 0.42) | 1390x464 px |
| MatoDaFrente | (0.8, 0.64) | 1792x474 px |

**Fase 2** -- cenario de 2080x800 px

| Camada | motion_scale | Imagem gerada |
|---|---|---|
| Ceu | (0.05, 0.1) | 712x404 px |
| FlorestaLonge | (0.14, 0.24) | 842x516 px |
| FileiraDeFundo2 | (0.28, 0.4) | 1044x536 px |
| FileiraDeFundo1 | (0.46, 0.56) | 1304x608 px |
| Arvores | (0.66, 0.74) | 1592x686 px |
| FolhasNoChao | (0.86, 0.88) | 1880x748 px |
| CopaDasArvores | (0.94, 0.92) | 1994x766 px |

**Sala do tesouro** -- cenario de 720x384 px

| Camada | motion_scale | Imagem gerada |
|---|---|---|
| ParedeDaCaverna | (0.3, 0.3) | 664x368 px |

A regra basica esta respeitada: quanto mais distante, menor o `motion_scale`, e nenhuma
camada usa 1.0 -- em 1.0 ela deixa de ser fundo e passa a ser cenario. O valor de y e
maior que o de x em todas elas, porque o percurso horizontal tem tres telas de largura
e a subida da fase 2 tem 592 px, um sexto disso; com o mesmo numero nos dois eixos o
fundo mal se mexia enquanto o jogador subia.

Como cada imagem e montada: a faixa correspondente da placa do pacote e repetida ao
longo da largura, espelhando na horizontal a cada repeticao para a emenda nao virar um
padrao, e a ultima linha opaca e escorrida 64 px para baixo, para que uma depressao no
terreno nunca mostre fundo chapado por baixo da camada. A altura em que cada faixa e
colocada nao e escolhida: e a mesma que ela ocupava dentro da placa de 208 px do
pacote, entao nuvem continua no alto e colina continua no rodape.

### O que mudou da primeira tentativa para esta

Foram tres versoes.

**A primeira** empilhava as cinco placas na mesma posicao, cada uma com um `Sprite2D`
em `(0, -60)`, e usava `5 - Sky_color` como camada de parallax do ceu. Ficou chapado, e
em algumas alturas de camera sobrava vazio no topo da tela.

**A segunda** veio de medir as placas em vez de olhar so o resultado. Elas nao sao
imagens de tela cheia: cada uma pinta so uma faixa da figura de 208 px --
`3 - Cloud_cover_1` nas linhas 26 a 100, `2 - Hills` nas linhas 139 a 207,
`1 - Foreground_scenery` nas 152 a 207. Foram desenhadas para empilhar com o rodape
alinhado no horizonte. Empilhadas na mesma coordenada, nao formavam paisagem nenhuma.
Nessa versao cada placa passou a ser posicionada pela altura do horizonte, a placa de
ceu virou um `ColorRect` de cor unica (ela e chapada, entao como camada de parallax so
podia deslizar e deixar buraco), e a repeticao horizontal ficou por conta de
`motion_mirroring`.

**A terceira** e a atual, e resolve o que a segunda ainda nao resolvia: a figura
continuava tendo 288x208 px, sem relacao nenhuma com o tamanho da fase, e o
`motion_mirroring` so repete na horizontal. Gerando a imagem no tamanho da janela
alcancavel, o problema deixa de existir em vez de ser contornado.

No caminho da terceira versao eu errei uma vez de um jeito util: ao recortar as faixas,
joguei o rodape de todas no horizonte, perdendo a altura que cada uma tinha dentro da
placa. As nuvens, que ficam 214 px acima do horizonte, foram parar nele -- e sumiram
atras do terreno. O fim da fase 1, que e um planalto alto, ficou com o ceu
completamente vazio. Foi o que me fez perceber que a posicao vertical dentro da placa
tambem e informacao, e nao sobra.

Na fase 2 nenhuma camada e repetida na vertical, e isso e escolha. Conforme o jogador
sobe o poco, as fileiras de arvore escorregam para baixo e saem de cena, e no alto
sobra o ceu claro com o paredao de troncos ao fundo. E o comportamento certo: quem
subiu 592 px esta acima da copa da floresta, e o fundo tem que dizer isso.

---

## 3. A area secreta

Fica na fase 1, dentro da montanha.

O macico e atravessado por duas galerias horizontais. A de baixo, ao nivel do chao, e
o **caminho principal**: e por ela que se passa para o outro lado e se chega a casa.
A de cima, quatro tiles acima, e a secreta -- um corredor que termina num nicho, e
nao tem abertura nenhuma na face da montanha: as duas pontas sao rocha.

**A pista** esta na face direita da montanha: um nicho aberto na rocha com um
engradado dentro, visivel de quem esta no chao logo abaixo.

O nicho nao pode ser usado como entrada, e nao por pouco. Para entrar por ali o
personagem teria de ficar em pe sobre o tile (42,-4), o que exige um salto de 48 px a
partir da plataforma mais alta daquele lado -- o pulo alcanca 45,9 -- e, mesmo se
alcancasse, o corpo ocuparia (42,-6), que e rocha solida. O jogador ve o premio e nao
chega nele.

**A entrada** nao esta em face nenhuma da montanha: e um poco vertical dentro do
proprio tunel principal. Andando pelo tunel, quatro tiles do teto sao falsos, e pular
ali atravessa o teto e sobe por duas plataformas de uma via ate o corredor de cima.
Nada disso aparece na tela -- o poco inteiro esta atras do terreno falso.

O que aparece e a segunda pista, dessa vez apontando a entrada e nao o premio: nesses
quatro tiles o teto e pintado com a peca `(4,8)` do atlas, uma variante de terra com
marca diferente do preenchimento usado no resto do macico. E o "detalhe que destoa" do
enunciado -- mesma paleta, padrao trocado.

O primeiro degrau da subida so existe por causa de um detalhe do formato da plataforma
de uma via: o poligono dela nao ocupa o tile inteiro, comeca 4,5 px abaixo do topo.
Isso faz o teto do tunel, que esta tres tiles acima do piso, virar 2,72 tiles efetivos
-- e o pulo alcanca 2,87. A folga e de 2,4 px. Parece frágil, mas o pulo e
deterministico (`JUMP_VELOCITY` e gravidade fixos) e perto do apice a velocidade e de
0,3 px por quadro, entao a folga e oito vezes maior que a resolucao da simulacao. Foi
verificado com um teste que joga sozinho, e nao no papel.

A escada alta de plataformas, que antes levava a entrada, continua subivel e agora nao
leva a lugar nenhum. Virou pista falsa: sobe-se ate o alto do vale e encontra-se
parede.

Por que separadas: se a entrada fosse a propria pista, nao haveria procura -- o
jogador andaria ate o brilho e entraria. Separando as duas, a pista serve so para
dizer *que existe alguma coisa ali*, e achar *por onde* vira o desafio. E a galeria de
cima precisa ser um beco sem saida, senao ela vira um segundo caminho e deixa de ser
esconderijo para virar atalho.

**Dentro** o corredor leva ate o engradado, e encostar nele abre a sala do tesouro --
o terceiro destino, so alcancavel por aqui.

A saida da sala do tesouro nao devolve o jogador para dentro da galeria, e sim para o
chao do outro lado da montanha. Isso e escolha, nao acaso: a galeria e um beco sem
saida, entao devolver o jogador la dentro faria o proximo passo obvio -- andar para a
direita -- reencontrar o engradado e reabrir a sala do tesouro, sem fim. Saindo do
outro lado, o desvio secreto tem comeco, meio e fim, e o jogador volta ao percurso
adiante de onde entrou.

A implementacao usa um `TileMapLayer` chamado `TerrenoFalso`, com
`collision_enabled = false` e `z_index = 2`. O jogador tem `z_index = 1`, entao a
parede falsa desenha por cima dele e o personagem some atras da rocha ao entrar, sem
que a rocha o impeca de passar.

A camada cobre 23 celulas em tres linhas, e a terceira linha nao e obvia. As duas
primeiras sao o vao da galeria. A terceira e o *piso* dela, e esta ali porque o sprite
do personagem tem 32 px enquanto a caixa de colisao tem 24: ele sobra 4 px abaixo do
corpo. Cobrindo so o vao, esses 4 px -- os pes -- continuavam aparecendo acima da
rocha, e o personagem nao sumia de verdade. Cobrir o piso tambem resolveu isso e, de
quebra, apagou a faixa de grama que atravessava a montanha na altura da galeria e
denunciava onde ela ficava.

---

## 4. A camera

Escolhi **camera filha do personagem**. Ela ja estava montada assim desde a A1, com
`position_smoothing` ligado, e nao houve motivo para trocar: com um unico jogador e
sem cutscene, nada precisa mudar o alvo da camera em tempo de execucao.

O que eu perderia com a outra forma: a camera como cena propria, que acha o jogador
pelo grupo, permite apontar para outra coisa depois -- seguir um chefe, enquadrar um
evento, ficar parada numa sala. Como a camera e filha do player, ela so existe onde o
player existe.

Os limites nao sao chutados. O script `cenas/nivel.gd`, na raiz de cada fase, le
`get_used_rect()` do `TileMapLayer` do terreno, converte de celulas para pixels usando
o `tile_size` e escreve o resultado nos quatro limites da camera. Se a fase crescer
mais dez tiles, o limite acompanha sem eu editar nada.

O jogo abre em tela cheia (`display/window/size/mode = 3`). O viewport interno
continua em 640x360 e o `stretch/mode = "viewport"` cuida da ampliacao: numa tela de
1920x1080 da exatamente 3x, sem borda preta -- 640x360 ja e 16:9 -- e sem borrar o
pixel art, porque a ampliacao e por numero inteiro. Como em tela cheia nao existe barra
de titulo, o autoload `Janela` liga duas teclas: `Esc` encerra e `F11` alterna entre
tela cheia e janela.

A imagem estavel veio de tres ajustes no projeto:
`window/stretch/mode = "viewport"`, `2d/snap/snap_2d_transforms_to_pixel` e
`2d/snap/snap_2d_vertices_to_pixel`. Sem o snap, o smoothing da camera para em
posicoes fracionarias e a grade de tiles cintila enquanto o personagem anda.

---

## 5. A transicao

O colisor e uma cena so, `cenas/fim_de_fase.tscn`: um `Area2D` com um
`CollisionShape2D` e o script `fim_de_fase.gd`. Ela aparece quatro vezes no projeto --
fim da fase 1, passagem secreta, fim da fase 2, saida da sala do tesouro -- e o que
muda de uma para a outra sao apenas dois campos do inspetor. Nao ha nome de cena
escrito dentro do script.

O `destino` e um caminho de arquivo (`@export_file("*.tscn")`) e nao um `PackedScene`.
Se fosse `PackedScene`, a fase 1 guardaria a fase 2 embutida e a fase 2 guardaria a
fase 1: cada uma tentaria carregar a outra na abertura, em ciclo. Guardando so o
caminho, a cena de destino so e lida na hora da troca.

O segundo campo e o `ponto_de_chegada`, e existe porque `change_scene_to_file` nao
tem como saber de onde o jogador veio -- ele sempre nasce na posicao do no `Player`
salvo no arquivo da fase, que e o inicio dela. Cada fase tem um no
`PontosDeChegada` com `Marker2D` nomeados, o colisor diz o nome do marcador que quer,
e um autoload `Transicao` carrega esse nome de uma cena para a outra. Na abertura,
`nivel.gd` le o nome, acha o marcador e move o jogador antes de acertar a camera --
nessa ordem, senao a camera desliza da posicao antiga ate a nova na frente do jogador.

Ligacoes:

| Colisor | Destino | Ponto de chegada |
|---|---|---|
| Fase 1, na casa | fase 2 | `Inicio` |
| Fase 1, no engradado | sala do tesouro | `Inicio` |
| Fase 2, no alto do poco | fase 1 | `Inicio`, o comeco do jogo |
| Sala do tesouro, na saida | fase 1 | `DaCaverna`, no chao a direita da montanha |

Camadas de fisica, nomeadas em Configuracoes do Projeto:

| Bit | Nome | Quem esta nela | Quem ela enxerga |
|---|---|---|---|
| 1 | `terreno` | TileSet das duas fases | ninguem |
| 2 | `jogador` | `Player` | `terreno` |
| 3 | `transicao` | `FimDeFase` | `jogador` |

O colisor de fim de fase tem `collision_layer = 4` (bit 3) e `collision_mask = 2`
(bit 2). Ele so enxerga o jogador -- o terreno pode encostar na area a vontade que
nada acontece.

### Por que a troca nao pode ser chamada direto na deteccao

`body_entered` nao e um aviso que chega depois; ele e emitido **durante** o passo de
fisica, enquanto o servidor de fisica ainda esta percorrendo a lista de corpos daquele
quadro. Trocar de cena ali significa mandar a engine liberar a arvore inteira --
jogador, terreno, o proprio colisor que acabou de disparar -- no meio dessa varredura.
O servidor continua o passo lendo objetos que deixaram de existir, e o resultado vai
de erro vermelho no painel a travamento.

Por isso o script marca a troca com `call_deferred`: a chamada fica na fila e so
executa quando o quadro termina, com a fisica ja encerrada e a arvore livre para ser
trocada. O `set_deferred("monitoring", false)` na linha anterior existe pelo mesmo
motivo em menor escala -- impede que o colisor dispare uma segunda vez nos quadros
entre o toque e a troca.

---

## 6. O que travou

Foram quatro episodios que valem contar. Os tres primeiros sao defeitos; o quarto e uma
discordancia entre duas formas de verificar a mesma coisa, e foi o que mais me ensinou.

### Episodio 1 -- o chao que nao era chao

Aconteceu enquanto eu montava as camadas de fisica para a transicao. Precisava dizer
quem enxerga quem -- o colisor de fim de fase so pode reagir ao jogador, e nao ao
terreno encostando nele -- e para escrever isso fui conferir em que camada cada coisa
estava. No TileSet do terreno da fase 1 encontrei:

```
physics_layer_0/collision_layer = 0
```

Camada 0 quer dizer *nenhuma camada*. Um corpo em camada nenhuma nao e visto pela
mascara de ninguem.

**O que eu achei que era.** Meu primeiro pensamento foi que os poligonos de colisao
tinham sumido, ou que eu tinha apagado alguma coisa sem querer ao mexer no TileSet.
"Colisao nao funciona" para mim significava "faltou desenhar o contorno", porque
desenhar o contorno foi o trabalho que deu na A1 -- peca por peca, alinhando vertice.
Fui direto no editor de TileSet olhar se os poligonos ainda estavam la.

**O que era de verdade.** Estavam todos la, intactos. O que eu nao tinha entendido e
que *desenhar o poligono* e *escolher em que camada ele responde* sao duas
configuracoes separadas e independentes. O poligono diz qual e o formato; a camada diz
quem consegue enxergar aquele formato. Com a camada em 0, o formato existe e ninguem
enxerga.

E tem uma armadilha a mais: o overlay de depuracao (`Depurar -> Formas de colisao
visiveis`) desenha o poligono do mesmo jeito, esteja ele em que camada estiver. Ou
seja, o Print 3 da A1, onde o contorno aparece bonito em volta do terreno, nao prova
nada sobre a colisao funcionar. Prova so que o desenho existe.

**Como descobri, e o numero.** Nao me contentei com a leitura do arquivo e fui medir.
Reproduzi a configuracao antiga -- terreno de volta em `collision_layer = 0`, jogador
sem sobrescrever camada nenhuma -- e soltei o personagem no ponto de nascimento com um
script que le a posicao dele depois de quatro segundos:

```
apos 4 s: y = 7792   is_on_floor = false
```

Ele atravessa o chao e cai sem parar. Depois confirmei no proprio commit da A1
(`5aa8091`): esta escrito `physics_layer_0/collision_layer = 0` la, e o `player.tscn`
daquele commit nao sobrescreve camada nenhuma.

Isso contradiz a minha propria anotacao da A1, onde registrei que o cenario estava
jogavel. Nao sei explicar a diferenca com certeza -- o mais provavel e que eu tenha
jogado no editor antes de alguma alteracao e commitado depois, sem rodar de novo. Mas o
que esta versionado nao segura o personagem, e isso qualquer um que clone o
repositorio consegue verificar.

**O que ficou.** As camadas agora sao nomeadas em Configuracoes do Projeto, para que o
erro nao possa se repetir em silencio: um campo escrito `terreno` chama atencao quando
esta vazio; um campo escrito `0` nao chama.

### Episodio 2 -- 58 erros vermelhos que ja estavam la

O enunciado pede que o painel de saida nao tenha erro vermelho, entao passei a rodar as
fases pelo terminal, em modo headless, so para ler a saida limpa. Na primeira vez
apareceu isto, repetido dezenas de vezes:

```
ERROR: Cannot create tile. The tile is outside the texture
ERROR: The TileSetAtlasSource atlas has no tile at (16, 0)
ERROR: TileSetAtlasSource has no tile at (16, 0)
```

**O que eu achei que era.** Arquivo de arte faltando, ou caminho quebrado. A palavra
"texture" no meio da mensagem puxa para esse lado, e eu tinha acabado de copiar o
tileset da Autumn para dentro do projeto -- parecia obvio que eu tinha esquecido de
copiar algum PNG junto. Fui conferir a pasta `tilesets/`. Estava tudo la.

**O que era de verdade.** Nao faltava arquivo nenhum. Uma das fontes do TileSet do
fundo tinha ficado com `texture_region_size = Vector2i(18, 18)` numa imagem de 288x208.
Em regiao de 18 px, 288 da exatamente 16 colunas e 208 da 11 linhas e meia -- mas a
fonte listava 18 colunas e 13 linhas. As 58 pecas que caem fora da borda nao existem, e
cada uma solta tres erros na abertura da cena. Tres vezes 58 da 174, que era mais ou
menos a enxurrada que eu via passar.

**Como descobri.** Em vez de continuar lendo os erros um por um, resolvi comparar o
tamanho declarado com o tamanho real. Escrevi um script que abre cada PNG do projeto,
le o cabecalho IHDR -- os primeiros bytes do arquivo, onde ficam largura e altura --,
divide pela regiao declarada no `.tscn` e imprime quantas coordenadas de cada fonte caem
fora da grade. Das 15 fontes do projeto, exatamente uma acusou, e o numero que ela
acusou, 58, bateu com a contagem de erros. Isso fechou o caso sem margem para duvida.

**A escolha da correcao.** Havia dois caminhos: mudar a regiao para 16x16, que e o
tamanho certo, ou remover as 58 entradas invalidas. Mudar a regiao renumeraria todas as
pecas daquela fonte, e o ceu ja pintado com elas viraria lixo. Removi as entradas. A
licao aqui e menos sobre o bug e mais sobre isso: quando existe uma correcao "certa" e
uma correcao "que nao quebra o que ja esta pronto", vale medir o custo das duas antes
de escolher a primeira so por ser a certa.

### Episodio 3 -- sair da caverna e cair no comeco do jogo, duas vezes

Este e o mais util dos tres, porque a primeira correcao criou um segundo defeito.

**Primeira metade.** Jogando: entrei na area secreta, encostei no engradado, entrei na
sala do tesouro, sai dela -- e reapareci no inicio da fase 1, do outro lado do mapa.

O palpite foi imediato e razoavel: o colisor de saida esta com o destino errado, ou
falta um segundo colisor. Fui olhar. `destino = "res://cenas/fase1.tscn"`, exatamente o
que tinha que estar.

O defeito nao estava no colisor, estava no que `change_scene_to_file` faz. Ele
descarrega a cena atual e instancia o arquivo de destino do zero. O jogador que aparece
nao e o que estava jogando: e o no `Player` gravado dentro do `.tscn`, na posicao em
que foi salvo. Como a fase 1 foi salva com o jogador no inicio, *toda* entrada na fase
1 nasce no inicio, venha ela de onde vier. Nao havia bug para consertar -- faltava
informacao, porque a cena de destino nao tinha como saber de onde a troca veio.

Descobri comparando as duas transicoes que eu tinha. Ir da fase 1 para a fase 2
funcionava; sair da caverna nao. As duas usavam o mesmo script, a mesma chamada e o
mesmo tipo de colisor. A unica diferenca era que, na primeira, o inicio da fase de
destino *por acaso* era o lugar certo. Isso descartou o colisor e apontou para a
chamada.

A correcao foi o `ponto_de_chegada` descrito no item 5: cada fase tem marcadores
nomeados, o colisor diz qual quer, e um autoload leva esse nome de uma cena para a
outra. Depois disso escrevi um teste que percorre as quatro transicoes sozinho e mede a
distancia entre onde o jogador nasceu e onde deveria ter nascido. Passou nas quatro,
com erro de 0 a 2 px.

**Segunda metade, que e a parte boa.** Eu tinha passado a devolver o jogador para
dentro da galeria secreta, sete tiles a esquerda do engradado -- parecia obvio que ele
devia voltar de onde saiu. So que a galeria e um beco sem saida. Andar para a direita,
que e o proximo passo natural numa fase que corre para a direita, reencontrava o
engradado e reabria a sala do tesouro. Vai e volta sem fim, e a fase perdia a
progressao.

**O teste automatico nao pegou.** E o motivo e o que eu levo desta atividade: ele
conferia *se o jogador nasceu no ponto que eu pedi*, e o jogador nascia exatamente no
ponto que eu tinha pedido, com 2 px de erro. O defeito nao estava na transicao, estava
em qual ponto eu escolhi. Nenhuma verificacao de distancia acha esse tipo de erro,
porque ela mede se o programa fez o que eu mandei -- e o problema era o que eu mandei.

A correcao final foi mover o ponto de chegada para fora da montanha, no chao do outro
lado. O desvio secreto ganhou saida, e a fase voltou a ter progressao.

### Episodio 4 -- quando o desenho e a fisica discordam

Ao esconder melhor a entrada da area secreta, mudei-a para um poco vertical dentro do
tunel principal: pular no lugar certo atravessa o teto falso e sobe ate a galeria de
cima. Antes de construir, calculei se dava. Do piso do tunel ate o teto sao tres tiles,
e o pulo do personagem alcanca 2,87. Pela conta, nao dava.

Construi assim mesmo, porque queria ver o erro acontecer. E funcionou.

A conta estava certa e incompleta ao mesmo tempo. O poligono da plataforma de uma via
nao ocupa o tile inteiro: ele comeca 4,5 px abaixo do topo. Isso faz o teto, que esta
tres tiles acima em coordenada de grade, virar 2,72 tiles em coordenada de fisica -- e
2,87 alcanca. A folga real e de 2,4 px.

Cheguei a desconfiar da folga, por ser pequena demais para confiar. Mas o pulo e
deterministico -- `JUMP_VELOCITY` e a gravidade sao constantes -- e, perto do apice, o
personagem se desloca 0,3 px por quadro. A folga e oito vezes a resolucao da simulacao:
ou funciona sempre, ou nao funciona nunca. Testei com um robo que segura o pulo sozinho
e ele subiu no quadro 40, em todas as tentativas.

O que eu tiro disso: eu tinha duas ferramentas de verificacao, uma que le a grade de
tiles e outra que roda o jogo, e elas discordaram. Escolhi acreditar na que roda o
jogo, porque e ela que o professor vai executar.

### O que os quatro tem em comum

Nos tres primeiros, o sintoma apontava com confianca para um lugar -- colisao quebrada,
arte faltando, destino errado -- e o defeito estava em outro: um numero de configuracao
que o editor nunca reclama, uma dimensao declarada que ninguem confere, ou uma
informacao que ninguem tinha passado adiante. Em nenhum dos tres o primeiro palpite era
absurdo; em todos ele era so o lugar mais visivel para olhar primeiro.

O quarto acrescenta o contrario disso: as vezes o defeito esta na sua forma de medir, e
nao no jogo. Depurar, pelo menos nesta atividade, foi menos "achar o erro" e mais
"descobrir por que eu estava olhando para o lugar errado com tanta certeza".

---

## Anexos

- Video: [PREENCHER: link]
- Capturas: `capturas/` -- arvore de nos, camadas e mascaras, terreno falso selecionado
