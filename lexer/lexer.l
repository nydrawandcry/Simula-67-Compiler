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

void checkLiteralLength(int length, int str);

long long toInt(std::string number);
double toReal(std::string number);
%}

    //состояния и шаблоны для лексем будут тут

       /* -~-~-~-~-~-~-~-~-~-~-~-~ NUMBERS -~-~-~-~-~-~-~-~-~-~-~-~ */
DECIMAL_INT     [0-9][0-9_]*
RADIX_INT       (2|4|8|16)[Rr][0-9A-Fa-f][0-9A-Fa-f_]*

FRACTION        ({DECIMAL_INT})?"."{DECIMAL_INT}
EXPONENT        "&"{1,2}[+-]?{DECIMAL_INT}
REAL_NUMBER     ({FRACTION}({EXPONENT})?|({DECIMAL_INT})?{EXPONENT})

       /* -~-~-~-~-~-~-~-~-~-~-~- TEMPLATES -~-~-~-~-~-~-~-~-~-~-~- */
%x STRING
%x STRING_CONCATENATION
%x COMMENT
%x END_COMMENT

%%


\n                       {/* мы делаем целое ничего (newlines) */}
[ \t\r]+                 {/* мы делаем целое ничего (whitespaces) */}

        /*  -~-~-~-~-~-~-~-~-~-~-~-~-~-~ комментарии -~-~-~-~-~-~-~-~-~-~-~-~-~-~ */

^"% "[^\n]*              { /* однострочный комментарий % в начале строки (Directive line) */ }
"!"                      { comment_start_line = yylineno; comment_from_string = false; BEGIN(COMMENT); }
"COMMENT"                { comment_start_line = yylineno; comment_from_string = false; BEGIN(COMMENT); }

<COMMENT>[^;]+           { /* текст комментария игнорируем */ }
<COMMENT>";"             {
    /* если комментарий был начат между строками, то возвращаем состояние строки */
    if (comment_from_string) {
        BEGIN(STRING_CONCATENATION);
    } else {
        BEGIN(INITIAL);
    }
}
<COMMENT><<EOF>>         {
    fprintf(stderr, "Lexer error at line %d: unfinished comment\n", comment_start_line);
    exit(1);
}

<END_COMMENT>(";"|"WHEN"|"OTHERWISE"|"ELSE"|"END")    {
        BEGIN(INITIAL);
        yyless(0);
}
<END_COMMENT>[a-zA-Z0-9_]*                            {
        /*скип слов в комментарии */
}
<END_COMMENT>(.|\n)                                   {
        /*скип остальных символов комментария */
}
<END_COMMENT><<EOF>>                                  {
        BEGIN(INITIAL);
        return 0;
}

    /* -~-~-~-~-~-~-~-~-~-~-~-~-~-~ KEYWORDS -~-~-~-~-~-~-~-~-~-~-~-~-~-~ */

        /* -~-~-~-~-~-~-~-~-~-~-~-~ циклы -~-~-~-~-~-~-~-~-~-~-~-~ */

"WHILE"                  { return WHILE; }
"FOR"                    { return FOR; }
"UNTIL"                  { return UNTIL; }
"STEP"                   { return STEP; }
"DO"                     { return DO; }

        /* -~-~-~-~-~-~-~-~ условные конструкции -~-~-~-~-~-~-~-~ */

"IF"                     { return IF; }
"ELSE"                   { return ELSE; }
"THEN"                   { return THEN; }

        /* -~-~-~-~-~-~-~-~-~-~ блоки кода -~-~-~-~-~-~-~-~-~-~ */

"BEGIN"                  { return BEGIN_KW; }
"END"                    { BEGIN(END_COMMENT); return END_KW; }

        /* -~-~-~-~-~-~-~-~ безусловные переходы -~-~-~-~-~-~-~-~ */

"GOTO"|"GO"[ \t\r\n]+"TO"/[^a-zA-Z0-9_]   { return GOTO; }

        /* -~-~-~-~-~-~-~-~-~-~- типы данных -~-~-~-~-~-~-~-~-~-~- */

"BOOLEAN"                { return BOOLEAN; }
"INTEGER"                { return INTEGER; }
"REAL"                   { return REAL; }
"REF"                    { return REF; }
"CHARACTER"              { return CHARACTER; }
"TEXT"                   { return TEXT; }

        /* -~-~-~-~-~-~-~-~-~-~- модификаторы типов -~-~-~-~-~-~-~-~-~-~- */

"SHORT"                  { return SHORT; }
"LONG"                   { return LONG; }

        /* -~-~-~-~-~-~-~-~- объявления и спецификации -~-~-~-~-~-~-~-~- */

"ARRAY"                  { return ARRAY; }
"CLASS"                  { return CLASS; }
"SWITCH"                 { return SWITCH; }
"PROCEDURE"              { return PROCEDURE; }
"LABEL"                  { return LABEL; }
"EXTERNAL"               { return EXTERNAL; }

        /* -~-~-~-~-~-~-~-~-~-~- передача параметров -~-~-~-~-~-~-~-~-~-~- */

"VALUE"                  { return VALUE; }
"NAME"                   { return NAME; }

        /* -~-~-~-~-~-~-~-~-~-~ логические константы -~-~-~-~-~-~-~-~-~-~ */

"TRUE"                   { return TRUE; }
"FALSE"                  { return FALSE; }

        /* -~-~-~-~-~-~-~-~-~-~- константы ссылочные -~-~-~-~-~-~-~-~-~-~- */

"NONE"                   { return NONE; }
"NOTEXT"                 { return NOTEXT; }

        /* -~-~-~-~-~-~-~-~-~-~- логические операции -~-~-~-~-~-~-~-~-~-~ */


"AND"|"AND"[ \t\r\n]+"THEN"/[^a-zA-Z0-9_]   { return AND; }
"OR"|"OR"[ \t\r\n]+"ELSE"/[^a-zA-Z0-9_]     { return OR; }
"EQV"                                       { return EQV; }
"NOT"                                       { return NOT; }
"IMP"                                       { return IMP; }

        /* -~-~-~-~-~-~-~-~- словесные операторы сравнения -~-~-~-~-~-~-~-~ */

"="|"EQ"                 { return EQ; }
">="|"GE"                { return GE; }
">"|"GT"                 { return GT; }
"<="|"LE"                { return LE; }
"<"|"LT"                 { return LT; }
"<>"|"NE"                { return NE; }

        /* -~-~-~-~-~-~-~-~-~- манипуляции c объектами -~-~-~-~-~-~-~-~-~- */

"THIS"                   { return THIS; }
"NEW"                    { return NEW; }

        /* -~-~-~-~-~-~-~-~- операции над типами объектов -~-~-~-~-~-~-~-~- */

"IN"                     { return IN; }
"IS"                     { return IS; }
"QUA"                    { return QUA; }

        /* -~-~-~-~-~-~-~-~-~-~- инспекция объектов -~-~-~-~-~-~-~-~-~-~- */

"INSPECT"                { return INSPECT; }
"WHEN"                   { return WHEN; }
"OTHERWISE"              { return OTHERWISE; }

        /* -~-~-~-~-~-~-~- работа классов и наследование -~-~-~-~-~-~-~- */

"PROTECTED"              { return PROTECTED; }
"VIRTUAL"                { return VIRTUAL; }
"HIDDEN"                 { return HIDDEN; }
"INNER"                  { return INNER; }

        /* -~-~-~-~-~-~- дискретно событийное моделирование -~-~-~-~-~-~- */

"BEFORE"                 { return BEFORE; }
"ACTIVATE"               { return ACTIVATE; }
"AFTER"                  { return AFTER; }
"AT"                     { return AT; }
"DELAY"                  { return DELAY; }
"PRIOR"                  { return PRIOR; }
"REACTIVATE"             { return REACTIVATE; }

    /* -~-~-~-~-~-~-~-~-~-~-~-~ STRING LITERALS -~-~-~-~-~-~-~-~-~-~-~-~ */

\"                       {
        buffer.clear();
        BEGIN(STRING);
}


    /* -~-~-~-~-~-~-~-~-~-~-~-~-~-~ OPERATORS -~-~-~-~-~-~-~-~-~-~-~-~-~-~ */

        /* -~-~-~-~-~-~-~-~-~- сравнение ссылок -~-~-~-~-~-~-~-~-~-~- */

"=="                     { return REF_EQ; }
"=/="                    { return REF_NE; }

        /* -~-~-~-~-~-~-~-~-~-~- присваивание и копирование -~-~-~-~-~-~-~-~-~-~- */

":="                     { return ASSIGN; }
":-"                     { return REF_ASSIGN; }

        /* -~-~-~-~-~-~-~- арифметические операции  -~-~-~-~-~-~-~- */

"+"                      { return '+'; }
"-"                      { return '-'; }
"*"                      { return '*'; }
"/"                      { return '/'; }
"//"                     { return IDIV; }
"**"                     { return POW; }
"&"                      { return '&'; }

        /* -~-~-~-~-~-~-~-~-~-~- разделители  -~-~-~-~-~-~-~-~-~-~- */

"("                      { return '('; }
")"                      { return ')'; }
"["                      { return '['; }
"]"                      { return ']'; }
";"                      { return ';'; }
","                      { return ','; }
":"                      { return ':'; }
"."                      { return '.'; }

    /* -~-~-~-~-~-~-~-~-~-~-~-~ IDENTIFIERS  -~-~-~-~-~-~-~-~-~-~-~-~ */

[a-zA-Z][a-zA-Z0-9_]*    {
    checkLiteralLength(yyleng, yylineno);

    for(char* p = yytext; *p != '\0'; p++)
    {
        *p = tolower(*p);
    }

    yylval.sval = new std::string(yytext);
    return IDENTIFIER;
}

    /* -~-~-~-~-~-~-~-~-~-~-~-~ NUMERIC LITERALS -~-~-~-~-~-~-~-~-~-~-~-~ */

{REAL_NUMBER}                                 {
    checkLiteralLength(yyleng, yylineno);

    yylval.rval = toReal(yytext);
    
    return REAL_LIT;
}

({DECIMAL_INT}|{RADIX_INT})                   { 
    checkLiteralLength(yyleng, yylineno);
    
    yylval.ival = toInt(yytext);

    return INT_LIT;
}

    /* -~-~-~-~-~-~-~-~-~-~-~-~ CHARACTER LITERAL -~-~-~-~-~-~-~-~-~-~-~-~ */

'''                      {
    yylval.ival = '\'';
    return CHAR_LIT;
}

'![0-9]{1,3}!'           { /* запись через числовой код */
    int code = atoi(yytext + 2);
    if(code <= 255)
    {
        yylval.ival = code;
        return CHAR_LIT;
    }
    else
    {
        fprintf(stderr, "Lexer error at line %d: character code is out of range: %d\n", yylineno, code);
        exit(1);
    }
}

'[^'\n]'                 {
    yylval.ival = yytext[1];
    return CHAR_LIT;
}

    /* -~-~-~-~-~-~-~-~-~-~-~-~ STRINGS -~-~-~-~-~-~-~-~-~-~-~-~ */

<STRING>\"\"             { buffer += '"'; }
<STRING>\"               { BEGIN(STRING_CONCATENATION); /* вдруг склейка? */ }
    /* A simple string must be contained within a single program line.
       Long strings are included as a sequence of simple strings separated by token separators */
<STRING>\n {
    fprintf(stderr, "Lexer error at line %d: newline in string (unfinished string)\n", yylineno - 1);
    exit(1);
}
<STRING>"!"[0-9]{1,3}"!" { /*корректный iso код */
    int code = atoi(yytext + 1);
    if(code <= 255)
    {
        buffer += (char)code;
    }
    else
    {
        buffer.append(yytext, yyleng);
    } 
}
<STRING>"!"[0-9]{4,}"!"  { /*некорректный iso код (превышено колво цифр в коде (больше 3)) */
        buffer.append(yytext, yyleng); //поэтому просто добавляем содержимое как обычные символы
}
<STRING>"!"              {
        buffer += '!';
}
<STRING>[^\"!\n]+        { buffer.append(yytext, yyleng); }
<STRING><<EOF>>          {
        fprintf(stderr, 
        "Lexer error at line %d: unfinished string\n",
        yylineno);

        exit(1); /*ошибка незакрытой строки*/ 
}

<STRING_CONCATENATION>[ \t\r\n]+ {/* игнор белых разделителей */}
<STRING_CONCATENATION>("!"|"COMMENT")        {
    comment_start_line = yylineno;
    comment_from_string = true;
    BEGIN(COMMENT);
}
<STRING_CONCATENATION>\"         { BEGIN(STRING); }
<STRING_CONCATENATION>.|\n       {
        yyless(0);
        BEGIN(INITIAL);
        yylval.sval = new std::string(buffer);
        return TEXT_LIT;
}
<STRING_CONCATENATION><<EOF>>    {
        BEGIN(INITIAL);
        yylval.sval = new std::string(buffer);
        return TEXT_LIT;
}
    /* -~-~-~-~-~-~-~-~-~-~-~-~ остаточные проверки -~-~-~-~-~-~-~-~-~-~-~-~ */

.                        {
    fprintf(stderr, "Lexer error at line %d: unexpected symbol '%s'\n", yylineno, yytext);
    
    exit(1);
}

<<EOF>>                  {
    return 0;
}

%%

//функции для работы лексера
void checkLiteralLength(int length, int str)
{
    if(length > 72) /* No lexical token may consist of more than 72 characters. */
    {
        fprintf(stderr, 
        "Lexer error at line %d: literal length is out of range\n",
        str);

        exit(1);
    }
}

long long toInt(std::string number)
{
    std::erase(number, '_');
    
    int base = 10;

    size_t r = number.find('R');

    if(r == std::string::npos)
    {
        r = number.find('r');
    }

    if(r != std::string::npos)
    {
        base = std::stoi(number.substr(0,r));
        number.erase(0, r + 1);
    }

    size_t position;
    long long value = std::stoll(number, &position, base);

    if(position != number.size())
    {
        fprintf(stderr, 
        "Lexer error at line %d: invalid integer %s\n",
        yylineno, yytext);

        exit(1);
    }

    return value;
}

double toReal(std::string number)
{
    std::erase(number, '_');

    size_t expPos = number.find('&');

    if(expPos != std::string::npos)
    {
        if(number[expPos + 1] == '&')
        {
             number.erase(expPos, 1);
        }
        number[expPos] = 'e';

        if(expPos == 0)
        {
             number.insert(0, "1");   
        }
    }

    size_t position;
    double value = std::stod(number, &position);

    if (position != number.size())
    {
        fprintf(stderr, 
        "Lexer error at line %d: invalid real %s\n",
        yylineno, yytext);

        exit(1);
    }

    return value;
}