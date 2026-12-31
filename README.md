# Mini-compilateur - Projet 1

Compiler : make
Tester : make test
Utiliser : ./compilateur < fichier.algo


## Semaine 3 : sémantique

### Étape 1 : table des symboles

**Ce qui a été fait :** une « table des symboles » en C (`src/symbol_table.c` et `.h`). C'est un cahier où l'on note chaque variable déclarée : son nom, son type (`Entier` ou `Reel`) et la ligne de sa déclaration.

Elle permet de :
- **ajouter** une variable (`table_inserer`) : refuse si le nom existe déjà (double déclaration)
- **chercher** une variable (`table_chercher`) : sert à repérer une variable non déclarée
- **afficher** la table (`table_afficher`)

Cette étape n'est pas encore reliée au parser : les contrôles sémantiques arriveront aux étapes suivantes.

**Tester la table seule :**

```
mkdir -p build
gcc -Wall -Isrc tests/test_symbol_table.c src/symbol_table.c -o build/test_table
./build/test_table
```