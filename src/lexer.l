/* ==========================================================
   lexer.l : analyseur lexical du mini-compilateur (Semaine 1)
   Rôle : lire un fichier .algo et reconnaître les tokens
   ========================================================== */

/* ---------- PARTIE 1 : définitions et code C d'en-tête ---------- */

%{
/* Tout ce qui est entre %{ et %} est copié tel quel dans le C généré */
#include <stdio.h>

/* Compteur global : combien de caractères interdits a-t-on rencontrés ? */
int erreurs_lexicales = 0;

/* Macro qui affiche un token au format "Ligne N : NOM(texte)".
   yylineno = numéro de ligne courant (géré par Flex)
   yytext   = le texte exact qui vient d'être reconnu */
#define TOKEN(nom) printf("Ligne %d : %s(%s)\n", yylineno, nom, yytext)
%}

/* Évite d'avoir à écrire la fonction yywrap() (fin de fichier) */
%option noyywrap
/* Flex compte lui-même les lignes dans yylineno (exigence F02) */
%option yylineno

/* Noms abrégés réutilisables dans les expressions régulières */
LETTRE   [A-Za-z]
CHIFFRE  [0-9]

%%

    /* ---------- PARTIE 2 : les règles (motif  { action }) ----------
       Flex choisit toujours le motif qui reconnaît le texte le PLUS LONG.
       À longueur égale, il prend la PREMIÈRE règle écrite.
       Les commentaires de cette partie doivent être indentés. */

    /* Mots-clés : placés AVANT IDENTIFIANT, sinon "Debut" serait un identifiant */
"Algorithme"   { TOKEN("ALGORITHME"); }
"Variables"    { TOKEN("VARIABLES"); }
"Debut"        { TOKEN("DEBUT"); }
"Fin"          { TOKEN("FIN"); }
"Lire"         { TOKEN("LIRE"); }
"Ecrire"       { TOKEN("ECRIRE"); }
"Entier"       { TOKEN("TYPE_ENTIER"); }
"Reel"         { TOKEN("TYPE_REEL"); }

    /* Commentaire sur une ligne : de deux barres obliques jusqu'a la fin de la ligne */
"//".*         { /* ignore */ }

    /* Commentaire en bloc, qui peut tenir sur plusieurs lignes */
"/*"([^*]|\*+[^*/])*\*+"/"   { /* ignore */ }

    /* Commentaire en bloc jamais ferme : erreur lexicale */
"/*"           { fprintf(stderr, "Ligne %d : commentaire non ferme\n", yylineno);
                 erreurs_lexicales++; }

    /* Opérateurs : "<-" fait 2 caractères, il passe avant tout "<" isolé */
"<-"           { TOKEN("AFFECTATION"); }
"+"            { TOKEN("PLUS"); }
"-"            { TOKEN("MOINS"); }
"*"            { TOKEN("MULT"); }
"/"            { TOKEN("DIV"); }

    /* Séparateurs */
"("            { TOKEN("PAREN_OUVRANTE"); }
")"            { TOKEN("PAREN_FERMANTE"); }
","            { TOKEN("VIRGULE"); }
":"            { TOKEN("DEUX_POINTS"); }
";"            { TOKEN("POINT_VIRGULE"); }

    /* Constantes numériques : "2.5" est plus long que "2", donc DECIMAL gagne */
{CHIFFRE}+"."{CHIFFRE}+                  { TOKEN("DECIMAL"); }
{CHIFFRE}+                               { TOKEN("ENTIER"); }

    /* Identifiant : une lettre, puis lettres, chiffres ou underscore */
{LETTRE}({LETTRE}|{CHIFFRE}|_)*          { TOKEN("IDENTIFIANT"); }

    /* Espaces et tabulations : reconnus mais ignorés (aucun affichage) */
[ \t\r]+       { /* rien à faire */ }
    /* Saut de ligne : ignoré, yylineno s'incrémente tout seul */
\n             { /* rien à faire */ }

    /* Tout autre caractère (@, =, #, ...) : erreur lexicale.
       Cette règle doit rester la DERNIÈRE, car "." accepte n'importe quel caractère. */
.              { fprintf(stderr, "Ligne %d : caractere interdit '%s'\n", yylineno, yytext);
                 erreurs_lexicales++; }

%%

/* ---------- PARTIE 3 : code C final ---------- */

int main(void) {
    yylex();    /* lance l'analyse : lit l'entrée standard jusqu'à la fin */

    /* Verdict : code de sortie 1 s'il y a eu des erreurs, 0 sinon (exigence du cahier) */
    if (erreurs_lexicales > 0) {
        printf("Analyse lexicale : ECHEC (%d erreur(s))\n", erreurs_lexicales);
        return 1;
    }
    printf("Analyse lexicale : OK\n");
    return 0;
}