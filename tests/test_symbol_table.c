#include <stdio.h>
#include "symbol_table.h"

int main(void) {
    table_inserer("note1", T_REEL, 3);
    table_inserer("note2", T_REEL, 3);
    table_inserer("age", T_ENTIER, 4);
    printf("double insertion de note1 : %d (attendu 0)\n", table_inserer("note1", T_REEL, 5));
    printf("chercher age : %s (attendu trouve)\n", table_chercher("age") ? "trouve" : "absent");
    printf("chercher x   : %s (attendu absent)\n", table_chercher("x") ? "trouve" : "absent");
    table_afficher();
    return 0;
}