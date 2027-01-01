#ifndef SEMANTIC_H
#define SEMANTIC_H

#include "symbol_table.h"

/* Nombre d'erreurs sémantiques */
extern int erreurs_semantiques;

/* Vérification de l'utilisation d'une variable */
Type verifier_variable(const char *nom, int ligne);

/* Vérification de la compatibilité d'une affectation */
void verifier_affectation(const char *nom, int ligne, Type type_expression);

#endif
