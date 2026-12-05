# Classifica _==_ false e _=/=_ true no trace.
# B: ids distintos. C: sem constante arbitrária. D: j+k contra numeral menor. E: recusado.

function trim(s) { sub(/^ +/, "", s); sub(/ +$/, "", s); return s }

function temArbitraria(s,    n, i, toks) {
  n = split(s, toks, /[^A-Za-z0-9?]+/)
  for (i = 1; i <= n; i++)
    if (toks[i] ~ /^(a|us|ac|ix|usc|l|l2|lx|li|u|u2|ux|t|tx|ti|sx|si|st|j)$/) return 1
  return 0
}

function jMaisK(s, outro,    k) {
  if (s ~ /^j \+ [0-9]+$/) { k = s; sub(/^j \+ /, "", k) }
  else if (s ~ /^[0-9]+ \+ j$/) { k = s; sub(/ \+ j$/, "", k) }
  else return 0
  return (outro ~ /^[0-9]+$/ && outro + 0 < k + 0)
}

function classifica(x, y) {
  if (x ~ /^(l|l2|lx|li|u|u2|ux)$/ && y ~ /^(l|l2|lx|li|u|u2|ux)$/ && x != y) return "B"
  if (!temArbitraria(x) && !temArbitraria(y)) return "C"
  if (jMaisK(x, y) || jMaisK(y, x)) return "D"
  return "E"
}

/^reduce in / { modulo = $3 }

/^\(built-in equation for symbol _==_\)$/  { cap = 1; op = "=="; termo = ""; next }
/^\(built-in equation for symbol _=\/=_\)$/ { cap = 1; op = "=/="; termo = ""; next }
cap == 1 && /^--->$/ { cap = 2; next }
cap == 1 { termo = termo " " trim($0); next }
cap == 2 {
  cap = 0
  res = $0
  termo = trim(termo)
  total++
  if ((op == "==" && res == "true") || (op == "=/=" && res == "false")) { ident++; next }
  sep = " " op " "
  p = index(termo, sep)
  x = trim(substr(termo, 1, p - 1))
  y = trim(substr(termo, p + length(sep)))
  c = classifica(x, y)
  cont[c]++
  printf "%s\t%s\t%s\t%s\t%s\n", c, ARQ, modulo, termo, res
}

END {
  printf "# %s: %d comparações; %d com lados idênticos; B=%d C=%d D=%d E=%d\n", \
    ARQ, total, ident, cont["B"] + 0, cont["C"] + 0, cont["D"] + 0, cont["E"] + 0
}
