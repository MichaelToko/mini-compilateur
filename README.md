# Mini-compilateur - Projet 1

## Semaine 1 : analyse lexicale

**Ce qui a été fait :** un programme (`src/lexer.l`) qui lit un fichier `.algo` et reconnaît chaque mot, nombre et symbole (on les appelle des *tokens*). Il signale aussi les caractères interdits.

### Utilisation

```
make
./build/lexeur < tests/valides/s1_moyenne.algo
```

Sans `make`, voici la compilation à la main :

```
mkdir -p build
flex -o build/lex.yy.c src/lexer.l
gcc build/lex.yy.c -o build/lexeur
```

Le programme affiche chaque token avec sa ligne, puis `Analyse lexicale : OK` ou `ECHEC`. Code de sortie : 0 si tout va bien, 1 s'il y a une erreur.

### Tokens reconnus

- **Mots-clés :** Algorithme, Variables, Debut, Fin, Lire, Ecrire, Entier, Reel
- **Nombres :** `12` (ENTIER), `2.5` (DECIMAL)
- **Noms de variables :** une lettre, puis des lettres, chiffres ou `_`
- **Opérateurs :** `<-` `+` `-` `*` `/`
- **Séparateurs :** `(` `)` `,` `:` `;`

### Règles

- Les majuscules comptent : `Debut` est un mot-clé, `debut` non.
- Les commentaires `// ...` et `/* ... */` sont ignorés.
- Tout autre caractère (`@`, `=`, `#`...) est une erreur avec son numéro de ligne.

### Tests

- **Valides (code 0) :** `s1_moyenne.algo`, `s1_decimaux.algo`, `s1_entiers.algo`
- **Invalides (code 1) :** `s1_arobase.algo`, `s1_egal.algo`