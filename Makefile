.RECIPEPREFIX = >

compilateur: src/parser.y src/lexer.l
> bison -d -o src/parser.tab.c src/parser.y
> flex -o src/lex.yy.c src/lexer.l
> gcc src/parser.tab.c src/lex.yy.c -o compilateur

test: compilateur
> for f in tests/valides/*.algo tests/invalides/*.algo; do echo "== $$f"; ./compilateur < $$f; done; true

clean:
> rm -f compilateur src/parser.tab.c src/parser.tab.h src/lex.yy.c
