#include <stdio.h>
#include <string.h>
#include "symbol_table.h"

static Symbole table[MAX_SYMBOLES];
static int nb_symboles = 0;

Symbole *table_chercher(const char *nom) {
    for (int i = 0; i < nb_symboles; i++) {
        if (strcmp(table[i].nom, nom) == 0) return &table[i];
    }
    return NULL;
}

int table_inserer(const char *nom, Type type, int ligne) {
    if (table_chercher(nom) != NULL) return 0;       /* double déclaration */
    if (nb_symboles >= MAX_SYMBOLES) return -1;      /* table pleine */
    strncpy(table[nb_symboles].nom, nom, MAX_NOM - 1);
    table[nb_symboles].nom[MAX_NOM - 1] = '\0';
    table[nb_symboles].type = type;
    table[nb_symboles].ligne_declaration = ligne;
    nb_symboles++;
    return 1;
}

const char *type_en_texte(Type t) {
    switch (t) {
        case T_ENTIER: return "Entier";
        case T_REEL:   return "Reel";
        default:       return "Erreur";
    }
}

void table_afficher(void) {
    printf("Table des symboles :\n");
    for (int i = 0; i < nb_symboles; i++) {
        printf("  %-10s %-6s (ligne %d)\n", table[i].nom,
               type_en_texte(table[i].type), table[i].ligne_declaration);
    }
}