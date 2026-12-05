#!/usr/bin/env bash
# Roda as provas do TP2 e confere se cada reduce dá true.
# Uso: MAUDE=/caminho/maude src/provas/rodar-provas.sh
# Logs em docs/execucao/tp2/. Os logs do TP1 não são tocados.

set -u
cd "$(dirname "$0")" || exit 1

MAUDE=${MAUDE:-maude}
SAIDA=../../docs/execucao/tp2
PROVAS="inv01-contagem inv02-ids-livros inv03-ids-usuarios
        inv06-operacoes-invalidas prop07-cardinalidade"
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

if grep -nE '^[[:space:]]*\*\*\*[[:space:]]*\(' ../*.maude ./*.maude; then
  echo "FALHA: comentário '*** (' encontrado"
  falhas=1
fi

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

normaliza() {
  sed -E -e 's/(rewrites: [0-9]+) in .*/\1/' -e '/^[[:space:]]*(\(?[0-9~]* ?)?rewrites\/second\)$/d' "$1"
}
(cd .. && "$MAUDE" -no-banner demo-biblioteca.maude < /dev/null) > "$SAIDA/regressao-tp1-demo.log" 2>&1
(cd .. && "$MAUDE" -no-banner verificacao.maude < /dev/null) > "$SAIDA/regressao-tp1-verificacao.log" 2>&1
for par in "demo:log-demo.txt" "verificacao:log-verificacao.txt"; do
  nome=${par%%:*}
  ref=../../docs/execucao/${par#*:}
  if diff <(normaliza "$ref") <(normaliza "$SAIDA/regressao-tp1-$nome.log") > /dev/null; then
    echo "regressão TP1 ($nome): OK"
  else
    echo "regressão TP1 ($nome): FALHA"
    falhas=1
  fi
done

echo
if [ "$falhas" -eq 0 ]; then
  echo "RESULTADO: tudo conferiu. Logs em docs/execucao/tp2/"
else
  echo "RESULTADO: houve falhas. Logs em docs/execucao/tp2/"
fi
exit "$falhas"
