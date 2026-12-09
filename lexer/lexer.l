%option noyywrap
%option never-interactive
%option yylineno
%option caseless

%{
#include <stdio.h>
#include <stdlib.h>
#include <string>
#include <ctype.h>
//еще чето
#include "parser.hpp"

std::string buffer;
%}

//состояния и шаблоны для лексем будут тут

%x STRING
%x STRING_CONCATENATION

COMMENT                  "COMMENT"[^;]*";"

%%


\n                       {/* мы делаем целое ничего (newlines) */}
[ \t\r]+                 {/* мы делаем целое ничего (whitespaces) */}

"!"[^\n]*                {/* комментарий вида "comment: ! до конца строки"*/}
{COMMENT}                {/* комментарий вида"COMMENT ... ;" */}
  
    // -~-~-~-~-~-~-~-~-~-~-~-~-~-~ KEYWORDS -~-~-~-~-~-~-~-~-~-~-~-~-~-~ //

        // -~-~-~-~-~-~-~-~-~-~-~-~ циклы -~-~-~-~-~-~-~-~-~-~-~-~ //

"WHILE"                  {}
"FOR"                    {}
"UNTIL"                  {}
"STEP"                   {}
"DO"                     {}

        // -~-~-~-~-~-~-~-~ условные конструкции -~-~-~-~-~-~-~-~ //

"IF"                     {}
"ELSE"                   {}
"THEN"                   {}

        // -~-~-~-~-~-~-~-~-~-~ блоки кода -~-~-~-~-~-~-~-~-~-~ //

"BEGIN"                  {}
"END"                    {}

        // -~-~-~-~-~-~-~-~ безусловные переходы -~-~-~-~-~-~-~-~ //

"GO"                     {}
"TO"                     {}
"GOTO"                   {}

        // -~-~-~-~-~-~-~-~-~-~- типы данных -~-~-~-~-~-~-~-~-~-~- //

"BOOLEAN"                {}
"INTEGER"                {}
"REAL"                   {}
"REF"                    {}
"CHARACTER"              {}
"TEXT"                   {}

        // -~-~-~-~-~-~-~-~-~-~- модификаторы типов -~-~-~-~-~-~-~-~-~-~- //

"SHORT"                  {}
"LONG"                   {}

        // -~-~-~-~-~-~-~-~- объявления и спецификации -~-~-~-~-~-~-~-~- //

"ARRAY"                  {}
"CLASS"                  {}
"SWITCH"                 {}
"PROCEDURE"              {}
"LABEL"                  {}
"EXTERNAL"               {}

        // -~-~-~-~-~-~-~-~-~-~- передача параметров -~-~-~-~-~-~-~-~-~-~- //

"VALUE"                  {}
"NAME"                   {}

        // -~-~-~-~-~-~-~-~-~-~ логические константы -~-~-~-~-~-~-~-~-~-~ //

"TRUE"                   {}
"FALSE"                  {}

        // -~-~-~-~-~-~-~-~-~-~- константы ссылочные -~-~-~-~-~-~-~-~-~-~- //

"NONE"                   {}
"NOTEXT"                 {}

        // -~-~-~-~-~-~-~-~-~-~- логические операции -~-~-~-~-~-~-~-~-~-~- //

"AND"                    {}
"OR"                     {}
"EQV"                    {}
"NOT"                    {}
"IMP"                    {}


        // -~-~-~-~-~-~-~-~- словесные операторы сравнения -~-~-~-~-~-~-~-~ //

"=" |"EQ"                {}
">="|"GE"                {}
">" |"GT"                {}
"<="|"LE"                {}
"<" |"LT"                {}
"<>"|"NE"                {}

        // -~-~-~-~-~-~-~-~-~- манипуляции c объектами -~-~-~-~-~-~-~-~-~- //

"THIS"                   {}
"NEW"                    {}

        // -~-~-~-~-~-~-~-~- операции над типами объектов -~-~-~-~-~-~-~-~- //

"IN"                     {}
"IS"                     {}
"QUA"                    {}

        // -~-~-~-~-~-~-~-~-~-~- инспекция объектов -~-~-~-~-~-~-~-~-~-~- //

"INSPECT"                {}
"WHEN"                   {}
"OTHERWISE"              {}

        // -~-~-~-~-~-~-~- работа классов и наследование -~-~-~-~-~-~-~- //

"PROTECTED"              {}
"VIRTUAL"                {}
"HIDDEN"                 {}
"INNER"                  {}

        // -~-~-~-~-~-~- дискретно событийное моделирование -~-~-~-~-~-~- //

"BEFORE"                 {}
"ACTIVATE"               {}
"AFTER"                  {}
"AT"                     {}
"DELAY"                  {}
"PRIOR"                  {}
"REACTIVATE"             {}

    // -~-~-~-~-~-~-~-~-~-~-~-~ STRING LITERALS -~-~-~-~-~-~-~-~-~-~-~-~ //

\"                       {
        buffer.clear();
        BEGIN(STRING);
}


    // -~-~-~-~-~-~-~-~-~-~-~-~-~-~ OPERATORS -~-~-~-~-~-~-~-~-~-~-~-~-~-~ //

        // -~-~-~-~-~-~-~-~-~- сравнение ссылок -~-~-~-~-~-~-~-~-~-~- //

"=="                     {}
"=/="                    {}

        // -~-~-~-~-~-~-~-~-~-~- присваивание и копирование -~-~-~-~-~-~-~-~-~-~- //

":="                     {}
":-"                     {}

        // -~-~-~-~-~-~-~- арифметические операции  -~-~-~-~-~-~-~- //

"+"                      {}
"-"                      {}
"*"                      {}
"/"                      {}
"//"                     {}
"**"                     {}

        // -~-~-~-~-~-~-~-~-~-~- разделители  -~-~-~-~-~-~-~-~-~-~- //

"("                      {}
")"                      {}
"["                      {}
"]"                      {}
";"                      {}
","                      {}
":"                      {}
"."                      {}

    // -~-~-~-~-~-~-~-~-~-~-~-~ IDENTIFIERS  -~-~-~-~-~-~-~-~-~-~-~-~ //

[a-zA-Z][a-zA-Z0-9_]*    {
    for(char* p = yytext; *p != '\0'; p++)
    {
        *p = tolower(*p);
    }

    yylval.sval = strdup(yytext); /* освобождение памяти будет в парсере */

    /* return IDENTIFIER; */
}

    // -~-~-~-~-~-~-~-~-~-~-~-~ NUMERIC LITERALS -~-~-~-~-~-~-~-~-~-~-~-~ //

[0-9]+                   { 
    yylval.ival = atoll(yytext);
    
    /* return INT; */
}

    /* тут будут REAL-numbers (числа с плавающей точкой) */

    // -~-~-~-~-~-~-~-~-~-~-~-~ CHARACTER LITERAL -~-~-~-~-~-~-~-~-~-~-~-~ //

'''                      { /* отдельное правило для символьной константы - черточки */
    yylval.ival = '\''; //экранирование черточки бля буду

    /* return CHARACTER; */
}

'![0-9]{1,3}!'           { /* запись через числовой код */
    int code = atoi(yytext + 2);
    if(code <= 255)
    {
        yylval.ival = code;
        /* return CHARACTER; */
    }
    else
    {
        fprintf(stderr, 
        "Lexer error at line %d: character code is out of range: %d\n",
        yylineno,
        code);

        exit(1);
    }
}

'[^']'                   {
    yylval.ival = yytext[1];

    /* return CHARACTER; */
}

    // -~-~-~-~-~-~-~-~-~-~-~-~ STRINGS -~-~-~-~-~-~-~-~-~-~-~-~ //

<STRING>\"\"             { buffer += '"'; }
<STRING>\"               { BEGIN(STRING_CONCATENATION); /* вдруг склейка? */ }
<STRING>\n               { buffer += '\n'; }
<STRING>[^\"\n]+         { buffer.append(yytext, yyleng); }
<STRING><<EOF>>          {
        fprintf(stderr, 
        "Lexer error at line %d: unfinished string\n",
        yylineno);

        BEGIN(INITIAL); /*ошибка незакрытой строки*/ 
}

<STRING_CONCATENATION>[ \t\r\n]+ {/* игнор белых разделителей */}
<STRING_CONCATENATION>{COMMENT}  {/* игнор комментариев */}
<STRING_CONCATENATION>\"         { BEGIN(STRING); }
<STRING_CONCATENATION>.|\n       {
        
        yyless(0);
        BEGIN(INITIAL);

        /*return TEXT; */
}
<STRING_CONCATENATION><<EOF>>    {
        BEGIN(INITIAL);

        /*return TEXT; */
}
    // -~-~-~-~-~-~-~-~-~-~-~-~ остаточные проверки -~-~-~-~-~-~-~-~-~-~-~-~ //

.                        {
    fprintf(stderr, 
        "Lexer error at line %d: unexpected symbol '%s'\n",
        yylineno,
        yytext);
}

<<EOF>>                  {
    return 0;
}

%%

//функции для работы лексера