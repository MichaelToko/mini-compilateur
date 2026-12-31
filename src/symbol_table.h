#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#define MAX_SYMBOLES 100
#define MAX_NOM 64

/* Types sémantiques (noms différents des tokens de Bison) */
typedef enum { T_ENTIER, T_REEL, T_ERREUR } Type;

typedef struct {
    char nom[MAX_NOM];
    Type type;
    int ligne_declaration;
} Symbole;

/* Retourne 1 si ajouté, 0 si déjà déclaré, -1 si la table est pleine */
int table_inserer(const char *nom, Type type, int ligne);

/* Retourne le symbole trouvé, ou NULL s'il n'existe pas */
Symbole *table_chercher(const char *nom);

const char *type_en_texte(Type t);
void table_afficher(void);

#endif