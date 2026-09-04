# Relatorio -- Duas fases que se ligam

Jogos Digitais II - Endrik Perin
Projeto Godot 4.7.2 - viewport 640x360 - tiles de 16 px

> Falta so o link do video, no fim do arquivo.

---

## 1. As duas fases

**Fase 1 -- Campo aberto (Grassland).** 130 tiles de largura (2080 px, 3,25 telas). O
jogador sai da beira da agua, atravessa tres blocos de chao separados por pocas, sobe a
escada de plataformas ate a montanha, passa por dentro dela e segue por um planalto ate
a casa. Escolhi campo aberto para a primeira porque ela e a fase que ensina: tudo que o
jogo cobra depois -- medir um vao, subir por plataforma, desconfiar de uma parede --
aparece aqui uma vez cada, em terreno limpo.

*Decisao de desenho:* o percurso e horizontal e recortado em blocos separados por vaos,
porque o personagem nao tem pulo duplo nem altura variavel. Todo pulo tem exatamente
45,9 px de altura e 122 px de alcance; com o pulo fixo, o vao vira a unica ferramenta de
ritmo que sobra.

**Fase 2 -- Floresta de outono (Autumn Forest).** 130 tiles de largura por 44 de altura.
O jogador corre para a direita por degraus de 2 tiles ate um paredao, cuja unica
passagem e uma fresta ao nivel do chao; dali sobe um poco de 592 px, e a saida no alto
leva de volta ao comeco da fase 1, fechando o percurso em circulo. Escolhi outono pelo
contraste: sai do azul e do verde, entra no laranja e no vinho, e da para perceber que
trocou de lugar antes mesmo de andar.

*Decisao de desenho:* e a fase que sobe, e as plataformas ficam a no maximo 2 tiles uma
da outra. Nao e rigor estetico: o pulo alcanca 2,87 tiles, entao 3 tiles nao e dificil,
e impossivel -- falta literalmente 2 px.

A troca de tileset decidiu qual fase sobe. As placas de fundo da Grassland sao ceu,
nuvens e uma linha de colinas: um horizonte. As da Autumn sao quatro fileiras de arvore
e uma copa, empilhadas em altura. Cenario com camadas *em altura* e o que da para ler
quando a camera sobe.

---

## 2. O parallax

Nenhuma camada usa as placas do pacote como estao. Cada uma e uma imagem gerada para
aquela fase, com o tamanho tirado da propria fase:

```
largura = (limite_direito  - 640) * motion_scale.x + 640
altura  = (limite_inferior - 360) * motion_scale.y + 360
```

Os limites sao os mesmos que `nivel.gd` calcula em execucao a partir do
`get_used_rect()` do terreno. Assim o fundo fica proporcional a fase por construcao --
camada lenta gera imagem pequena, camada rapida gera imagem grande -- e nao existe
posicao de camera capaz de revelar um pedaco nao pintado.

**Fase 1** (cenario de 2080x464 px)

| Camada | motion_scale |
|---|---|
| Ceu | (0.05, 0.05) |
| NuvensAltas | (0.14, 0.12) |
| MontanhasBrancas | (0.30, 0.24) |
| Colinas | (0.52, 0.42) |
| MatoDaFrente | (0.80, 0.64) |

**Fase 2** (cenario de 2080x800 px)

| Camada | motion_scale |
|---|---|
| Ceu | (0.05, 0.10) |
| FlorestaLonge | (0.14, 0.24) |
| FileiraDeFundo2 | (0.28, 0.40) |
| FileiraDeFundo1 | (0.46, 0.56) |
| Arvores | (0.66, 0.74) |
| FolhasNoChao | (0.86, 0.88) |
| CopaDasArvores | (0.94, 0.92) |

A sala do tesouro tem uma camada so, `ParedeDaCaverna`, em (0.30, 0.30).

Quanto mais distante, menor o `motion_scale`, e nenhuma camada usa 1.0 -- em 1.0 ela
deixa de ser fundo e vira cenario. O valor de y e maior que o de x em todas porque o
percurso horizontal tem tres telas de largura e a subida tem 592 px, um sexto disso: com
o mesmo numero nos dois eixos, o fundo mal se mexia enquanto o jogador subia.

### O que mudou da primeira tentativa para esta

**A primeira versao** empilhava as cinco placas do pacote na mesma posicao e usava a
placa de ceu como camada de parallax. Ficou chapado, e em algumas alturas de camera
sobrava vazio no topo da tela.

**A segunda** veio de medir as placas em vez de so olhar o resultado. Elas nao sao
imagens de tela cheia: cada uma pinta so uma faixa da figura de 208 px -- nuvens nas
linhas 26 a 100, colinas nas 139 a 207, mato nas 152 a 207. Foram desenhadas para
empilhar com o rodape alinhado no horizonte; empilhadas na mesma coordenada, nao
formavam paisagem nenhuma. Nessa versao cada placa passou a ser posicionada pela altura
do horizonte, e a placa de ceu virou um `ColorRect` de cor unica -- sendo chapada, como
camada de parallax ela so podia deslizar e deixar buraco.

**A terceira** e a atual, e resolve o que a segunda ainda nao resolvia: a figura
continuava com 288x208, sem relacao com o tamanho da fase. Gerando a imagem no tamanho
da janela alcancavel, o problema deixa de existir em vez de ser contornado.

No caminho eu errei de um jeito util: ao recortar as faixas, joguei o rodape de todas no
horizonte e perdi a altura que cada uma tinha dentro da placa. As nuvens, que ficam
214 px acima do horizonte, foram parar nele e sumiram atras do terreno -- o fim da fase
1, que e planalto alto, ficou com o ceu vazio. A posicao vertical dentro da placa
tambem e informacao.

Na fase 2 nenhuma camada repete na vertical, de proposito. Subindo o poco, as fileiras
de arvore escorregam para baixo e no alto sobra o ceu claro: quem subiu 592 px esta
acima da copa, e o fundo tem que dizer isso.

---

## 3. A area secreta

Fica na fase 1, dentro da montanha, que e atravessada por duas galerias horizontais. A
de baixo, ao nivel do chao, e o caminho principal. A de cima e a secreta, e nao tem
abertura nenhuma na face da montanha.

**A pista** e um nicho aberto na face direita, com um engradado dentro. Da para ver do
chao logo abaixo, e nao da para alcancar: entrar por ali exigiria ficar em pe sobre o
tile (42,-4), o que pede um salto de 48 px a partir da plataforma mais alta daquele lado
-- o pulo alcanca 45,9 -- e, mesmo se alcancasse, o corpo ocuparia (42,-6), que e rocha
solida. O jogador ve o premio e nao chega nele.

**A entrada** nao esta em face nenhuma: e um poco vertical dentro do proprio tunel
principal. Quatro tiles do teto sao falsos, e pular ali atravessa o teto e sobe por duas
plataformas de uma via ate a galeria. Nada disso aparece na tela. O que aparece e uma
segunda pista, apontando a entrada e nao o premio: nesses quatro tiles o teto usa a peca
`(4,8)` do atlas, uma variante de terra com marca diferente do preenchimento do resto do
macico -- o "detalhe que destoa" do enunciado, mesma paleta e padrao trocado.

**Por que separadas.** Se a entrada fosse a propria pista nao haveria procura: o jogador
andaria ate o brilho e entraria. Separando as duas, a pista diz *que* existe alguma
coisa ali, e achar *por onde* vira o desafio. A galeria tambem precisa ser beco sem
saida, senao vira atalho e deixa de ser esconderijo.

**Dentro** esta o engradado, e encostar nele leva a sala do tesouro -- o terceiro
destino, so alcancavel por aqui. A saida de la devolve o jogador do outro lado da
montanha, e nao dentro da galeria: devolver la dentro fazia o passo seguinte obvio
(andar para a direita) reencontrar o engradado e reabrir a sala, sem fim.

**A implementacao** e um `TileMapLayer` chamado `TerrenoFalso`, com
`collision_enabled = false` e `z_index = 2` contra 1 do jogador, entao a parede desenha
por cima dele e o personagem some atras da rocha ao entrar. A camada cobre 23 celulas em
tres linhas, e a terceira nao e obvia: as duas primeiras sao o vao, a terceira e o
*piso*. O sprite tem 32 px e a caixa de colisao tem 24, entao ele sobra 4 px abaixo do
corpo -- cobrindo so o vao, esses 4 px, os pes, continuavam aparecendo acima da rocha.

---

## 4. A camera

Escolhi **camera filha do personagem**. Com um unico jogador e sem cutscene, nada
precisa mudar o alvo da camera em tempo de execucao.

O que eu perderia com a outra forma: a camera como cena propria, que acha o jogador pelo
grupo, permite apontar para outra coisa depois -- seguir um chefe, enquadrar um evento,
ficar parada numa sala. Sendo filha do player, ela so existe onde o player existe.

Os limites nao sao chutados. O script `cenas/nivel.gd`, na raiz de cada fase, le
`get_used_rect()` do TileMapLayer do terreno, converte de celulas para pixels pelo
`tile_size` e escreve os quatro limites. Se a fase crescer dez tiles, o limite acompanha
sem eu editar nada.

A imagem estavel veio de `window/stretch/mode = "viewport"` mais
`2d/snap/snap_2d_transforms_to_pixel` e `snap_2d_vertices_to_pixel`. Sem o snap, o
smoothing da camera para em posicoes fracionarias e a grade de tiles cintila. O jogo
abre em tela cheia (`size/mode = 3`) com viewport interno de 640x360, que da 3x exatos
em 1920x1080 -- sem borda, porque 640x360 ja e 16:9, e sem borrar, porque a ampliacao e
por numero inteiro.

---

## 5. A transicao

O colisor e uma cena so, `cenas/fim_de_fase.tscn`, usada quatro vezes. O que muda entre
elas sao dois campos do inspetor, e nao ha nome de cena escrito no script.

O `destino` e um caminho de arquivo (`@export_file`) e nao um `PackedScene`. Se fosse
`PackedScene`, a fase 1 guardaria a fase 2 embutida e a fase 2 guardaria a fase 1: cada
uma tentaria carregar a outra na abertura, em ciclo.

O `ponto_de_chegada` existe porque `change_scene_to_file` nao tem como saber de onde o
jogador veio -- ele sempre nasce na posicao do no `Player` salvo no arquivo da fase, que
e o inicio dela. Cada fase tem um no `PontosDeChegada` com `Marker2D` nomeados, o
colisor diz qual quer, e o autoload `Transicao` leva esse nome de uma cena para a outra.

| Colisor | Destino | Ponto de chegada |
|---|---|---|
| Fase 1, na casa | fase 2 | `Inicio` |
| Fase 1, no engradado | sala do tesouro | `Inicio` |
| Fase 2, no alto do poco | fase 1 | `Inicio`, fechando o circulo |
| Sala do tesouro, na saida | fase 1 | `DaCaverna`, fora da montanha |

Camadas de fisica nomeadas em Configuracoes do Projeto: bit 1 `terreno` (o TileSet das
fases, que nao enxerga ninguem), bit 2 `jogador` (enxerga o terreno), bit 3 `transicao`
(enxerga so o jogador). O colisor tem `collision_layer = 4` e `collision_mask = 2`,
entao o terreno pode encostar nele a vontade que nada acontece.

### Por que a troca nao pode ser chamada direto na deteccao

`body_entered` nao e um aviso que chega depois: ele e emitido **durante** o passo de
fisica, enquanto o servidor ainda esta percorrendo a lista de corpos daquele quadro.
Trocar de cena ali significa mandar a engine liberar a arvore inteira -- jogador,
terreno, o proprio colisor que acabou de disparar -- no meio dessa varredura. O servidor
continua o passo lendo objetos que deixaram de existir, e o resultado vai de erro
vermelho no painel a travamento.

Por isso a troca vai por `call_deferred`: a chamada fica na fila e so executa quando o
quadro termina, com a fisica encerrada e a arvore livre. O
`set_deferred("monitoring", false)` na linha anterior existe pelo mesmo motivo em menor
escala -- impede o colisor de disparar de novo nos quadros entre o toque e a troca.

---

## 6. O que travou

### O chao que nao era chao

Montando as camadas de fisica para a transicao, precisei dizer quem enxerga quem e fui
conferir em que camada cada coisa estava. No TileSet do terreno da fase 1:
`physics_layer_0/collision_layer = 0`. Camada 0 quer dizer *nenhuma camada*.

**Achei que era** que os poligonos de colisao tinham sumido. "Colisao nao funciona" para
mim significava "faltou desenhar o contorno", porque desenhar o contorno foi o trabalho
que deu na A1, peca por peca.

**Era** outra coisa: os poligonos estavam todos la. Desenhar o poligono e escolher em
que camada ele responde sao duas configuracoes separadas -- o poligono diz o formato, a
camada diz quem consegue enxergar aquele formato. E o overlay de depuracao desenha o
contorno esteja ele em que camada estiver, entao o Print 3 da A1 nao provava nada sobre
a colisao funcionar. Provava so que o desenho existia.

**Descobri** reproduzindo a configuracao antiga e soltando o personagem no ponto de
nascimento. Depois de quatro segundos: `y = 7792`, `is_on_floor = false`. Ele atravessa
o chao e cai sem parar. Confirmei no commit `5aa8091` que e assim que a A1 esta
versionada -- o que contradiz a minha propria anotacao da atividade anterior, onde
registrei o cenario como jogavel.

### 58 erros vermelhos que ja estavam la

Rodando as fases pelo terminal para ler o painel de saida limpo, apareceu dezenas de
vezes: `Cannot create tile. The tile is outside the texture`.

**Achei que era** arquivo de arte faltando. A palavra "texture" puxa para isso, e eu
tinha acabado de copiar o tileset da Autumn para o projeto.

**Era** uma fonte do TileSet do fundo com `texture_region_size` de 18x18 numa imagem de
288x208. Em regiao de 18 px cabem 16 colunas e 11 linhas, mas a fonte listava 18 por 13.
As 58 pecas fora da borda nao existem, e cada uma solta tres erros.

**Descobri** comparando o tamanho declarado com o real, em vez de ler os erros. Um
script leu o cabecalho IHDR de cada PNG, dividiu pela regiao declarada no `.tscn` e
contou quantas coordenadas caem fora da grade. Das 15 fontes, exatamente uma acusou, e o
numero, 58, batia com a contagem de erros.

Corrigi removendo as entradas invalidas, e nao mudando a regiao para 16 px: mudar a
regiao renumeraria todas as pecas e o ceu ja pintado viraria lixo.

### Sair da caverna e cair no comeco, duas vezes

Este e o mais util, porque a primeira correcao criou um segundo defeito.

Jogando, sai da sala do tesouro e reapareci no inicio da fase 1. **Achei que era** o
destino errado no colisor; fui olhar e estava certo. **Era** o que
`change_scene_to_file` faz: ele instancia o arquivo de destino do zero, e o jogador que
aparece e o no `Player` gravado no `.tscn`, na posicao em que foi salvo. Nao havia bug
para consertar -- faltava informacao, porque a cena de destino nao tinha como saber de
onde a troca veio. **Descobri** comparando as duas transicoes: fase 1 para fase 2
funcionava, sair da caverna nao, mesmo script e mesma chamada. A unica diferenca era que
na primeira o inicio da fase de destino *por acaso* era o lugar certo.

A correcao foi o `ponto_de_chegada`, e escrevi um teste que percorre as quatro
transicoes sozinho medindo onde o jogador nasce. Passou nas quatro, com erro de 0 a
2 px.

**E a correcao criou o segundo defeito.** Passei a devolver o jogador para dentro da
galeria, sete tiles a esquerda do engradado. So que a galeria e beco sem saida: andar
para a direita, o passo natural numa fase que corre para a direita, reencontrava o
engradado e reabria a sala. Vai e volta sem fim.

O teste nao pegou, e o motivo e o que eu levo desta atividade: ele conferia *se o
jogador nasceu no ponto que eu pedi*, e nascia, com 2 px de erro. O defeito estava em
qual ponto eu escolhi. Verificacao de distancia nenhuma acha esse tipo de erro, porque
ela mede se o programa fez o que mandei -- e o problema era o que eu mandei. So jogar
acha.

### Quando o desenho e a fisica discordam

Ao esconder a entrada da area secreta no teto do tunel, calculei antes se dava: do piso
ate o teto sao tres tiles e o pulo alcanca 2,87. Pela conta, nao dava. Construi assim
mesmo para ver o erro acontecer, e funcionou.

A conta estava certa e incompleta. O poligono da plataforma de uma via nao ocupa o tile
inteiro -- comeca 4,5 px abaixo do topo --, o que transforma tres tiles de grade em 2,72
de fisica. A folga real e de 2,4 px. Parece pouco demais para confiar, mas o pulo e
deterministico e perto do apice o personagem se desloca 0,3 px por quadro: a folga e
oito vezes a resolucao da simulacao, entao ou funciona sempre, ou nunca funciona. Um
robo que segura o pulo sozinho subiu no quadro 40, todas as vezes.

Eu tinha duas ferramentas de verificacao, uma que le a grade de tiles e outra que roda o
jogo, e elas discordaram. Acreditei na que roda o jogo, porque e ela que o professor vai
executar.

### O que os quatro tem em comum

Nos tres primeiros, o sintoma apontava com confianca para um lugar -- colisao quebrada,
arte faltando, destino errado -- e o defeito estava em outro: um numero de configuracao
que o editor nunca reclama, uma dimensao declarada que ninguem confere, ou uma
informacao que ninguem tinha passado adiante. Em nenhum deles o primeiro palpite era
absurdo; era so o lugar mais visivel para olhar primeiro.

O quarto acrescenta o contrario: as vezes o defeito esta na sua forma de medir, e nao no
jogo. Depurar aqui foi menos "achar o erro" e mais "descobrir por que eu estava olhando
para o lugar errado com tanta certeza".

---

## Adendo -- aula 05, a maquina de estados

A atividade da aula 05 trocou o controle do personagem por uma maquina de estados
(parado, andando, pulando, agachado) e pediu pulo duplo. Isso invalida uma premissa da
secao 1: as duas fases foram medidas para um personagem de pulo unico e fixo, com
45,9 px de altura e 122 px de alcance, e o vao como unica ferramenta de ritmo.

Com o segundo pulo, todo vao e toda subida ficam mais faceis do que o desenho previa --
inclusive a fresta do paredao da fase 2 e a entrada da area secreta, que existiam
justamente por estarem no limite do alcance. O percurso continua inteiro e nenhum
caminho quebrou; o que se perdeu foi a precisao que o desenho cobrava. Reequilibrar as
distancias e assunto de uma proxima aula, nao desta.
