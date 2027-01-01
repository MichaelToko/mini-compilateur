
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "symbol_table.h"
#include "semantic.h"

int yylex(void);
void yyerror(const char *s);

extern int yylineno;
extern int erreurs_lexicales;
extern char *yytext;

#define MAX_VARIABLES_TEMP 100

typedef struct {
    char *nom;
    int ligne;
} VariableTemp;

static VariableTemp variables_temp[MAX_VARIABLES_TEMP];
static int nb_variables_temp = 0;

static void ajouter_variable_temp(char *nom, int ligne)
{
    if (nb_variables_temp < MAX_VARIABLES_TEMP) {
        variables_temp[nb_variables_temp].nom = nom;
        variables_temp[nb_variables_temp].ligne = ligne;
        nb_variables_temp++;
    } else {
        fprintf(stderr,
                "Ligne %d : trop de variables dans une declaration.\n",
                ligne);

        erreurs_semantiques++;
        free(nom);
    }
}

static void vider_variables_temp(void)
{
    for (int i = 0; i < nb_variables_temp; i++) {
        free(variables_temp[i].nom);
    }

    nb_variables_temp = 0;
}
%}

%code requires {
    #include "symbol_table.h"
}

%union {
    struct {
        char *nom;
        int ligne;
    } ident;

    Type type;
}

%define parse.error custom

%token ALGORITHME DEBUT FIN
%token LIRE ECRIRE PAREN_OUVRANTE PAREN_FERMANTE POINT_VIRGULE
%token <ident> IDENTIFIANT
%token VARIABLES DEUX_POINTS VIRGULE TYPE_ENTIER TYPE_REEL
%token ENTIER PLUS AFFECTATION MULT DIV MOINS DECIMAL

%type <type> type expression terme facteur

%%

programme
    : ALGORITHME IDENTIFIANT declarations DEBUT liste_instructions FIN
    ;

declarations
    : VARIABLES liste_declarations
    | %empty
    ;

liste_declarations
    : liste_declarations declaration
    | declaration
    ;

declaration
    : liste_variables DEUX_POINTS type POINT_VIRGULE
      {
          for (int i = 0; i < nb_variables_temp; i++) {

              int resultat = table_inserer(
                  variables_temp[i].nom,
                  $3,
                  variables_temp[i].ligne
              );

              if (resultat == 0) {
                  fprintf(stderr,
                      "Ligne %d : variable '%s' deja declaree.\n",
                      variables_temp[i].ligne,
                      variables_temp[i].nom);

                  erreurs_semantiques++;
              }

              else if (resultat == -1) {
                  fprintf(stderr,
                      "Ligne %d : table des symboles pleine.\n",
                      variables_temp[i].ligne);

                  erreurs_semantiques++;
              }
          }

          vider_variables_temp();
      }
    ;

liste_variables
    : liste_variables VIRGULE IDENTIFIANT
      {
          ajouter_variable_temp($3.nom, $3.ligne);
      }
    | IDENTIFIANT
      {
          ajouter_variable_temp($1.nom, $1.ligne);
      }
    ;

type
    : TYPE_ENTIER { $$ = T_ENTIER; }
    | TYPE_REEL   { $$ = T_REEL; }
    ;

liste_instructions
    : liste_instructions instruction
    | %empty
    ;

instruction
    : LIRE PAREN_OUVRANTE IDENTIFIANT PAREN_FERMANTE POINT_VIRGULE
      {
          verifier_variable($3.nom, $3.ligne);
          free($3.nom);
      }

    | ECRIRE PAREN_OUVRANTE expression PAREN_FERMANTE POINT_VIRGULE
      {
          /* L'expression a déjà été vérifiée. */
      }

    | IDENTIFIANT AFFECTATION expression POINT_VIRGULE
      {
          verifier_affectation($1.nom, $1.ligne, $3);
          free($1.nom);
      }
    ;

expression
    : expression PLUS terme
      {
          if ($1 == T_ERREUR || $3 == T_ERREUR)
              $$ = T_ERREUR;
          else if ($1 == T_REEL || $3 == T_REEL)
              $$ = T_REEL;
          else
              $$ = T_ENTIER;
      }

    | expression MOINS terme
      {
          if ($1 == T_ERREUR || $3 == T_ERREUR)
              $$ = T_ERREUR;
          else if ($1 == T_REEL || $3 == T_REEL)
              $$ = T_REEL;
          else
              $$ = T_ENTIER;
      }

    | terme
      {
          $$ = $1;
      }
    ;

terme
    : terme MULT facteur
      {
          if ($1 == T_ERREUR || $3 == T_ERREUR)
              $$ = T_ERREUR;
          else if ($1 == T_REEL || $3 == T_REEL)
              $$ = T_REEL;
          else
              $$ = T_ENTIER;
      }

    | terme DIV facteur
      {
          if ($1 == T_ERREUR || $3 == T_ERREUR)
              $$ = T_ERREUR;
          else
              $$ = T_REEL;
      }

    | facteur
      {
          $$ = $1;
      }
    ;

facteur
    : PAREN_OUVRANTE expression PAREN_FERMANTE
      {
          $$ = $2;
      }

    | MOINS facteur
      {
          $$ = $2;
      }

    | DECIMAL
      {
          $$ = T_REEL;
      }

    | TYPE_ENTIER PAREN_OUVRANTE expression PAREN_FERMANTE
      {
          if ($3 == T_ERREUR)
              $$ = T_ERREUR;
          else
              $$ = T_ENTIER;
      }

    | ENTIER
      {
          $$ = T_ENTIER;
      }

    | IDENTIFIANT
      {
          $$ = verifier_variable($1.nom, $1.ligne);
          free($1.nom);
      }
    ;

%%

static char message[300];

static const char *lisible(yysymbol_kind_t s)
{
    const char *n = yysymbol_name(s);

    static const char *t[][2] = {
        {"POINT_VIRGULE", "point-virgule"},
        {"PAREN_OUVRANTE", "'('"},
        {"PAREN_FERMANTE", "')'"},
        {"DEUX_POINTS", "':'"},
        {"VIRGULE", "virgule"},
        {"AFFECTATION", "'<-'"},
        {"IDENTIFIANT", "nom de variable"},
        {"PLUS", "'+'"},
        {"MOINS", "'-'"},
        {"MULT", "'*'"},
        {"DIV", "'/'"},
        {"ENTIER", "nombre entier"},
        {"DECIMAL", "nombre reel"},
        {"ALGORITHME", "'Algorithme'"},
        {"VARIABLES", "'Variables'"},
        {"DEBUT", "'Debut'"},
        {"FIN", "'Fin'"},
        {"LIRE", "'Lire'"},
        {"ECRIRE", "'Ecrire'"},
        {"TYPE_ENTIER", "'Entier'"},
        {"TYPE_REEL", "'Reel'"},
        {"end of file", "fin du fichier"}
    };

    for (size_t i = 0; i < sizeof t / sizeof t[0]; i++)
        if (strcmp(n, t[i][0]) == 0)
            return t[i][1];

    return n;
}

static int yyreport_syntax_error(const yypcontext_t *ctx)
{
    yysymbol_kind_t attendus[8];
    int n = yypcontext_expected_tokens(ctx, attendus, 8);

    size_t k = snprintf(message, sizeof message,
                        "Ligne %d : ", yylineno);

    for (int i = 0; i < n && k < sizeof message; i++) {
        k += snprintf(message + k, sizeof message - k,
                      "%s%s",
                      i ? " ou " : "",
                      lisible(attendus[i]));
    }

    if (k < sizeof message) {
        snprintf(message + k, sizeof message - k,
                 "%s avant %s.",
                 n ? " attendu" : "erreur",
                 lisible(yypcontext_token(ctx)));
    }

    return 0;
}

void yyerror(const char *s)
{
    snprintf(message, sizeof message,
             "Ligne %d : %s", yylineno, s);
}

int main(int argc, char **argv)
{
    if (argc > 1 && strcmp(argv[1], "--tokens") == 0) {
        int t;

        while ((t = yylex()) != 0)
            printf("Ligne %d : %s(%s)\n",
                   yylineno,
                   yysymbol_name(YYTRANSLATE(t)),
                   yytext);

        return erreurs_lexicales > 0;
    }

    int syntaxe = yyparse();

    if (syntaxe != 0)
        while (yylex() != 0) { }

    printf("Analyse lexicale : %s\n",
           erreurs_lexicales ? "ECHEC" : "OK");

    printf("Analyse syntaxique : %s\n",
           syntaxe ? "ECHEC" : "OK");

    printf("Analyse semantique : %s\n",
           erreurs_semantiques ? "ECHEC" : "OK");

    if (syntaxe)
        printf("%s\n", message);

    if (syntaxe || erreurs_lexicales || erreurs_semantiques) {
        printf("ALGORITHME INVALIDE\n");
        return 1;
    }

    printf("ALGORITHME VALIDE\n");
    return 0;
}
