#include <stdio.h>
#include "semantic.h"

/* Compteur des erreurs sémantiques */
int erreurs_semantiques = 0;

/* Vérifier si une variable est déclarée */
Type verifier_variable(const char *nom, int ligne)
{
    Symbole *symbole = table_chercher(nom);

    if (symbole == NULL) {
        fprintf(stderr,
                "Ligne %d : variable '%s' non declaree.\n",
                ligne, nom);

        erreurs_semantiques++;
        return T_ERREUR;
    }

    return symbole->type;
}

/* Vérifier la compatibilité d'une affectation */
void verifier_affectation(const char *nom, int ligne, Type type_expression)
{
    Symbole *symbole = table_chercher(nom);

    if (symbole == NULL) {
        fprintf(stderr,
                "Ligne %d : variable '%s' non declaree.\n",
                ligne, nom);

        erreurs_semantiques++;
        return;
    }

    if (type_expression == T_ERREUR)
        return;

    /* Entier vers Reel : conversion implicite autorisée */
    if (symbole->type == T_REEL && type_expression == T_ENTIER)
        return;

    /* Reel vers Entier : conversion implicite interdite */
    if (symbole->type == T_ENTIER && type_expression == T_REEL) {
        fprintf(stderr,
                "Ligne %d : affectation incompatible pour '%s' "
                "(Reel vers Entier).\n",
                ligne, nom);

        erreurs_semantiques++;
    }
}
