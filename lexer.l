%{
#include <stdio.h>

/* Compteurs */
int ligne = 1;
int erreurs = 0;

/* Affichage des tokens */
void afficher_token(const char *nom, const char *valeur) {
    printf("Ligne %d : %s(%s)\n", ligne, nom, valeur);
}
%}

/* Evite yywrap */
%option noyywrap

/* Expressions regulieres */
LETTRE   [a-zA-Z]
CHIFFRE  [0-9]
ID       {LETTRE}({LETTRE}|{CHIFFRE}|_)*
ENTIER   {CHIFFRE}+
REEL     {CHIFFRE}+"."{CHIFFRE}+
ESPACE   [ \t\r]+

%%

   /* 1. Reconnaissance des mots-cles */
"Algorithme" { afficher_token("ALGORITHME", yytext); }
"Variables"  { afficher_token("VARIABLES", yytext); }
"Debut"      { afficher_token("DEBUT", yytext); }
"Fin"        { afficher_token("FIN", yytext); }
"Entier"     { afficher_token("TYPE_ENTIER", yytext); }
"Reel"       { afficher_token("TYPE_REEL", yytext); }
"Lire"       { afficher_token("LIRE", yytext); }
"Ecrire"     { afficher_token("ECRIRE", yytext); }

   /* 2. Reconnaissance des operateurs */
"<-" { afficher_token("AFFECTATION", yytext); }
"+"  { afficher_token("PLUS", yytext); }
"-"  { afficher_token("MOINS", yytext); }
"*"  { afficher_token("MULTIPLICATION", yytext); }
"/"  { afficher_token("DIVISION", yytext); }

   /* 3. Reconnaissance des separateurs */
"(" { afficher_token("PAREN_OUVRANTE", yytext); }
")" { afficher_token("PAREN_FERMANTE", yytext); }
"," { afficher_token("VIRGULE", yytext); }
":" { afficher_token("DEUX_POINTS", yytext); }
";" { afficher_token("PV", yytext); }

   /* 4. Reconnaissance des nombres */
{REEL}   { afficher_token("REEL", yytext); }
{ENTIER} { afficher_token("ENTIER", yytext); }

   /* 5. Reconnaissancedes identifiants */
{ID} { afficher_token("IDENTIFIANT", yytext); }

   /* 6. Gestion des espaces et des lignes */
{ESPACE} { /* Ignorer les espaces */ }
\n       { ligne++; }

   /* 7. Detection des erreurs lexicales */
. {
    fprintf(stderr, "Erreur lexicale ligne %d : '%s'\n",
            ligne, yytext);
    erreurs++;
}

%%

/* 8. Fonction principale */
int main(void) {
    /* Lancer l'analyse */
    yylex();

    /* Afficher le verdict */
    if (erreurs == 0)
        printf("Analyse lexicale : OK\n");
    else
        printf("Analyse lexicale : ECHEC (%d erreurs)\n", erreurs);

    return erreurs ? 1 : 0;
}