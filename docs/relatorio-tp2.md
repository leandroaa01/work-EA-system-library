# Invariantes e provas da biblioteca em Maude

**Autores:** Carlos Alberto de Lima Neto, Eduardo Nestor Ferreira Marinho, Guilherme Augusto Pondofe Santana, Leandro Andrade de Araujo, Lucas Apolônio e Maria Fernanda Magalhaes Freitas\
**Disciplina:** DIM0167 — Estruturas Algébricas, 2026.1. Prof. Valdigleis S. Costa\
**PDF:** `docs/relatorio-tp2.pdf` (fonte `docs/relatorio-tp2.tex`)

## 1. Introdução

No TP1 o grupo especificou um sistema de biblioteca em Maude. Neste TP2 as propriedades que o relatório do TP1 argumentava em papel são provadas por *proof scores*: cada caso é um módulo com constantes arbitrárias e hipóteses em equações, e o Maude reduz o objetivo. O caso só entra na prova quando a forma normal é `true`.

A especificação do TP1 não foi alterada. `src/invariantes.maude` importa `biblioteca.maude`; os arquivos em `src/provas/` importam esse módulo.

São oito propriedades e 258 comandos `reduce`, todos com `result Bool: true`, no Maude 3.5.1 (4 de dezembro de 2026). A saída integral de cada comando está nos logs `docs/execucao/tp2/`. Este texto traz, para cada propriedade, o enunciado, a estratégia e um caminho de reescrita até `true`.

| Id | Regra | O que a prova garante |
|---|---|---|
| INV-1 | R7 | disponíveis + emprestados = total, em qualquer estado |
| INV-2 | R6 | identificadores de livro únicos nos estados alcançáveis |
| INV-3 | E1 | usuários sem repetição nos estados alcançáveis |
| INV-4 | E2, E3 | todo livro emprestado está com um usuário registrado |
| INV-5 | E4 | nenhum usuário tem mais que 3 empréstimos |
| INV-6 | R1–R5, E1–E4 | operação inválida devolve o estado e o erro do primeiro motivo |
| PROP-7 | F1, F2 | `addLivro` válido soma 1; `removerLivro` válido subtrai 1 |
| PROP-8 | R2, R3 | `devolver` desfaz `emprestar` e deixa o livro disponível |

## 2. Especificação

O estado é `biblioteca(Acervo, Usuarios)`. Esse é o único construtor de `Biblioteca`. O estado inicial `bibliotecaVazia` reduz a `biblioteca(nilA, nilU)`. `IdLivro` é `livro(Nat)` e `IdUsuario` é `usuario(Nat)`. O status de um item é `disponivel` ou `emprestado(IdUsuario)`. `Acervo` é o monóide `;_` com identidade `nilA`; `Usuarios` é o monóide `&` com identidade `nilU`. As buscas no acervo olham a primeira ocorrência do identificador.

As seis operações que mudam o estado têm a forma `if guarda then novo else estado fi`. Se a guarda é falsa, o estado volta igual. `limiteEmprestimos` reduz a 3.

| Operação | Guarda | Efeito no ramo válido |
|---|---|---|
| `addLivro` | livro ainda não está no acervo | acrescenta o item disponível |
| `removerLivro` | existe e está disponível | retira a primeira ocorrência |
| `registrarUsuario` | usuário ainda não existe | acrescenta o identificador |
| `removerUsuario` | existe e não tem livros | retira o identificador |
| `emprestar` | usuário existe, livro existe, está disponível e a contagem é `< 3` | status `emprestado(U)` |
| `devolver` | aquele usuário possui o livro | status `disponivel` |

Quatro predicados já existiam no TP1: a contagem (R7), a unicidade dos livros (R6), a unicidade dos usuários (E1) e o registro dos donos (E2/E3). A conjunção deles é `invariante?`. E4 era só a guarda de `emprestar`. O módulo `INVARIANTES` acrescenta o predicado que faltava:

```maude
eq limiteOk?(B, U) = qtdDe(B, U) <= limiteEmprestimos .
eq invarianteTP2?(B, U) = invariante?(B) and limiteOk?(B, U) .
```

## 3. Como a prova é feita

Uma constante nova, sem equação própria, representa um valor arbitrário do seu sort. O estado arbitrário é `biblioteca(a, us)`. Se o objetivo reduz a `true`, ele vale para qualquer valor dessas constantes que satisfaça as hipóteses daquele módulo.

Há duas induções. Nos lemas de lista, a base é `nilA` ou `nilU` e o passo é uma cabeça arbitrária; a hipótese de indução é uma equação sobre a cauda. Nos invariantes INV-2 a INV-5, a base é `bibliotecaVazia` e o passo percorre as seis operações. O ramo inválido de cada operação está em INV-6: o estado não muda, então qualquer predicado se preserva. INV-1 é mais forte. O lema de contagem vale para todo acervo, alcançável ou não.

A análise de casos cobre o domínio de três jeitos. Um átomo booleano travado vale `true` ou `false`. Dois identificadores são a mesma constante ou constantes distintas; o caso igual tem `reduce` próprio. Uma contagem natural é `0` ou `j+1`; quando o limite é 3, a partição é `{0, 1, 2, j+3}`. Se a premissa de um lema é falsa naquele caso, o `reduce` verifica só a negação da premissa.

O `_==_` do Maude compara formas normais. A auditoria dos traces classifica cada `false`: identificadores distintos, termo sem constante arbitrária, ou `j+k` contra um numeral menor que `k`. Qualquer outro caso faz o script falhar. Em 433 comparações, nenhuma caiu fora dessas classes.

Três fatos de ℕ ficam em `ARITMETICA-NAT` e são aceitos sem prova, porque o Maude não reduz `j + 5 <= 3` com `j` simbólico. O princípio de indução e a exaustividade das partições também ficam neste relatório: o Maude executa cada caso.

Nas tabelas, cada linha é uma reescrita do log, com `set trace on`. Passos de `Bool` que só normalizam `not false` ou `true and true` aparecem juntos.

## 4. INV-1: contagem (R7)

Em qualquer biblioteca, livros disponíveis mais livros emprestados é o total:

`contagemOk?(B) = (qtdDisponiveis(B) + qtdEmprestados(B)) == totalLivros(B)`.

A prova é o lema LC, por indução estrutural em `Acervo`: `qtdDisponiveisA(A) + qtdEmprestadosA(A) = totalA(A)`. A base `nilA` dá `0 = 0`. No passo, a cabeça percorre os dois construtores de `Status`, e a hipótese é a equação de LC na cauda. Como LC vale para todo acervo, `contagemOk?(biblioteca(a, us))` reduz a `true` sem hipótese sobre `a`. Os seis ramos válidos repetem o mesmo lema. São 11 `reduce`, todos `true`, em `inv01-contagem.log`.

Passo com cabeça disponível (`rewrites: 5`, `result Bool: true`):

| | Termo obtido | Equação |
|---|---|---|
| 1 | `1 + qtdDisponiveisA(ac)` | cabeça disponível |
| 2 | `qtdEmprestadosA(ac)` | cabeça disponível |
| 3 | `1 + totalA(ac)` | hipótese de indução |
| 4 | `1 + totalA(ac)` | `totalA(I ; A)` |
| 5 | `true` | os dois lados do `==` ficam iguais |

O passo com livro emprestado é o mesmo, com o 1 na outra parcela. No `emprestar` válido, as quatro hipóteses da guarda reduzem a condição a `true`, o livro passa a `emprestado(u)`, e LC iguala a soma ao total.

## 5. INV-2: identificadores de livro (R6)

Nenhum identificador aparece duas vezes no acervo dos estados alcançáveis: `idsUnicos?(B) = true`. A hipótese do passo é `idsUnicosA?(a) = true`.

LA1 descreve `existeA?` ao acrescentar um item, com as cinco partições de três identificadores. LA2 é a unicidade de `A ; I`. LA3 e LA4 dizem que `definirStatus` preserva existência e unicidade. LA5 e LA6 dizem que `removerA` preserva a unicidade de um acervo que já era único.

`addLivro` válido usa LA2 e a guarda `existeA?(a, l) = false`. `removerLivro` usa LA6. Registrar e remover usuário não tocam no acervo. `emprestar` e `devolver` usam LA4. São 34 `reduce`, todos `true`.

No `addLivro` válido, a guarda abre o `if` e insere o item disponível. LA2 reescreve a unicidade para `not existeA?(a, l) and idsUnicosA?(a)`. A primeira parcela é a guarda; a segunda é a hipótese `idsUnicosA?(a) = true`.

## 6. INV-3: usuários únicos (E1)

Nenhum usuário está registrado duas vezes: `usuariosUnicos?(B) = true`. A hipótese é `unicosU?(us) = true`. LU1 a LU4 repetem, na lista de usuários, o que LA1, LA2, LA5 e LA6 fazem no acervo. `registrarUsuario` válido usa LU2 e a guarda `existeU?(us, u) = false`. `removerUsuario` válido usa LU4. As quatro operações de acervo devolvem a mesma lista. São 25 `reduce`, todos `true`.

No passo rastreado, a guarda produz `biblioteca(a, us & u)`. LU2 reescreve `unicosU?(us & u)` para `not existeU?(us, u) and unicosU?(us)`. A guarda e a hipótese fecham em `true`.

## 7. INV-4: donos registrados (E2 e E3)

Todo livro `emprestado(U)` aponta para um usuário da lista: `donosRegistrados?(B) = true`. A hipótese é `donosRegA?(a, us) = true`.

D1 é inserir um livro disponível. D2 é remover. D3 é emprestar a um usuário que já existe: a guarda de E3 entra aqui. D4 é devolver. D5 é registrar. D6 é remover um usuário sem livros: é o lado de E2. Quando a cabeça não é o livro procurado, o predicado da cauda se separa em `true` e `false`. Em D6 a contagem da cauda é `0` ou `j+1`. São 48 `reduce`, todos `true`.

No `emprestar` válido, a guarda — a mesma sequência de INV-1 — chega ao livro emprestado a `u`. D3 pede a hipótese `donosRegA?(a, us) = true` e a guarda `existeU?(us, u) = true`, e a equação condicional reescreve o predicado para `true`.

## 8. INV-5: limite de empréstimos (E4)

Nenhum usuário tem mais que 3 livros. O predicado novo é `limiteOk?(B, U) = qtdDe(B, U) <= 3`, e o invariante é “para todo U”. Na prova, U é a constante `u`. Cada passo reduz `limiteOk?(estado, u) implies limiteOk?(op(estado), u)`. A hipótese de indução é a premissa.

L5A a L5F descrevem como a lista de livros de um usuário reage a inserir um disponível, remover um disponível, emprestar ao próprio usuário, devolver um livro que ele não tem, devolver um livro que ele tem, e emprestar a outra pessoa.

Emprestar a `u` exige contagem menor que 3, logo 0, 1 ou 2. Com 2 livros, L5C soma 1 e `3 <= 3`. Emprestar a outro usuário não muda a contagem de `u`. Se `u` devolve, a contagem nova `c` percorre `{0, 1, 2, j+3}`. Com `j+3`, a premissa cai por `ARITMETICA-NAT`. Se outro usuário devolve, o lema EXCL mostra que `u` não possui o mesmo livro: `possuiA?` olha só a primeira ocorrência. A `ceq` com o segundo usuário só na condição é recusada pelo Maude; o passo usa a instância com as constantes `u` e `u2`. São 58 `reduce`, todos `true`.

Passo com 2 livros já emprestados a `u`: a premissa `2 <= 3` é a hipótese de indução; a guarda passa, inclusive `2 < 3`; L5C produz `1 + 2`; `3 <= 3`; `true implies true`.

## 9. INV-6: operação inválida

Se a guarda é falsa, a operação devolve o estado original e `diagX` devolve o erro do primeiro motivo. Se a guarda é verdadeira, `diagX` devolve `ok`. Cada motivo inválido tem três `reduce`: estado igual, erro previsto, e `invarianteTP2?` preservado. São 48 `reduce`, todos `true`.

| Operação | Motivos | Erro |
|---|---|---|
| `addLivro` | identificador já existe | `errIdRepetido` |
| `removerLivro` | não existe; existe e está emprestado | inexistente; emprestado |
| `registrarUsuario` | já registrado | `errUsuarioRepetido` |
| `removerUsuario` | não existe (`n = 0` ou `n = j+1`); tem livros | inexistente; com livros |
| `emprestar` | sem usuário; sem livro; já emprestado; `n = j+3` | os quatro erros, nesta ordem |
| `devolver` | livro ausente; livro que não está com o usuário | inexistente; não emprestado a ele |

Os motivos de cada operação são disjuntos e a união deles é a guarda falsa. No ramo válido o diagnóstico é `ok`. Em `emprestar`, a contagem abaixo do limite é partida em 0, 1 e 2. Em `devolver`, LR4 elimina o caso em que o livro não existe.

No empréstimo acima do limite, a quantidade reduz a `j + 3`. `ARITMETICA-NAT` torna `j + 3 < 3` falso, o `if` fica no `else`, e o estado comparado consigo mesmo dá `true`.

## 10. Cardinalidade e o par emprestar/devolver

PROP-7: no ramo válido, `addLivro` soma 1 ao total, `removerLivro` subtrai 1, e as outras quatro operações preservam o total. Os lemas são LT1, LT2 e LT3, por indução no acervo. No `addLivro` válido, LT1 produz `1 + totalA(a)` dos dois lados. São 15 `reduce`.

PROP-8: com a guarda de `emprestar`, o usuário passa a possuir o livro (LR1) e devolvê-lo em seguida restaura o estado (LR2). Com a guarda de `devolver`, o livro fica disponível (LR3). No passo rastreado, a guarda marca o livro como emprestado a `u`, LR1 torna a devolução válida e LR2 devolve o acervo `a`. São 19 `reduce`.

## 11. Dificuldades

O `_==_` embutido comparava uma contagem simbólica com zero e dava `false` sem a contagem ser conhecida. O caso de usuário inexistente foi partido em `0` e `j+1`.

Em L5E e LT3, a hipótese “contagem nova + 1 = contagem antiga” deixava de casar, porque o Maude normaliza `1 + X + 1` para `X + 2`. A equação foi orientada no sentido inverso.

Devolver por outro usuário chegou a assumir as duas posses ao mesmo tempo. O `reduce` dava `true`, mas a hipótese é impossível. EXCL substitui esse caso.

`diagDevolver` no ramo válido deu `false` na primeira tentativa, porque a guarda fala de posse e o diagnóstico também testa existência. LR4 elimina a existência falsa.

Um `devolver` que não libera o livro preserva os invariantes, porque o estado fica igual. PROP-8 cobre o efeito da operação. A especificação do TP1 não foi modificada.

## 12. Análise

R7 vale em todo estado. R6, E1, E2, E3 e E4 valem em todo estado alcançável. R1, R2, R4 e R5, do lado da recusa, estão em INV-6. Do lado do sucesso, o diagnóstico é `ok`. R2 e R3 têm o efeito em PROP-8, e a cardinalidade de acrescentar e remover livro está em PROP-7.

Associatividade e elemento neutro são atributos da assinatura. A idempotência de um segundo `emprestar` e a variação de `totalUsuarios` não têm um `reduce` próprio. Prazos, multas, reservas e histórico não estão no modelo. Um acervo escrito à mão com identificador repetido viola INV-2 e não é alcançável.

E4 precisou de `limiteOk?`. INV-2 a INV-5 dependem dos lemas de lista. EXCL fortalece o passo de `devolver` em INV-5.

O *proof score* reduz cada caso e não aplica sozinho o princípio de indução. O `_==_` é sintático. Comparações simbólicas em `Nat` não reduzem. Uma condição com variável nova é recusada. Uma busca com 4 livros e 2 usuários percorre 6613 estados e não substitui a indução.

## 13. Conclusão

São 258 `reduce` com resultado `true`: 153 provam os lemas por indução estrutural, e 105 tratam do sort `Biblioteca`. A especificação do TP1 foi mantida. A palavra “provada” vale junto com o que a ferramenta não faz: a exaustividade das partições, o princípio de indução e os três fatos aritméticos.

```bash
MAUDE=/caminho/do/maude src/provas/rodar-provas.sh
```

Os logs ficam em `docs/execucao/tp2/`. Os do TP1 não são sobrescritos.
