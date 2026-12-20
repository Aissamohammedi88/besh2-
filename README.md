# besh2-
besh2++ (fichiers .nx, compilateur nxc) est un langage de script système à processus de première classe, auto-hébergé selon le protocole NSBP/0.1. Il remplace Bash pour le glue code sans la verbosité de Rust : typage léger, contrats d'E/S, effets isolés, binaire autonome en une commande.
besh2++ — Spécification v0.1 « NX »

besh2++ (fichiers .nx, compilateur nxc) est un langage de script système à
processus de première classe, auto-hébergé selon le protocole NSBP/0.1.
Il remplace Bash pour le glue code sans la verbosité de Rust : typage léger,
contrats d'E/S, effets isolés, binaire autonome en une commande.
1. Principes verrouillés (non négociables)
#	Verrou	Réalisation
V1	IR canonique sérialisable	Toute unité de compilation est transformée en JSON canonique (besh2pp-ir/0.1), clés ordonnées, hachable octet pour octet. L'interpréteur n'exécute QUE l'IR — jamais l'AST. Chaque passe peut être mise en cache et auditée (nxc ir).
V2	Mémoire déterministe	Arènes par tâche : chaque cmd/main ouvre une arène ; les processus et descripteurs y sont enregistrés et libérés déterministe-ment à la sortie du bloc (kill des procs non détachés, fermeture des fds). Pas de GC imprévisible côté langage.
V3	Backend minimal	Émission = binaire scellé : stub ELF gelé (compilé une seule fois au seed, jamais après) + charge utile [manifeste][IR] vérifiée par SHA-256 à l'exécution. nxc build n'invoque jamais rustc ni gcc.
V4	Isolation des effets	pure fn = interdiction statique totale d'E/S (fs, proc, net, time, sys, echo, capture, spawn). Le compilateur lui-même est testable sans effet de bord.
2. Grammaire (v0.1)
text

program   := (use | const | fn | cmd | test | main)*
use       := "use" pkg ("," pkg)*                          # stdlib
           | "use" ("rust"|"cxx") lib "@" version "as" alias
const     := "const" ident ":" type "=" expr
fn        := "pure" "fn" ident "(" params? ")" ("->" type)? block
cmd       := "cmd" ident "(" params? ")" ("->" type)? block   # contexte IO autorisé
test      := "test" text block                              # exécuté par `nxc test`
main      := "main" ("(" params? ")")? block                # point d'entrée
param     := ident ":" type ("=" expr)? ("must" "(" cList ")")?
type      := Int | Float | Text | Bool | Path | Dur | Bytes
           | List "[" type "]" | Map "[" type "]" | Result "[" type "]"
           | Proc | Pipe | Any
block     := "{" stmt* "}"
stmt      := let | assign | if | while | for | return | echo | assert | expr
let       := "let" ident (":" type)? "=" expr               # immuable par défaut
if        := "if" expr block ("else" (if | block))?
while     := "while" expr block
for       := "for" ident "in" expr block
return    := "return" expr?
echo      := "echo" expr ("," expr)*

Expressions
text

expr      := or
or        := and ("or" and)*          and := not ("and" not)*
not       := "not" not | cmp
cmp       := concat (("=="|"!="|"<"|"<="|">"|">=") concat)?
concat    := add ("++" add)*          # concaténation de Text/List/Bytes
add       := mul (("+"|"-") mul)*
mul       := unary (("*"|"/"|"%") unary)*
unary     := "-" unary | postfix
postfix   := primary ("?" | "." ident callargs? | "[" expr "]")*
primary   := INT | FLOAT | DUR | TEXT | BOOL | ident | "(" expr ")"
           | list | map | capture | runcmd | spawn
list      := "[" (expr ("," expr)*)? "]"
map       := "{" (text ":" expr ("," text ":" expr)*)? "}"
capture   := "$" "(" argv ")"         # exécute, capte stdout -> Result[Text]
runcmd    := "run" argv               # stdio hérité -> Result[Int]
spawn     := "spawn" "(" argv ")"     # -> Result[Proc] ; a|b compose un Pipe
argv      := argv-item+               # tokens littéraux segmentés,
           # "{expr}" = UN argument (jamais re-segmenté), List => étalement

Durées littérales : 250ms, 30s, 5m, 2h. Interpolation : "{expr}".
3. Sémantique clé
3.1 Fin du word splitting

Un identifiant est toujours UN argument. Seul le texte littéral du script
est segmenté par le compilateur (visiblement, dans le source). {f} insère la
valeur de f comme un seul argv ; une List[Text] s'étale explicitement :
$(tar -cf out.tar {files}) avec files = ["a.txt", "b b.txt"] produit
exactement tar -cf out.tar a.txt b b.txt — impossible en Bash.
3.2 Les pipes n'avalent plus les erreurs

spawn("sort") | spawn("uniq -c") renvoie un Pipe. .wait(timeout?)
capte la sortie du dernier étage, mais si n'importe quel étage sort
avec un code non nul → Err{stage, code, stderr}. Chaîner avec ? propage.
Résultat : un pipeline échoué n'est plus silencieux, jamais.
3.3 Result[T] et ?

Toute primitive d'effet renvoie Result[T]. L'opérateur postfix ?
déstucture ou propage l'erreur au cmd/main englobant. main qui retourne
Err(m) → code de sortie 1 + message sur stderr. Rien n'est avalé.
3.4 Contrats d'E/S

Les paramètres déclarent des préconditions vérifiées avant tout effet :
text

cmd backup(src: Path must(read), into: Path must(parent_exists, writable),
           timeout: Dur max(120s)) -> Result[Int] { ... }

Contrats implémentés : read, writable, exists, parent_exists,
min(n), max(n), len_max(n). Violation → Err{contract, param} et
aucun effet exécuté.
3.5 Typage léger

Statique quand annoté (compatibilité Int/Float/Text/List[T]…), dynamique
sinon. Pas de borrow checker : les arènes + l'immuabilité par défaut
(let) couvrent le glue code sans cérémonie.
3.6 FFI mariage Rust et C++

use rust mymath@1.0 as mm charge libs/mymath-1.0.so + ABI mymath-1.0.nxabi
via le pont C gelé (dlopen/dlsym, ABI C stable). Rust expose
#[no_mangle] extern "C", C++ expose des fonctions extern "C" qui encapsulent
le moteur C++. Types ABI v0.1 : int (i64), double, text (UTF-8 C).
Tout appel renvoie Result[T] (chargement de lib raté = erreur typée).
4. IR canonique besh2pp-ir/0.1

Programme = {format, program, source_sha256, uses[], blocks[]}.
Chaque block = {kind: fn|cmd|main|const|test, name, params, ret, body[], sha256}
où sha256 = hache du corps canonique → compilation incrémentale par bloc :
au recompiel, un bloc inchangé est repris du cache cache/<fichier>.blocks.json
sans re-génération ni re-vérification. Sérialisation : JSON compact, ordre des
clés fixé par le constructeur → même source = mêmes octets, toujours.
5. NSBP/0.1 — protocole d'auto-compilation
Étape	Ce qui se passe	Garantie
0 — Seed figé	bin/exec-stub et bin/ffi-bridge (C99) compilés une fois ; seed.lock enregistre sha256 de stage0, des stubs, de compiler.nx et de la politique	Chaîne d'amorçage intègre ; toute altération abort (exit 2)
1 — stage1	stage0 interprète compiler.nx (compilateur écrit en besh2++) avec la tâche build compiler.nx -o build/compiler_v1	compiler_v1 = stub gelé + IR de compiler.nx (pipeline du compilateur auto-hébergé)
2 — Fixpoint	compiler_v1 ré-exécute build compiler.nx -o build/compiler_v2	Règle d'or : sha256(compiler_v1) == sha256(compiler_v2), sinon build rejetée (exit 3)
3 — Promotion	Politique NWEP/0.1 vérifiée (fixpoint, tests verts, intégrité seed, δ taille ≤ 20 %) puis promotion atomique : tmp → rename, lien bin/current permuté, version précédente archivée	Jamais de compilateur à moitié promu

La vérification du fixpoint est réelle : les deux binaires sont hachés octet
pour octet. La dérive silencieuse est détectée et la build rejetée.
6. Émission sans rustc ni gcc

nxc build app.nx -o app produit : [stub ELF gelé][marqueur][u32 len][manifeste JSON][IR].
Le stub (C99, gelé au seed, SHA enregistré dans seed.lock) :

    se relit via /proc/self/exe ;
    cherche le marqueur B2PP\x1e\x01 ;
    vérifie SHA-256 de l'IR contre le manifeste (implémentation SHA-256 en C pur) ;
    dépose l'IR dans le cache (~/.cache/besh2pp/) et enchaîne le runtime ;
    si l'intégrité échoue → refuse d'exécuter (exit 74).

Le runtime (interpréteur IR, zéro dépendance) doit être présent sur la machine
hôte — comme le runtime de tout langage. L'émission, elle, ne compile rien.
7. Politique NWEP/0.1 (fichier policy/NWEP-0.1.nx)
text

policy NWEP-0.1 {
    require seed_integrity
    require fixpoint
    require tests_pass ["selfcheck"]
    forbid pure_io_violations
    max_size_delta 20
}

Évaluée par stage0 avant promotion. Toute règle violée → promotion refusée,
rapport imprimé, exit 3.
8. Packages stdlib (l'écosystème « bash », typé)
Paquet	Effet	Fonctions
fs	io	read, read_bytes, write, write_bytes, append, glob, ls, mkdir, rm, stat, exists
proc	io	capture, run, spawn
net	io	get, post (via curl, timeout contract)
time	io	now, sleep
sys	io	args, env, exit, cwd, platform
str	pur	len, upper, lower, trim, split, join, replace, starts, ends, contains, slice, rep
math	pur	floor, ceil, abs, sqrt, pow, max, min
json	pur	parse, string
hash	pur	sha256, crc32
bytes	pur	from_text, to_text, concat, len, hex

Méthodes intégrées : Text (len, upper, lower, trim, split, replace, starts,
ends, contains, slice), List (len, join, push, sort), Map (keys, has, get),
Result (ok, err), Proc/Pipe (send, wait, code, kill, detach), Bytes (to_text,
hex, len), Int (str), Dur (ms).

Interdits doctrine déterministe : pas de rand() dans stdlib (nondéterminisme).
