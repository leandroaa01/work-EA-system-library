#!/usr/bin/env bash
# Injeta um defeito por vez numa cópia da especificação. Cada um deve derrubar algum reduce.
# Uso: MAUDE=/caminho/maude src/provas/testar-mutantes.sh

set -u
cd "$(dirname "$0")/.." || exit 1

MAUDE=${MAUDE:-maude}
PROVAS="inv01-contagem inv02-ids-livros inv03-ids-usuarios inv04-emprestimos
        inv05-limite inv06-operacoes-invalidas prop07-cardinalidade
        prop08-devolver-emprestar"
if ! command -v "$MAUDE" > /dev/null 2>&1; then
  echo "ERRO: Maude não encontrado ($MAUDE). Defina MAUDE=/caminho/do/maude." >&2
  exit 1
fi
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# nome | regra violada | expressão sed aplicada a biblioteca.maude
MUTANTES='M1|R6 id repetido aceito|s/eq podeAddLivro?(B, L) = not pertence?(B, L) ./eq podeAddLivro?(B, L) = true ./
M2|R5 remove livro emprestado|s/eq podeRemoverLivro?(B, L) = pertence?(B, L) and disponivel?(B, L) ./eq podeRemoverLivro?(B, L) = pertence?(B, L) ./
M3|E1 usuário duplicado aceito|s/eq podeRegistrar?(B, U) = not existeUsuario?(B, U) ./eq podeRegistrar?(B, U) = true ./
M4|E2 remove usuário com livros|s/eq podeRemoverUsuario?(B, U) = existeUsuario?(B, U) and (qtdDe(B, U) == 0) ./eq podeRemoverUsuario?(B, U) = existeUsuario?(B, U) ./
M5|E3 empresta a não registrado|s/^    existeUsuario?(B, U) and pertence?(B, L) and disponivel?(B, L)$/    pertence?(B, L) and disponivel?(B, L)/
M6|E4 sem limite de empréstimos|s/^    and (qtdDe(B, U) < limiteEmprestimos) .$/    ./
M7|R2 empresta livro emprestado|s/^    existeUsuario?(B, U) and pertence?(B, L) and disponivel?(B, L)$/    existeUsuario?(B, U) and pertence?(B, L)/
M8|R4 devolve quem não tem o livro|s/eq podeDevolver?(B, L, U) = possui?(B, U, L) ./eq podeDevolver?(B, L, U) = pertence?(B, L) ./
M9|R7 contagem de emprestados errada|s/eq qtdEmprestadosA(item(L, T, emprestado(U)) ; A) = 1 + qtdEmprestadosA(A) ./eq qtdEmprestadosA(item(L, T, emprestado(U)) ; A) = qtdEmprestadosA(A) ./
M10|R3 devolver não libera o livro|s/then biblioteca(definirStatus(A, L, disponivel), Us)/then biblioteca(A, Us)/
M11|R2 emprestar não marca o livro|s/then biblioteca(definirStatus(A, L, emprestado(U)), Us)/then biblioteca(A, Us)/
M12|F1 addLivro não insere|s/then biblioteca(A ; item(L, T, disponivel), Us)/then biblioteca(A, Us)/'

printf '%-4s %-34s %s\n' "id" "defeito" "reduces que deixaram de dar true"
detectados=0
total=0
while IFS='|' read -r id desc expr; do
  total=$((total + 1))
  rm -rf "$TMP/src" && mkdir -p "$TMP/src/provas"
  cp ./*.maude "$TMP/src/" && cp provas/*.maude "$TMP/src/provas/"
  sed -i.bak -e "$expr" "$TMP/src/biblioteca.maude"
  if cmp -s biblioteca.maude "$TMP/src/biblioteca.maude"; then
    printf '%-4s %-34s %s\n' "$id" "$desc" "ERRO: mutação não aplicada"
    continue
  fi
  resumo=""
  for p in $PROVAS; do
    esperado=$(grep -c '^reduce in ' "provas/$p.maude")
    verdade=$(cd "$TMP/src/provas" && "$MAUDE" -no-banner "$p.maude" < /dev/null 2>&1 \
        | grep -c '^result Bool: true$')
    n=$((esperado - verdade))
    [ "$n" -gt 0 ] && resumo="$resumo ${p%%-*}:$n"
  done
  if [ -n "$resumo" ]; then detectados=$((detectados + 1)); else resumo=" NENHUM"; fi
  printf '%-4s %-34s%s\n' "$id" "$desc" "$resumo"
done <<< "$MUTANTES"

echo
echo "mutantes detectados: $detectados de $total"
[ "$detectados" -eq "$total" ]
