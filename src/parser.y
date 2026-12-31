%{
#include <stdio.h>
int yylex(void);
void yyerror(const char *s);
extern int yylineno;
extern int erreurs_lexicales;
#include <string.h>
extern char *yytext;
%}
%define parse.error verbose

%token ALGORITHME DEBUT FIN
%token LIRE ECRIRE PAREN_OUVRANTE IDENTIFIANT PAREN_FERMANTE POINT_VIRGULE
%token VARIABLES DEUX_POINTS VIRGULE TYPE_ENTIER TYPE_REEL
%token ENTIER PLUS AFFECTATION MULT DIV MOINS DECIMAL
%%
programme : ALGORITHME IDENTIFIANT declarations DEBUT liste_instructions FIN
            ;
declarations : VARIABLES liste_declarations
             |%empty
             ;
liste_declarations : liste_declarations declaration
                   | declaration
                   ;
declaration : liste_variables DEUX_POINTS type POINT_VIRGULE
            ;
liste_variables : liste_variables VIRGULE IDENTIFIANT
                | IDENTIFIANT
                ;
type : TYPE_ENTIER
    | TYPE_REEL
    ;
liste_instructions : liste_instructions instruction
                    |%empty
                    ;
instruction : LIRE PAREN_OUVRANTE IDENTIFIANT PAREN_FERMANTE POINT_VIRGULE
            | ECRIRE PAREN_OUVRANTE expression PAREN_FERMANTE POINT_VIRGULE
            | IDENTIFIANT AFFECTATION expression POINT_VIRGULE
            ;
expression : expression PLUS terme
            | expression MOINS terme
            | terme
           ;
terme : terme MULT facteur
      | terme DIV facteur
      | facteur
      ;
facteur : PAREN_OUVRANTE expression PAREN_FERMANTE
        | MOINS facteur
        | DECIMAL
        | TYPE_ENTIER PAREN_OUVRANTE expression PAREN_FERMANTE
        | ENTIER
        | IDENTIFIANT
        ;
%%
void yyerror(const char *s) {
    printf("Ligne %d : %s\n", yylineno, s);
}
int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "--tokens") == 0) {
        int t;
        while ((t = yylex()) != 0)
            printf("Ligne %d : %s(%s)\n", yylineno, yysymbol_name(YYTRANSLATE(t)), yytext);
        return erreurs_lexicales > 0;
    }
    if (yyparse() == 0 && erreurs_lexicales == 0) {
        printf("Analyse syntaxique : OK\n");
        return 0;
    }
    return 1;
}