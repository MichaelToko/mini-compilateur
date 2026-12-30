/* ==========================================================
   lexer.l : analyseur lexical du mini-compilateur (Semaine 1)
   Rôle : lire un fichier .algo et reconnaître les tokens
   ========================================================== */

/* ---------- PARTIE 1 : définitions et code C d'en-tête ---------- */

%{
/* Tout ce qui est entre %{ et %} est copié tel quel dans le C généré */
#include <stdio.h>
#include "parser.tab.h"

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
"Algorithme"   { return ALGORITHME; }
"Variables"    { return VARIABLES; }
"Debut"        { return DEBUT; }
"Fin"          { return FIN; }
"Lire"         { return LIRE; }
"Ecrire"       { return ECRIRE; }
"Entier"       { return TYPE_ENTIER; }
"Reel"         { return TYPE_REEL; }

    /* Commentaire sur une ligne : de deux barres obliques jusqu'a la fin de la ligne */
"//".*         { /* ignore */ }

    /* Commentaire en bloc, qui peut tenir sur plusieurs lignes */
"/*"([^*]|\*+[^*/])*\*+"/"   { /* ignore */ }

    /* Commentaire en bloc jamais ferme : erreur lexicale */
"/*"           { fprintf(stderr, "Ligne %d : commentaire non ferme\n", yylineno);
                 erreurs_lexicales++; }

    /* Opérateurs : "<-" fait 2 caractères, il passe avant tout "<" isolé */
"<-"           { return AFFECTATION; }
"+"            { return PLUS; }
"-"            { return MOINS; }
"*"            { return MULT; }
"/"            { return DIV; }

    /* Séparateurs */
"("            { return PAREN_OUVRANTE; }
")"            { return PAREN_FERMANTE; }
","            { return VIRGULE; }
":"            { return DEUX_POINTS; }
";"            { return POINT_VIRGULE; }

    /* Constantes numériques : "2.5" est plus long que "2", donc DECIMAL gagne */
{CHIFFRE}+"."{CHIFFRE}+                  { return DECIMAL; }
{CHIFFRE}+                               { return ENTIER; }

    /* Identifiant : une lettre, puis lettres, chiffres ou underscore */
{LETTRE}({LETTRE}|{CHIFFRE}|_)*          { return IDENTIFIANT; }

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
// Supprimé car contenu dans le parser.y