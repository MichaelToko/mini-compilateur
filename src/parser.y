%{
#include <stdio.h>
int yylex(void);
void yyerror(const char *s);
extern int yylineno;
extern int erreurs_lexicales;
#include <string.h>
extern char *yytext;
%}
%define parse.error custom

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
static char message[300];

static const char *lisible(yysymbol_kind_t s) {
    const char *n = yysymbol_name(s);
    static const char *t[][2] = {
        {"POINT_VIRGULE", "point-virgule"}, {"PAREN_OUVRANTE", "'('"},
        {"PAREN_FERMANTE", "')'"}, {"DEUX_POINTS", "':'"}, {"VIRGULE", "virgule"},
        {"AFFECTATION", "'<-'"}, {"IDENTIFIANT", "nom de variable"},
        {"PLUS", "'+'"}, {"MOINS", "'-'"}, {"MULT", "'*'"}, {"DIV", "'/'"},
        {"ENTIER", "nombre entier"}, {"DECIMAL", "nombre reel"},
        {"ALGORITHME", "'Algorithme'"}, {"VARIABLES", "'Variables'"},
        {"DEBUT", "'Debut'"}, {"FIN", "'Fin'"}, {"LIRE", "'Lire'"},
        {"ECRIRE", "'Ecrire'"}, {"TYPE_ENTIER", "'Entier'"},
        {"TYPE_REEL", "'Reel'"}, {"end of file", "fin du fichier"}};
    for (size_t i = 0; i < sizeof t / sizeof t[0]; i++)
        if (strcmp(n, t[i][0]) == 0) return t[i][1];
    return n;
}

static int yyreport_syntax_error(const yypcontext_t *ctx) {
    yysymbol_kind_t attendus[8];
    int n = yypcontext_expected_tokens(ctx, attendus, 8);
    size_t k = snprintf(message, sizeof message, "Ligne %d : ", yylineno);
    for (int i = 0; i < n; i++)
        k += snprintf(message + k, sizeof message - k, "%s%s", i ? " ou " : "", lisible(attendus[i]));
    snprintf(message + k, sizeof message - k, "%s avant %s.",
             n ? " attendu" : "erreur", lisible(yypcontext_token(ctx)));
    return 0;
}

void yyerror(const char *s) {
    snprintf(message, sizeof message, "Ligne %d : %s", yylineno, s);
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "--tokens") == 0) {
        int t;
        while ((t = yylex()) != 0)
            printf("Ligne %d : %s(%s)\n", yylineno, yysymbol_name(YYTRANSLATE(t)), yytext);
        return erreurs_lexicales > 0;
    }
    int syntaxe = yyparse();
    if (syntaxe != 0)
        while (yylex() != 0) { }
    printf("Analyse lexicale : %s\n", erreurs_lexicales ? "ECHEC" : "OK");
    printf("Analyse syntaxique : %s\n", syntaxe ? "ECHEC" : "OK");
    if (syntaxe) printf("%s\n", message);
    if (syntaxe || erreurs_lexicales) {
        printf("ALGORITHME INVALIDE\n");
        return 1;
    }
    printf("ALGORITHME VALIDE\n");
    return 0;
}
