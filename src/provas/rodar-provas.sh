#!/usr/bin/env bash
# Roda as provas do TP2, a auditoria do ==, o search, a regressão do TP1 e os mutantes.
# Uso: MAUDE=/caminho/maude src/provas/rodar-provas.sh
# Sai com 0 só se tudo conferir. Logs em docs/execucao/tp2/; os do TP1 não são tocados.

set -u
cd "$(dirname "$0")" || exit 1

MAUDE=${MAUDE:-maude}
SAIDA=../../docs/execucao/tp2
PROVAS="inv01-contagem inv02-ids-livros inv03-ids-usuarios inv04-emprestimos
        inv05-limite inv06-operacoes-invalidas prop07-cardinalidade
        prop08-devolver-emprestar"
falhas=0

if ! command -v "$MAUDE" > /dev/null 2>&1; then
  echo "ERRO: Maude não encontrado ($MAUDE). Defina MAUDE=/caminho/do/maude." >&2
  exit 1
fi
mkdir -p "$SAIDA"
exec > >(tee "$SAIDA/resumo-execucao.txt")

{
  echo "data:    $(date '+%Y-%m-%d %H:%M:%S %z')"
  echo "maude:   $("$MAUDE" --version)"
  echo "sistema: $(uname -srm)"
} > "$SAIDA/ambiente.txt"
cat "$SAIDA/ambiente.txt"
echo

# 0. Uma linha "*** (" abre comentário de bloco no Maude e quebra o parse.
if grep -nE '^[[:space:]]*\*\*\*[[:space:]]*\(' ../*.maude ./*.maude; then
  echo "FALHA: comentário '*** (' encontrado"
  falhas=1
fi

# 1. Proof scores: todo reduce tem que dar "result Bool: true", sem avisos.
printf '%-28s %8s %8s %8s  %s\n' "arquivo" "reduces" "true" "avisos" "status"
for p in $PROVAS; do
  log="$SAIDA/$p.log"
  "$MAUDE" -no-banner "$p.maude" < /dev/null > "$log" 2>&1
  esperado=$(grep -c '^reduce in ' "$p.maude")
  feitos=$(grep -c '^reduce in ' "$log")
  verdade=$(grep -c '^result Bool: true$' "$log")
  resultados=$(grep -c '^result ' "$log")
  avisos=$(grep -cE '^(Warning|Advisory)' "$log")
  if [ "$esperado" -eq "$feitos" ] && [ "$feitos" -eq "$verdade" ] \
     && [ "$resultados" -eq "$verdade" ] && [ "$avisos" -eq 0 ]; then
    status=OK
  else
    status=FALHA
    falhas=1
  fi
  printf '%-28s %8s %8s %8s  %s\n' "$p" "$esperado" "$verdade" "$avisos" "$status"
done
echo

# 2. Auditoria do _==_: reexecuta com trace em todo o arquivo.
aud="$SAIDA/auditoria-igualdade.txt"
{
  echo "# Comparações _==_ (false) e _=/=_ (true) feitas pelo Maude nos proof scores."
  echo "# Categorias: B ids distintos; C termos sem constantes arbitrárias;"
  echo "# D j + k contra numeral menor que k; E não aceito (falha)."
  echo "# colunas: categoria, arquivo, módulo, comparação, resultado"
} > "$aud"
for p in $PROVAS; do
  { echo "set trace on ."; sed '/set trace off/d' "$p.maude"; } \
    | "$MAUDE" -no-banner 2>&1 | awk -v ARQ="$p" -f auditoria-igualdade.awk >> "$aud"
done
grep '^#' "$aud" | tail -n 8
n_e=$(grep -c '^E' "$aud")
if [ "$n_e" -ne 0 ]; then
  echo "FALHA: $n_e comparações na categoria E (ver $aud)"
  falhas=1
else
  echo "auditoria do ==: nenhuma comparação na categoria E"
fi
echo

# 3. Exploração complementar (search): 4 "No solution." e 6 "Solution 1".
"$MAUDE" -no-banner exploracao-tp2.maude < /dev/null > "$SAIDA/exploracao-tp2.log" 2>&1
sem=$(grep -c '^No solution\.$' "$SAIDA/exploracao-tp2.log")
com=$(grep -c '^Solution 1 ' "$SAIDA/exploracao-tp2.log")
if [ "$sem" -eq 4 ] && [ "$com" -eq 6 ]; then
  echo "exploração (search): OK ($sem sem solução, $com com solução)"
else
  echo "exploração (search): FALHA ($sem sem solução, $com com solução)"
  falhas=1
fi

# 4. Regressão do TP1: saída igual aos logs do TP1, exceto tempos de execução.
normaliza() {
  sed -E -e 's/(rewrites: [0-9]+) in .*/\1/' -e '/^[[:space:]]*(\(?[0-9~]* ?)?rewrites\/second\)$/d' "$1"
}
(cd .. && "$MAUDE" -no-banner demo-biblioteca.maude < /dev/null) > "$SAIDA/regressao-tp1-demo.log" 2>&1
(cd .. && "$MAUDE" -no-banner verificacao.maude < /dev/null) > "$SAIDA/regressao-tp1-verificacao.log" 2>&1
for par in "demo:log-demo.txt" "verificacao:log-verificacao.txt"; do
  nome=${par%%:*}
  ref=../../docs/execucao/${par#*:}
  if diff <(normaliza "$ref") <(normaliza "$SAIDA/regressao-tp1-$nome.log") > /dev/null; then
    echo "regressão TP1 ($nome): OK, igual a docs/execucao/${par#*:}"
  else
    echo "regressão TP1 ($nome): FALHA, difere de docs/execucao/${par#*:}"
    falhas=1
  fi
done

# 5. Sensibilidade: cada defeito injetado numa cópia da especificação deve
#    derrubar pelo menos um reduce.
if MAUDE="$MAUDE" ./testar-mutantes.sh > "$SAIDA/mutantes.log" 2>&1; then
  echo "mutantes: OK ($(tail -n 1 "$SAIDA/mutantes.log"))"
else
  echo "mutantes: FALHA ($(tail -n 1 "$SAIDA/mutantes.log"))"
  falhas=1
fi

echo
if [ "$falhas" -eq 0 ]; then
  echo "RESULTADO: tudo conferiu. Logs em docs/execucao/tp2/"
else
  echo "RESULTADO: houve falhas. Logs em docs/execucao/tp2/"
fi
exit "$falhas"
