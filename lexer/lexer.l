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
int comment_start_line = 0; // строка начала комментария для вывода ошибки
bool comment_from_string = false; // комментарий между строками
%}

    //состояния и шаблоны для лексем будут тут

%x STRING
%x STRING_CONCATENATION
%x COMMENT

%%


\n                       {/* мы делаем целое ничего (newlines) */}
[ \t\r]+                 {/* мы делаем целое ничего (whitespaces) */}

        /*  -~-~-~-~-~-~-~-~-~-~-~-~-~-~ комментарии -~-~-~-~-~-~-~-~-~-~-~-~-~-~ */

"!"                             { comment_start_line = yylineno; comment_from_string = false; BEGIN(COMMENT); }
"COMMENT"                       { comment_start_line = yylineno; comment_from_string = false; BEGIN(COMMENT); }
^"% "[^\n]*                     { /* однострочный комментарий % в начале строки (Directive line) */ }

<COMMENT>[^;]+            { /* текст комментария игнорируем */ }
<COMMENT>";"              {
    /* если комментарий был начат между строками, то возвращаем состояние строки */
    if (comment_from_string) {
        BEGIN(STRING_CONCATENATION);
    } else {
        BEGIN(INITIAL);
    }
}
<COMMENT><<EOF>>          {
    fprintf(stderr, "Lexer error at line %d: unfinished comment\n", comment_start_line);
    BEGIN(INITIAL);
    return 0;
}

    /* -~-~-~-~-~-~-~-~-~-~-~-~-~-~ KEYWORDS -~-~-~-~-~-~-~-~-~-~-~-~-~-~ */

        /* -~-~-~-~-~-~-~-~-~-~-~-~ циклы -~-~-~-~-~-~-~-~-~-~-~-~ */

"WHILE"                  {}
"FOR"                    {}
"UNTIL"                  {}
"STEP"                   {}
"DO"                     {}

        /* -~-~-~-~-~-~-~-~ условные конструкции -~-~-~-~-~-~-~-~ */

"IF"                     {}
"ELSE"                   {}
"THEN"                   {}

        /* -~-~-~-~-~-~-~-~-~-~ блоки кода -~-~-~-~-~-~-~-~-~-~ */

"BEGIN"                  {}
"END"                    {}

        /* -~-~-~-~-~-~-~-~ безусловные переходы -~-~-~-~-~-~-~-~ */

"GO"                     {}
"TO"                     {}
"GOTO"                   {}

        /* -~-~-~-~-~-~-~-~-~-~- типы данных -~-~-~-~-~-~-~-~-~-~- */

"BOOLEAN"                {}
"INTEGER"                {}
"REAL"                   {}
"REF"                    {}
"CHARACTER"              {}
"TEXT"                   {}

        /* -~-~-~-~-~-~-~-~-~-~- модификаторы типов -~-~-~-~-~-~-~-~-~-~- */

"SHORT"                  {}
"LONG"                   {}

        /* -~-~-~-~-~-~-~-~- объявления и спецификации -~-~-~-~-~-~-~-~- */

"ARRAY"                  {}
"CLASS"                  {}
"SWITCH"                 {}
"PROCEDURE"              {}
"LABEL"                  {}
"EXTERNAL"               {}

        /* -~-~-~-~-~-~-~-~-~-~- передача параметров -~-~-~-~-~-~-~-~-~-~- */

"VALUE"                  {}
"NAME"                   {}

        /* -~-~-~-~-~-~-~-~-~-~ логические константы -~-~-~-~-~-~-~-~-~-~ */

"TRUE"                   {}
"FALSE"                  {}

        /* -~-~-~-~-~-~-~-~-~-~- константы ссылочные -~-~-~-~-~-~-~-~-~-~- */

"NONE"                   {}
"NOTEXT"                 {}

        /* -~-~-~-~-~-~-~-~-~-~- логические операции -~-~-~-~-~-~-~-~-~-~ */

"AND"                    {}
"OR"                     {}
"EQV"                    {}
"NOT"                    {}
"IMP"                    {}


        /* -~-~-~-~-~-~-~-~- словесные операторы сравнения -~-~-~-~-~-~-~-~ */

"=" |"EQ"                {}
">="|"GE"                {}
">" |"GT"                {}
"<="|"LE"                {}
"<" |"LT"                {}
"<>"|"NE"                {}

        /* -~-~-~-~-~-~-~-~-~- манипуляции c объектами -~-~-~-~-~-~-~-~-~- */

"THIS"                   {}
"NEW"                    {}

        /* -~-~-~-~-~-~-~-~- операции над типами объектов -~-~-~-~-~-~-~-~- */

"IN"                     {}
"IS"                     {}
"QUA"                    {}

        /* -~-~-~-~-~-~-~-~-~-~- инспекция объектов -~-~-~-~-~-~-~-~-~-~- */

"INSPECT"                {}
"WHEN"                   {}
"OTHERWISE"              {}

        /* -~-~-~-~-~-~-~- работа классов и наследование -~-~-~-~-~-~-~- */

"PROTECTED"              {}
"VIRTUAL"                {}
"HIDDEN"                 {}
"INNER"                  {}

        /* -~-~-~-~-~-~- дискретно событийное моделирование -~-~-~-~-~-~- */

"BEFORE"                 {}
"ACTIVATE"               {}
"AFTER"                  {}
"AT"                     {}
"DELAY"                  {}
"PRIOR"                  {}
"REACTIVATE"             {}

    /* -~-~-~-~-~-~-~-~-~-~-~-~ STRING LITERALS -~-~-~-~-~-~-~-~-~-~-~-~ */

\"                       {
        buffer.clear();
        BEGIN(STRING);
}


    /* -~-~-~-~-~-~-~-~-~-~-~-~-~-~ OPERATORS -~-~-~-~-~-~-~-~-~-~-~-~-~-~ */

        /* -~-~-~-~-~-~-~-~-~- сравнение ссылок -~-~-~-~-~-~-~-~-~-~- */

"=="                     {}
"=/="                    {}

        /* -~-~-~-~-~-~-~-~-~-~- присваивание и копирование -~-~-~-~-~-~-~-~-~-~- */

":="                     {}
":-"                     {}

        /* -~-~-~-~-~-~-~- арифметические операции  -~-~-~-~-~-~-~- */

"+"                      {}
"-"                      {}
"*"                      {}
"/"                      {}
"//"                     {}
"**"                     {}

        /* -~-~-~-~-~-~-~-~-~-~- разделители  -~-~-~-~-~-~-~-~-~-~- */

"("                      {}
")"                      {}
"["                      {}
"]"                      {}
";"                      {}
","                      {}
":"                      {}
"."                      {}

    /* -~-~-~-~-~-~-~-~-~-~-~-~ IDENTIFIERS  -~-~-~-~-~-~-~-~-~-~-~-~ */

[a-zA-Z][a-zA-Z0-9_]*    {
    for(char* p = yytext; *p != '\0'; p++)
    {
        *p = tolower(*p);
    }

    yylval.sval = strdup(yytext); /* освобождение памяти будет в парсере */

    /* return IDENTIFIER; */
}

    /* -~-~-~-~-~-~-~-~-~-~-~-~ NUMERIC LITERALS -~-~-~-~-~-~-~-~-~-~-~-~ */

[0-9]+                   { 
    yylval.ival = atoll(yytext);
    
    /* return INT; */
}

    /* REAL-numbers (числа с плавающей точкой) */

([0-9]+\.[0-9]+|\.[0-9]+)(&{1,2}[+-]?[0-9]+)?   {  }
[0-9]+&{1,2}[+-]?[0-9]+                         {  }

    /* -~-~-~-~-~-~-~-~-~-~-~-~ CHARACTER LITERAL -~-~-~-~-~-~-~-~-~-~-~-~ */

'''                      { /* отдельное правило для символьной константы - черточки */
    yylval.ival = '\''; /* экранирование черточки */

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

    /* -~-~-~-~-~-~-~-~-~-~-~-~ STRINGS -~-~-~-~-~-~-~-~-~-~-~-~ */

<STRING>\"\"             { buffer += '"'; }
<STRING>\"               { BEGIN(STRING_CONCATENATION); /* вдруг склейка? */ }
    /* A simple string must be contained within a single program line.
       Long strings are included as a sequence of simple strings separated by token separators */
<STRING>\n {
    fprintf(stderr, "Lexer error at line %d: newline in string (unfinished string)\n", yylineno - 1);
    BEGIN(INITIAL);
}
<STRING>[^\"\n]+         { buffer.append(yytext, yyleng); }
<STRING><<EOF>>          {
        fprintf(stderr, 
        "Lexer error at line %d: unfinished string\n",
        yylineno);

        BEGIN(INITIAL); /*ошибка незакрытой строки*/ 
}

<STRING_CONCATENATION>[ \t\r\n]+ {/* игнор белых разделителей */}
<STRING_CONCATENATION>"!"        {
    comment_start_line = yylineno;
    comment_from_string = true;
    BEGIN(COMMENT);
}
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
    /* -~-~-~-~-~-~-~-~-~-~-~-~ остаточные проверки -~-~-~-~-~-~-~-~-~-~-~-~ */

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