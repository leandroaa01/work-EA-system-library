# TP2 — Invariantes e provas da biblioteca em Maude

**Versão 2.0 — 7 de dezembro de 2026**  
**Disciplina:** DIM0167 — Estruturas Algébricas, UFRN  
**Professor:** Valdigleis S. Costa  
**Autores:** Carlos Alberto de Lima Neto, Eduardo Nestor Ferreira Marinho, Guilherme Augusto Pondofe Santana, Leandro Andrade de Araujo, Lucas Apolônio e Maria Fernanda Magalhaes Freitas

## 1. Escopo e status das evidências

Este relatório descreve as propriedades codificadas em `src/provas/` e os resultados da execução realizada em 7 de dezembro de 2026. O executável disponível nesta máquina informou a identificação `git-2a2eef`; portanto, esta versão não atribui a execução ao Maude 3.5.1.

Os arquivos contêm *proof scores*: módulos com constantes, hipóteses equacionais e objetivos reduzidos com `reduce`. Um resultado `true` confirma a redução do objetivo naquele módulo e sob aquelas hipóteses. Ele não é, por si só, uma prova automática de que a indução é válida nem de que os casos enumerados são exaustivos. A justificativa de indução e de cobertura de casos abaixo é o argumento matemático do grupo, apoiado pelas reduções registradas nos logs.

Na execução atual, os cinco arquivos de prova contêm 133 comandos `reduce`; todos retornaram `result Bool: true`, sem avisos. O script também comparou as saídas de regressão do TP1 com os registros de referência e informou sucesso. Esses resultados verificam os comandos e as saídas listados, não certificam automaticamente o argumento matemático nem a especificação inteira.

| Propriedade | Evidência | Limite da afirmação |
|---|---|---|
| INV-1 — contagem | 11 reduções | Lema estrutural sobre todo acervo; conexão com `Biblioteca` pelas equações de consulta. |
| INV-2 — ids de livros únicos | 34 reduções | Preservação em casos válidos; os casos inválidos são cobertos pelo score de operação inválida, sob a hipótese composta declarada. |
| INV-3 — usuários únicos | 25 reduções | Preservação em casos válidos; os casos inválidos são cobertos pelo score de operação inválida, sob a hipótese composta declarada. |
| INV-6 — operações inválidas | 48 reduções | Casos de guarda e diagnóstico codificados nos módulos; exaustividade é justificada por partição no relatório. |
| PROP-7 — cardinalidade | 15 reduções | Relações antes/depois sob as pré-condições das operações válidas. |

As cinco propriedades cobrem o mínimo quantitativo: INV-1 a INV-3 são propriedades de estado; INV-1 envolve cardinalidade; INV-6 trata operações inválidas. PROP-7 é uma propriedade adicional antes/depois. As propriedades E2, E3 e E4 não recebem prova indutiva própria nesta entrega: suas guardas são descritas, mas isso não demonstra que sejam invariantes de estado.

## 2. Especificação examinada

A especificação original está em `src/biblioteca.maude`. `src/invariantes.maude` importa `DIAGNOSTICO`, que protege `BIBLIOTECA`; não copia as equações do sistema. Os scores importam esse módulo via `src/provas/casos.maude`. A especificação do TP1 não foi alterada nesta versão.

O estado tem a forma `biblioteca(Acervo, Usuarios)`. O estado inicial `bibliotecaVazia` reduz a `biblioteca(nilA, nilU)`. `Acervo` é construído por itens e pelo monóide associativo `_;_`, com identidade `nilA`. `Usuarios` é construído por identificadores e pelo monóide `_&_`, com identidade `nilU`. O identificador do livro e o do usuário são sorts distintos. Os estados são termos equacionais; as regras `rl` em `verificacao.maude` são usadas para exploração e não são o fundamento das provas por indução aqui descritas.

As seis operações que podem devolver um novo estado são:

| Operação | Guarda real | Efeito quando aceita |
|---|---|---|
| `addLivro(B,L,T)` | `not pertence?(B,L)` | Acrescenta `item(L,T,disponivel)`. |
| `removerLivro(B,L)` | `pertence?(B,L) and disponivel?(B,L)` | Remove a primeira ocorrência do identificador. |
| `registrarUsuario(B,U)` | `not existeUsuario?(B,U)` | Acrescenta `U` à lista de usuários. |
| `removerUsuario(B,U)` | `existeUsuario?(B,U) and qtdDe(B,U) == 0` | Remove `U` da lista. |
| `emprestar(B,L,U)` | Usuário existe, livro existe e está disponível, e `qtdDe(B,U) < 3` | Altera o status do livro para `emprestado(U)`. |
| `devolver(B,L,U)` | `possui?(B,U,L)` | Altera o status do livro para `disponivel`. |

Em todos os casos, a equação retorna o estado original no ramo `else`. As operações de diagnóstico `diagX` informam `ok` ou o primeiro erro segundo a ordem dos testes escrita em `biblioteca.maude`.

| Regra do TP1 | Correspondência na especificação | Resultado neste relatório |
|---|---|---|
| R1 — emprestar livro do acervo | `podeEmprestar?`, `emprestar`, `diagEmprestar` | Recusa coberta por INV-6; não há prova isolada de correção funcional completa. |
| R2 — não emprestar livro já emprestado | `disponivel?`, `podeEmprestar?`, `diagEmprestar` | Recusa coberta por INV-6. |
| R3 — devolver torna disponível | `devolver`, `definirStatus` | Não é objeto de um teorema independente nesta versão. |
| R4 — devolução pelo usuário correto | `possui?`, `podeDevolver?`, `diagDevolver` | Recusa coberta por INV-6; não há prova geral adicional de posse. |
| R5 — remover apenas livro disponível | `podeRemoverLivro?`, `removerLivro`, `diagRemoverLivro` | Recusa coberta por INV-6. |
| R6 — ids de livro sem repetição | `idsUnicosA?`, `idsUnicos?`, `podeAddLivro?` | INV-2, sob a hipótese de alcançabilidade e argumento indutivo descrito. |
| R7 — contagem por status | `qtdDisponiveisA`, `qtdEmprestadosA`, `totalA` | INV-1, vale para qualquer acervo formado pelos construtores da especificação. |
| E1 — usuário sem duplicação | `unicosU?`, `usuariosUnicos?`, `podeRegistrar?` | INV-3, sob a hipótese de alcançabilidade e argumento indutivo descrito. |
| E2 — não remover usuário com empréstimos | `podeRemoverUsuario?`, `removerUsuario` | Guarda presente; sem prova indutiva de `donosRegistrados?` nesta versão. |
| E3 — emprestar somente a usuário registrado | `podeEmprestar?` | Guarda presente; sem prova indutiva própria nesta versão. |
| E4 — máximo de três empréstimos | `limiteEmprestimos = 3`, `podeEmprestar?` | Guarda presente; `limiteOk?` não foi provado como invariante alcançável. |

## 3. Método e hipóteses

Os módulos em `casos.maude` introduzem constantes como `a`, `us`, `l`, `u`, `ac` e `usc`. Elas deixam os objetivos simbólicos e permitem aplicar as equações da especificação. Para um passo estrutural em `Acervo`, a forma examinada é `item(...); ac`; em `Usuarios`, é `ux & usc`. A hipótese de indução é adicionada como equação no módulo do caso.

O método requer dois argumentos além da saída do Maude:

1. **Indução estrutural:** demonstrar a base e o passo para as listas/acervos, e depois demonstrar que o estado inicial satisfaz a propriedade e que cada operação preserva a propriedade nos ramos válidos e inválidos pertinentes.
2. **Exaustividade das análises:** justificar que os subcasos cobrem os valores possíveis das guardas, comparações de identificadores e contagens naturais. O score executa os subcasos escritos; não gera nem valida automaticamente essa partição.

Os casos booleanos são separados em `true` e `false`. Para a contagem de empréstimos com limite 3, a partição alegada é `0`, `1`, `2` ou `j + 3` para algum `j : Nat`. Os casos de igualdade de identificadores são escritos separadamente. A adequação dessa partição depende da interpretação inicial dos sorts e das constantes auxiliares em Maude; a redução de cada score isolado não demonstra sua exaustividade.

O módulo `ARITMETICA-NAT` acrescenta três equações condicionais usadas para fechar comparações simbólicas de contagens. Elas são justificadas no argumento por `N : Nat` e não negatividade, mas **não são demonstradas por um provador de teoremas** nesta entrega. São hipóteses auxiliares explícitas, que devem ser preservadas ao interpretar os resultados.

Há uma ressalva semelhante para os lemas `LC`, `LA1`–`LA6`, `LU1`–`LU4`, `LR4` e `LT1`–`LT3`: em `src/invariantes.maude`, eles são introduzidos como equações auxiliares e ficam disponíveis como regras de reescrita nos módulos que os protegem. Os arquivos de prova reduzem bases, instâncias de passo e subcasos dessas equações; eles não fazem um provador independente derivar cada equação geral a partir da especificação. Por isso, as demonstrações abaixo explicam a intenção indutiva e mostram as reduções correspondentes, mas a validade geral de cada lema depende também do argumento matemático apresentado e da legitimidade das hipóteses de caso. Essa distinção é essencial para interpretar os `true` dos logs.

O operador `_==_` compara termos em forma normal. Uma redução simbólica que termina sem `true` não seria contraexemplo nem prova; por isso, os scores fazem hipóteses de caso. Também não se usa `search` como substituto de indução. O script executa exploração/regressão separadamente, como evidência complementar.

## 4. INV-1 — contagem por status (R7)

**Enunciado informal.** A quantidade de livros disponíveis somada à quantidade de livros emprestados é igual à quantidade total de itens no acervo.

**Enunciado formal.** Para todo `B : Biblioteca`:

```maude
contagemOk?(B) =
  (qtdDisponiveis(B) + qtdEmprestados(B)) == totalLivros(B)
```

**Argumento.** A propriedade é reduzida ao lema `LC` sobre `Acervo`:

```text
qtdDisponiveisA(A) + qtdEmprestadosA(A) = totalA(A).
```

A base `nilA` reduz ambos os lados a zero. No passo, a cabeça é um item disponível ou emprestado. No primeiro caso, a contagem disponível e o total aumentam em um; no segundo, a contagem emprestada e o total aumentam em um. A hipótese de indução aplica-se à cauda. As equações de consulta em `BIBLIOTECA` conectam o lema ao estado `biblioteca(A,Us)`. Os seis comandos para operações sobre estado confirmam reduções sob as partições válidas codificadas nos módulos.

**Prova por casos, no estilo de proof score.** A indução é sobre `Acervo`, não sobre `Biblioteca`, porque as três funções de contagem são recursivas no acervo.

| Caso | Instância | Redução e justificativa |
|---|---|---|
| Base | `A = nilA` | `qtdDisponiveisA(nilA) + qtdEmprestadosA(nilA) == totalA(nilA)` reduz a `0 + 0 == 0`, portanto `true`. |
| Passo: disponível | `A = item(lx,tx,disponivel) ; ac` | Aplicam-se as duas equações de contagem da cabeça disponível e `totalA(I ; A) = 1 + totalA(A)`. A HI para `ac` reduz a soma residual a `totalA(ac)`. Ambos os lados ficam `1 + totalA(ac)`. |
| Passo: emprestado | `A = item(lx,tx,emprestado(ux)) ; ac` | A parcela disponível não cresce; a parcela emprestada e o total crescem em um. A HI na cauda deixa ambos os lados iguais a `1 + totalA(ac)`. |

O sort `Status` tem exatamente os construtores `disponivel` e `emprestado(IdUsuario)` na assinatura examinada. Essa é a partição estrutural usada. A ferramenta reduz os dois scores de passo, mas a alegação de que esses são todos os construtores é uma leitura da assinatura, não uma inferência do comando `reduce`.

**Reescrita registrada.** Para a cabeça disponível, o log mostra:

| Termo | Regra aplicada |
|---|---|
| `qtdDisponiveisA(item(lx,tx,disponivel);ac)` | Equação da contagem disponível: `1 + qtdDisponiveisA(ac)`. |
| `qtdEmprestadosA(item(lx,tx,disponivel);ac)` | Equação da contagem emprestada: `qtdEmprestadosA(ac)`. |
| Soma das parcelas na cauda | Hipótese de indução: `qtdDisponiveisA(ac) + qtdEmprestadosA(ac) = totalA(ac)`. |
| `totalA(item(lx,tx,disponivel);ac)` | Equação de `totalA`: `1 + totalA(ac)`. |
| `1 + totalA(ac) == 1 + totalA(ac)` | Igualdade embutida reduz a `true`. |

O log registra 5 reescritas para esse caso. O caso emprestado também reduz a `true` e está no mesmo log. A contagem total é 11 reduções em `inv01-contagem.log`.

## 5. INV-2 — ids de livros únicos (R6)

**Enunciado informal.** Em todo estado alcançável, não há duas ocorrências do mesmo identificador de livro.

**Enunciado formal.** `idsUnicos?(B) = true`, definido por `idsUnicosA?(A)` sobre o acervo.

**Argumento.** A base vazia reduz a `true`. No passo, adicionar livro é permitido apenas quando o identificador não existe; `LA2` reescreve a unicidade do acervo estendido como unicidade do prefixo e ausência do novo identificador no prefixo. `removerLivro` usa `LA6`, status alterado por empréstimo/devolução usa `LA4`, e operações de usuário não alteram o acervo. O ramo inválido é coberto pelo score INV-6 assumindo `invarianteTP2?` no estado de entrada; como essa conjunção inclui `idsUnicos?`, o score verifica a preservação sob essa hipótese.

**Lemas e casos.** A indução estrutural sobre acervo usa a base vazia e uma cabeça `I ; A`. `LA1` caracteriza a existência após acrescentar um item; o caso base é `nilA`, e o passo usa a cabeça e a cauda. Como o lema contém igualdade de ids, o arquivo separa cinco padrões para a cabeça, o item acrescentado e o id consultado: todos iguais; cabeça e consulta iguais; item e consulta iguais; cabeça e item iguais, mas consulta distinta; e todos distintos. `LA2` decorre da definição recursiva de `idsUnicosA?` e `LA1`: a lista concatenada com um item é única se e somente se a lista anterior é única e o id do item não ocorre nela. Seu caso base é `nilA` e há dois subcasos no passo, id da cabeça igual ou diferente do id acrescentado.

`LA3` afirma que `definirStatus` preserva existência. Sua base é `nilA`; no passo, separa-se se o id da cabeça coincide com o id alterado (e, para a consulta, se coincide com o consultado). `LA4` usa `LA3` para concluir que mudar status preserva unicidade. `LA5` mostra, sob `L =/= L2`, que remover `L` não altera a existência de `L2`; no passo, a cabeça é igual a `L`, igual a `L2`, ou diferente de ambos. `LA6` usa a hipótese de unicidade da lista: se a cabeça é o item removido, resta a cauda; se não é, a remoção recursa na cauda e a equação de unicidade combina a cabeça com a hipótese. O arquivo separa o valor verdadeiro/falso da unicidade na cauda para expor quando a hipótese pode ser aplicada.

**Preservação pelas operações.** No estado inicial, `idsUnicos?(bibliotecaVazia)` reduz a `true`. Para cada uma das seis operações, o score trata o ramo válido:

| Operação válida | Passo de preservação |
|---|---|
| `addLivro` | A guarda dá `existeA?(a,l)=false`. `LA2` transforma a meta em `idsUnicosA?(a) and not existeA?(a,l)`; a primeira parcela é a HI e a segunda é a guarda. |
| `removerLivro` | A guarda exige livro existente e disponível. `LA6`, com a HI `idsUnicosA?(a)=true`, dá unicidade após `removerA`. |
| `registrarUsuario` | O acervo não muda; a propriedade reduz à HI `idsUnicosA?(a)=true`. |
| `removerUsuario` | O acervo não muda; a propriedade reduz à HI. |
| `emprestar` | `definirStatus` altera apenas status; `LA4` preserva `idsUnicosA?`. |
| `devolver` | Também altera apenas status; aplica-se `LA4`. |

Nos ramos inválidos, INV-6 assume `invarianteTP2?` do estado de entrada e reduz a implicação de preservação para cada motivo de recusa. Como `invariante?` contém `idsUnicos?`, isso fornece a hipótese necessária para a preservação nesses scores. A inicialização e preservação em todos os casos, combinadas por indução nas transições que geram estados alcançáveis, constituem o argumento indutivo do relatório; Maude não executa essa indução global automaticamente.

**Auxiliares usados.** `LA1` caracteriza busca após acrescentar um item; `LA2` caracteriza unicidade após acrescentar; `LA3` e `LA4` tratam mudança de status; `LA5` e `LA6` tratam remoção. Os módulos contêm casos para igualdades de ids e para o valor da unicidade da cauda.

**Resultado.** 34 reduções em `inv02-ids-livros.log`, todas com resultado `true`. O caminho rastreado para `addLivro` confirma a guarda de ausência, a equação `LA2` e a hipótese `idsUnicosA?(a)=true`. A redução cobre esse score e suas hipóteses; a conclusão de preservação geral usa o argumento indutivo e a cobertura de casos descritos acima.

**Reescrita rastreada: `addLivro` válido.** O módulo `VALIDO-ADD` declara `existeA?(a,l)=false`, e `INV2-ADD` declara a HI `idsUnicosA?(a)=true`. O caminho do log pode ser lido assim:

```text
idsUnicos?(addLivro(biblioteca(a,us),l,t))
→ idsUnicos?(if podeAddLivro?(...) then biblioteca(a ; item(l,t,disponivel),us) else ... fi)
→ idsUnicos?(biblioteca(a ; item(l,t,disponivel),us))     [guarda = true]
→ idsUnicosA?(a ; item(l,t,disponivel))                  [consulta do estado]
→ not existeA?(a,l) and idsUnicosA?(a)                   [definição recursiva]
→ not false and true                                     [guarda e HI]
→ true and true
→ true
```

O trace registra as equações de `addLivro`, `podeAddLivro?`, `pertence?`, `idsUnicos?`, `idsUnicosA?` e `getId`. O score tem 12 reescritas contabilizadas. Isso é o ramo válido de adição; o ramo de guarda falsa aparece no INV-6.

## 6. INV-3 — usuários únicos (E1)

**Enunciado informal.** Em todo estado alcançável, cada identificador aparece no máximo uma vez na lista de usuários.

**Enunciado formal.** `usuariosUnicos?(B) = true`, definido por `unicosU?(Us)`.

**Argumento.** A base `nilU` reduz a `true`. No passo, `registrarUsuario` válido acrescenta um usuário ausente. `LU2` decompõe a unicidade da lista estendida em unicidade da cauda e ausência do novo usuário. `removerUsuario` usa `LU4`; as operações sobre livros deixam a lista de usuários inalterada. Os ramos inválidos são cobertos por INV-6 sob a hipótese composta de entrada.

**Lemas e casos.** A indução é estrutural sobre `Usuarios`, com base `nilU` e passo `U & Us`. `LU1` caracteriza a busca após acrescentar um usuário: base vazia; passo com cinco padrões de igualdade entre cabeça, usuário acrescentado e usuário consultado, análogos aos casos de `LA1`. `LU2` reescreve `unicosU?(Us & U)` como `unicosU?(Us) and not existeU?(Us,U)`; no passo, separa se a cabeça é igual ou diferente de `U`. `LU3` afirma que remover `U` preserva a existência de `U2` quando `U =/= U2`; os casos do passo são cabeça igual a `U`, igual a `U2`, ou diferente de ambos. `LU4` usa a unicidade da cauda: se a cabeça é removida, sobra a cauda; caso contrário, a recursão remove na cauda e a HI mantém sua unicidade. A hipótese `unicosU?(Us)=true` é explicitada nos subcasos usados.

**Passos para as seis operações.** A base do estado é `usuariosUnicos?(bibliotecaVazia)=true`. `addLivro`, `removerLivro`, `emprestar` e `devolver` não alteram `Usuarios`, portanto a propriedade no estado resultante reduz exatamente à HI `unicosU?(us)=true`. `registrarUsuario` válido usa guarda `existeU?(us,u)=false` e `LU2`; sua meta fica `unicosU?(us) and not existeU?(us,u)`, HI e guarda. `removerUsuario` válido usa `LU4` com a HI de unicidade. Para todas as operações inválidas, INV-6 verifica preservação da conjunção que contém `usuariosUnicos?`, assumindo essa conjunção no estado de entrada.

**Auxiliares e resultado.** `LU1` caracteriza a busca após acrescentar; `LU2` caracteriza unicidade após acrescentar; `LU3` e `LU4` tratam remoção. Os casos do passo estrutural estão em `inv03-ids-usuarios.maude`. O log registra 25 reduções, todas `true`, em `inv03-ids-usuarios.log`.

**Reescrita rastreada: cadastro válido.** `VALIDO-REG` declara `existeU?(us,u)=false`; `INV3-REG` declara a HI `unicosU?(us)=true`. O trace contém:

```text
usuariosUnicos?(registrarUsuario(biblioteca(a,us),u))
→ usuariosUnicos?(if podeRegistrar?(...) then biblioteca(a,us & u) else ... fi)
→ usuariosUnicos?(biblioteca(a,us & u))                  [guarda = true]
→ unicosU?(us & u)                                       [consulta do estado]
→ not existeU?(us,u) and unicosU?(us)                   [LU2]
→ not false and true                                    [guarda e HI]
→ true and true
→ true
```

O trace confirma o uso das equações `registrarUsuario`, `podeRegistrar?`, `existeUsuario?`, `usuariosUnicos?` e `unicosU?`, além da hipótese de indução. Esse score tem 14 reescritas. O cadastro duplicado é tratado como ramo inválido em INV-6.

## 7. INV-6 — operações inválidas

**Enunciado informal.** Quando uma operação com guarda é recusada, ela preserva o estado; o diagnóstico retorna o primeiro erro da ordem definida em `DIAGNOSTICO`.

**Forma verificada.** Em cada módulo de motivo inválido, os scores reduzem: (a) a igualdade entre o estado após a operação e o estado original; (b) a igualdade entre o diagnóstico e o erro esperado; e (c) a implicação de preservação de `invarianteTP2?` para o usuário simbólico `u2`.

```maude
invarianteTP2?(B, U) = invariante?(B) and limiteOk?(B, U)
```

**Casos codificados.** `addLivro`: id já existente. `removerLivro`: ausente ou emprestado. `registrarUsuario`: duplicado. `removerUsuario`: inexistente (contagem 0 ou positiva) ou com empréstimos. `emprestar`: usuário inexistente, livro inexistente, livro indisponível/emprestado ou limite atingido. `devolver`: livro ausente ou não pertencente ao usuário informado. Os módulos seguem a ordem das guardas/diagnósticos da especificação.

**Partição e raciocínio de cada guarda.** A tabela mostra como as negações são separadas em subcasos disjuntos pela ordem de avaliação das equações. `U` denota usuário registrado, `E` existência do livro, `D` disponibilidade e `n=qtdDe(B,U)`.

| Operação | Subcasos de guarda falsa codificados | Diagnóstico |
|---|---|---|
| `addLivro` | id já existe | `errIdRepetido` |
| `removerLivro` | `¬E`; ou `E ∧ ¬D` | `errLivroInexistente`; `errLivroEmprestado` |
| `registrarUsuario` | usuário já existe | `errUsuarioRepetido` |
| `removerUsuario` | usuário ausente, com contagem zero ou positiva; ou usuário presente com `n>0` | `errUsuarioInexistente`; `errUsuarioComLivros` |
| `emprestar` | `¬U`; ou `U∧¬E`; ou `U∧E∧¬D`; ou `U∧E∧D∧n≥3` | respectivos erros de usuário inexistente, livro inexistente, já emprestado e limite excedido |
| `devolver` | `¬E`; ou `E` e o livro não pertence ao usuário | `errLivroInexistente`; `errNaoEmprestadoAoUsuario` |

Para `removerUsuario`, a contagem natural é separada em zero ou `j+1`. Para o limite três, `n<3` vale nos casos `0`, `1`, `2`; a negação é particionada como `n=j+3`, pois todo natural maior ou igual a três tem essa forma. Essa exaustividade é uma justificativa matemática externa aos `reduce`. Para `devolver`, o predicado de posse implica existência; o lema `LR4` é usado para eliminar o subcaso “não existe e possui”. O score ainda separa livro inexistente do livro existente mas pertencente a outro usuário.

**Reescrita rastreada: empréstimo recusado pelo limite.** No módulo `INVALIDO-EMP-4`, as hipóteses são `U=true`, `E=true`, `D=true` e `n=j+3`. A meta de igualdade de estados percorre:

```text
emprestar(B,L,U)
→ if podeEmprestar?(B,L,U) then biblioteca(definirStatus(...)) else B fi
→ if (n < 3) and D and E and U then ... else B fi
→ if (j + 3 < 3) and true and true and true then ... else B fi
→ if false and true and true and true then ... else B fi
→ B
B == B
→ true
```

O passo `j+3 < 3 → false` usa a equação condicional de `ARITMETICA-NAT` `N+M<K=false` quando `M>=K`, com `M=K=3`. O log apresenta ainda, em módulo separado, o diagnóstico em `errLimiteExcedido`. Este caminho é o subcaso do limite; os demais motivos seguem a mesma forma: a primeira condição falsa seleciona o ramo `else`, e a equação do diagnóstico devolve o erro correspondente.

**Limite do resultado.** O score comprova as reduções sob as equações de caso de cada módulo. A igualdade de estado no ramo inválido segue diretamente da equação da operação; os diagnósticos são verificações dos ramos especificados. A partição dos motivos é um argumento deste relatório e deve ser conferida junto com a ordem real de avaliação. A preservação da conjunção `invarianteTP2?` é uma implicação sob a hipótese de que ela já vale; não prova que todos os estados alcançáveis a satisfazem.

**Resultado.** 48 reduções `true` em `inv06-operacoes-invalidas.log`. Os motivos contemplados e a quantidade de reduções foram conferidos na execução atual.

## 8. PROP-7 — cardinalidade antes/depois

**Enunciado informal.** No ramo válido, acrescentar livro aumenta o total em um; remover um livro existente diminui o total em um. As outras quatro operações válidas preservam o total de livros.

**Enunciados formais.**

```text
totalLivros(addLivro(B,L,T)) = totalLivros(B) + 1       (se addLivro é válido)
totalLivros(removerLivro(B,L)) + 1 = totalLivros(B)    (se removerLivro é válido)
totalLivros(op(B,...)) = totalLivros(B)                 (demais operações válidas)
```

**Argumento e resultado.** `LT1` trata o item acrescentado, `LT2` mostra que `definirStatus` preserva o total e `LT3` trata a remoção sob a premissa de que o id existe. A execução contém 15 reduções `true` em `prop07-cardinalidade.log`. São propriedades antes/depois condicionadas aos ramos válidos; não são invariantes de estado no sentido de um predicado `inv : Biblioteca -> Bool`.

**Lemas.** `LT1` prova `totalA(A ; I)=totalA(A)+1`: base `A=nilA`; passo `A=ix ; ac`, no qual a equação recursiva de `totalA` acrescenta um por item. `LT2` prova `totalA(definirStatus(A,L,S))=totalA(A)`: base `nilA`; passo separa a cabeça com id igual ou diferente de `L`. Em ambos os casos, mudar status não altera o número de itens. `LT3` afirma, sob `existeA?(A,L)=true`, que `totalA(removerA(A,L))+1=totalA(A)`. Se a cabeça é o id removido, a operação retorna a cauda e a existência da lista confirma que a lista tinha ao menos aquele item. Se a cabeça difere, a remoção recursa na cauda; a hipótese condicional sobre existência aplica-se à cauda quando o id procurado ainda ocorre nela. O módulo também inclui um score para a premissa impossível (`existeA?=false`) demonstrando a negação dessa premissa no subcaso correspondente.

**Passos pelas operações.** `addLivro` válido usa `LT1` e a guarda de id ausente, obtendo o aumento de uma unidade. `removerLivro` válido usa `LT3` e a guarda de existência/disponibilidade. `registrarUsuario` e `removerUsuario` não modificam o acervo, logo o total permanece. `emprestar` e `devolver` usam `LT2`, pois só alteram status. Os scores para os cinco casos da lista acima são executados sob suas hipóteses de ramo válido. Esta propriedade antes/depois não inclui, nesta versão, os ramos inválidos; a preservação nesses ramos decorre da igualdade de estado verificada em INV-6.

**Reescrita rastreada: `addLivro` válido.** No módulo `VALIDO-ADD`, a hipótese `existeA?(a,l)=false` faz a guarda verdadeira. O log mostra:

```text
totalLivros(addLivro(biblioteca(a,us),l,t))
→ totalA(a ; item(l,t,disponivel))                 [addLivro e totalLivros]
→ 1 + totalA(a)                                    [definição recursiva de totalA]
totalLivros(biblioteca(a,us))
→ totalA(a)                                        [totalLivros]
meta: 1 + totalA(a) == 1 + totalA(a)
→ true                                             [_==_]
```

No registro rastreado, o Maude contabiliza 11 reescritas, pois inclui a avaliação da guarda e as reduções internas não abreviadas acima.

## 9. Propriedades não demonstradas e limitações

O predicado `donosRegistrados?` verifica que os usuários referenciados por empréstimos estão registrados; `limiteOk?` verifica que a contagem de empréstimos não excede três. Embora ambos apareçam no código, não há nesta versão prova de que valham em todos os estados alcançáveis. E2, E3 e E4 estão implementadas como condições de guardas, mas uma guarda não substitui uma prova de preservação/invariante.

R3 (devolução torna o item disponível) e a correção funcional completa das operações também não recebem teoremas independentes nesta versão. O relatório não afirma que essas regras foram provadas universalmente. A implementação das operações e seus diagnósticos é descrita para contextualizar os scores.

Limitações metodológicas: (1) `reduce` normaliza os termos de cada módulo, mas não executa por si só a indução matemática; (2) exaustividade das partições é argumento manual; (3) os fatos aritméticos de `ARITMETICA-NAT` são axiomas equacionais auxiliares não provados por ferramenta; (4) os logs provam que uma execução particular chegou às saídas registradas, não que todos os enunciados do relatório foram formalmente derivados por um provador indutivo.

## 10. Execução e artefatos

Comando executado:

```bash
MAUDE=/home/malva/Downloads/Maude-nightly-linux-x86_64/maude \
  src/provas/rodar-provas.sh
```

O script informou cinco arquivos com 11, 34, 25, 48 e 15 reduções, sem avisos, todos com resultado `true`. As regressões de `demo-biblioteca.maude` e `verificacao.maude` foram comparadas com os logs de referência e passaram. O resumo da execução e a identificação do ambiente estão em `docs/execucao/tp2/resumo-execucao.txt` e `docs/execucao/tp2/ambiente.txt`; os logs integrais estão no mesmo diretório.

Para repetir em outra máquina, use `MAUDE=/caminho/do/maude src/provas/rodar-provas.sh`. A versão do executável deve ser registrada a partir da saída real do script; não se deve assumir que toda instalação identificada como Maude é a versão 3.5.1.

## 11. Conclusão

O estado atual contém scores executáveis para três propriedades de estado (contagem, ids de livros e usuários únicos), uma propriedade de operações inválidas e relações de cardinalidade. A execução mais recente confirmou 133 reduções com resultado `true` e regressões do TP1 aprovadas. A força da conclusão é delimitada pelos casos e hipóteses dos scores e pelos argumentos matemáticos apresentados: o Maude executou as reduções, enquanto indução, exaustividade e os lemas aritméticos auxiliares não foram verificados automaticamente. As propriedades de coerência e limite de empréstimos seguem pendentes como invariantes de estado.
