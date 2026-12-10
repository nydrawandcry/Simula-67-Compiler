%{

#include <stdio.h>
  
%}

%code requires
{
  #include <string>
}

%union {
  long long ival;
  std::string* sval;
}

%locations

%define parse.error verbose
%define parse.lac full

    // -~-~-~-~-~-~-~-~-~ TOKENS & TYPES -~-~-~-~-~-~-~-~-~ //

%token WHILE FOR UNTIL STEP DO
%token IF ELSE THEN
%token BEGIN_KW END_KW
%token GOTO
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

%destructor { delete $$; } <sval>

%%
    // -~-~-~-~-~-~-~-~-~ RULES -~-~-~-~-~-~-~-~-~ //