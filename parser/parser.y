%{

#include <stdio.h>
  
%}

%union {
  long long ival;
}

%locations

%define parse.error verbose
%define parse.lac full

    // -~-~-~-~-~-~-~-~-~ TOKENS & TYPES -~-~-~-~-~-~-~-~-~ //


%%
    // -~-~-~-~-~-~-~-~-~ RULES -~-~-~-~-~-~-~-~-~ //