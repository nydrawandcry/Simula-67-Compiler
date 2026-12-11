%{

#include <stdio.h>
#include <iostream>
#include <string>

extern int yylex();
void yyerror(const char *s);
%}

%union {
  long long ival;
  double rval;
  std::string* sval;
}

%locations
%error-verbose

    // -~-~-~-~-~-~-~-~-~ TOKENS & TYPES -~-~-~-~-~-~-~-~-~ //

%token WHILE FOR UNTIL STEP DO
%token IF ELSE THEN
%token BEGIN_KW END_KW
%token GOTO GO TO
%token BOOLEAN INTEGER REAL REF CHARACTER TEXT
%token SHORT LONG
%token ARRAY CLASS SWITCH PROCEDURE LABEL EXTERNAL
%token VALUE NAME
%token TRUE FALSE
%token NONE NOTEXT
%token AND OR EQV NOT IMP
%token EQ GE GT LE LT NE
%token THIS NEW
%token IN IS QUA
%token INSPECT WHEN OTHERWISE
%token PROTECTED VIRTUAL HIDDEN INNER
%token BEFORE ACTIVATE AFTER AT DELAY PRIOR REACTIVATE
%token REF_EQ REF_NE
%token ASSIGN REF_ASSIGN
%token IDIV POW

%token <sval> IDENTIFIER TEXT_LIT
%token <ival> CHAR_LIT INT_LIT
%token <rval> REAL_LIT LONG_REAL_LIT

 // от менее приоритетных к более

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%left OR_ELSE
%left AND_THEN
%left EQV
%left IMP
%left OR
%left AND
%right NOT
%nonassoc EQ NE LT LE GT GE REF_EQ REF_NE IS IN
%left '&'
%left '+' '-'
%left '*' '/' IDIV
%right UPLUS UMINUS
%left POW

%%
    // -~-~-~-~-~-~-~-~-~ RULES -~-~-~-~-~-~-~-~-~ //

/* (6.2)
   считаем что вся программа в одном файле поэтому не учитываем external */
program
    : block opt_semi
    ;

opt_semi
    : /* empty */
    | ';'
    ;

/* 4.9 - 4.11
   сначала идут все объявления, если они есть
   затем стейтменты */
block
    : BEGIN_KW stmt_list END_KW
    | BEGIN_KW decl_list ';' stmt_list END_KW
    ;

decl_list
    : decl
    | decl_list ';' decl
    ;

stmt_list
    : stmt
    | stmt_list ';' stmt
    ;

/* все кроме external */
decl
    : var_decl
    | array_decl
    | switch_decl
    | proc_decl
    | class_decl
    ;

type
    : BOOLEAN
    | INTEGER
    | SHORT INTEGER
    | REAL
    | LONG REAL
    | CHARACTER
    | TEXT
    | REF '(' IDENTIFIER ')'
    ;

var_decl
    : type id_list
    ;

// объявление переменных (5.1)
id_list
    : IDENTIFIER
    | id_list ',' IDENTIFIER
    ;

/* TYPE ARRAY a, b(1:10, 1:20); (два двумерных массива) (5.2)
   если тип не указан массив считается REAL. */
array_decl
    : type ARRAY array_segment_list
    | ARRAY array_segment_list
    ;

array_segment_list
    : array_segment
    | array_segment_list ',' array_segment
    ;

array_segment
    : id_list '(' bound_pair_list ')'
    ;

bound_pair_list
    : bound_pair
    | bound_pair_list ',' bound_pair
    ;

bound_pair
    : expr ':' expr
    ;

// (5.3)
switch_decl
    : SWITCH IDENTIFIER ASSIGN arg_list
    ;

/* (5.4) объявление процедуры / функции
   типы параметров пишутся после ';' */
proc_decl
    : type PROCEDURE IDENTIFIER opt_formal_params ';' opt_param_specs stmt
    | PROCEDURE IDENTIFIER opt_formal_params ';' opt_param_specs stmt
    ;

opt_formal_params
    : /* empty */
    | '(' id_list ')'
    ;

opt_param_specs
    : /* empty */
    | opt_param_specs param_spec ';'
    ;

// 5.4
param_spec
    : type id_list
    | VALUE id_list
    | NAME id_list
    | ARRAY id_list
    | type ARRAY id_list
    | PROCEDURE id_list
    | type PROCEDURE id_list
    | LABEL id_list
    | SWITCH id_list
    ;

/* (5.5) объявление класса и одиночного наследования
   main-part = class id [ (params); [specs;] ] ; [protection;] [virtual:] body
   параметры после имени класса - параметры конструктора
   stmt - код конструктора */
class_decl
    : CLASS IDENTIFIER opt_formal_params ';' opt_param_specs opt_protection_part opt_virtual_part stmt
    | IDENTIFIER CLASS IDENTIFIER opt_formal_params ';' opt_param_specs opt_protection_part opt_virtual_part stmt
    ;

/* (5.5.1) доступ к полям класса (HIDDEN, PROTECTED) */
opt_protection_part
    : /* empty */
    | opt_protection_part protection_spec ';'
    ;

/* hidden - отдельно может писаться только в подклассе? чтобы скрыть протектед поле родителя от дальнейший потомков
   protected - закрывает доступ извне, разрешает в самом классе и потомках
   hidden protected - нельзя снаружи и внутри */
protection_spec
    : HIDDEN id_list
    | PROTECTED id_list
    | HIDDEN PROTECTED id_list
    | PROTECTED HIDDEN id_list
    ;

/* (5.5.3) виртуальные процедуры и метки (VIRTUAL: PROCEDURE draw;)
   ! может использоваться для объявления абстрактного метода (класс сможет использовать метод, метод при этом без реализации)
   ! может использоваться для переопределения метода
        допустим переменная класса shape указывает на объект circle
        вызов метода show, который есть и в shape и в circle, вызовет метод из shape
        а если использовать virtual, вызовется метод из circle*/
opt_virtual_part
    : /* empty */
    | VIRTUAL ':' virtual_spec_list
    ;

virtual_spec_list
    : virtual_spec ';'
    | virtual_spec_list virtual_spec ';'
    ;

// процедуры и метки
// метки аналогично с процедурами, виртуал помогает для абстракции и переопределения
virtual_spec
    : PROCEDURE id_list
    | type PROCEDURE id_list
    | LABEL id_list
    | SWITCH id_list
    ;

stmt
    : /* empty (dummy) */
    | block
    | if_stmt
    | while_stmt
    | for_stmt
    | GOTO expr
    | GO TO expr
    | IDENTIFIER ':' stmt
    | assign_stmt
    | postfix_expr
    ;

if_stmt
    : IF expr THEN stmt %prec LOWER_THAN_ELSE
    | IF expr THEN stmt ELSE stmt
    ;

/* (4.3) Цикл WHILE */
while_stmt
    : WHILE expr DO stmt
    ;

/* (4.4) Цикл FOR */
for_stmt
    : FOR IDENTIFIER ASSIGN for_list DO stmt
    | FOR IDENTIFIER REF_ASSIGN ref_for_list DO stmt
    ;

for_list
    : for_element
    | for_list ',' for_element
    ; 

for_element
    : expr
    | expr WHILE expr
    | expr STEP expr UNTIL expr
    ; 

ref_for_list
    : ref_for_element
    | ref_for_list ',' ref_for_element  
    ; 

ref_for_element
    : expr
    | expr WHILE expr
    ;

assign_stmt
    : value_assign
    | ref_assign
    ;

value_assign
    : postfix_expr ASSIGN expr
    | postfix_expr ASSIGN value_assign
    ;

ref_assign
    : postfix_expr REF_ASSIGN expr
    | postfix_expr REF_ASSIGN ref_assign
    ;

/* (3) Выражения */
expr
    : simple_expr
    | IF expr THEN simple_expr ELSE expr
    ;

simple_expr
    : postfix_expr

    | simple_expr '+' simple_expr
    | simple_expr '-' simple_expr
    | simple_expr '*' simple_expr
    | simple_expr '/' simple_expr
    | simple_expr IDIV simple_expr
    | simple_expr POW simple_expr

    | '+' simple_expr %prec UPLUS
    | '-' simple_expr %prec UMINUS

    | simple_expr EQ simple_expr
    | simple_expr NE simple_expr
    | simple_expr LT simple_expr
    | simple_expr LE simple_expr
    | simple_expr GT simple_expr
    | simple_expr GE simple_expr

    | simple_expr REF_EQ simple_expr
    | simple_expr REF_NE simple_expr

    | simple_expr AND simple_expr
    | simple_expr AND THEN simple_expr %prec AND_THEN
    | simple_expr OR simple_expr
    | simple_expr OR ELSE simple_expr %prec OR_ELSE
    | simple_expr IMP simple_expr
    | simple_expr EQV simple_expr
    | NOT simple_expr

    | simple_expr '&' simple_expr

    | simple_expr IS IDENTIFIER %prec IS
    | simple_expr IN IDENTIFIER %prec IN
    ;

postfix_expr
    : primary_expr
    | IDENTIFIER '(' opt_arg_list ')'
    | postfix_expr '.' IDENTIFIER
    | postfix_expr '.' IDENTIFIER '(' opt_arg_list ')'
    | postfix_expr QUA IDENTIFIER
    ;

primary_expr
    : IDENTIFIER
    | INT_LIT
    | REAL_LIT
    | LONG_REAL_LIT
    | CHAR_LIT
    | TEXT_LIT
    | TRUE
    | FALSE
    | NONE
    | NOTEXT
    | '(' expr ')'
    | NEW IDENTIFIER
    | NEW IDENTIFIER '(' opt_arg_list ')'
    | THIS IDENTIFIER
    ;

arg_list
    : expr
    | arg_list ',' expr
    ;

opt_arg_list
    : /* empty */
    | arg_list
    ;
%%

void yyerror(const char *s)
{
    std::cerr << "Syntax error at line " << yylloc.first_line << ": " << s << std::endl;
}