%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
extern char *yytext;
extern int yylineno;
extern FILE *yyin;
extern int yylex(void);
extern void yyerror(char *s);
void declarar(char *id);
void usar(char *id);
char *tabla[100];
int cantidad=0;
int errores=0;
%}
%union{
   char* cadena;
   int num;
}
%token INICIO FIN LEER ESCRIBIR ASIGNACION PYCOMA COMA SUMA RESTA PARENIZQUIERDO PARENDERECHO
%token <cadena> ID
%token <num> CONSTANTE
%%
programa: INICIO sentencias FIN
;
sentencias: sentencias sentencia
|sentencia
;
sentencia: ID ASIGNACION expresion PYCOMA {declarar($1);}
|LEER PARENIZQUIERDO identificadores PARENDERECHO PYCOMA
|ESCRIBIR PARENIZQUIERDO expresiones PARENDERECHO PYCOMA
;
identificadores: identificadores COMA ID {declarar($3);}
|ID {declarar($1);}
;
expresiones: expresiones COMA expresion
|expresion
;
expresion: primaria
|expresion operadorAditivo primaria
;
primaria: ID {usar($1);}
|CONSTANTE
|PARENIZQUIERDO expresion PARENDERECHO
;
operadorAditivo: SUMA
|RESTA
;
%%
int main(int argc, char *argv[]) {
  if(argc<2) {
    printf("Uso: micro archivo.m\n");
    return 1;
  }
  yyin=fopen(argv[1],"r");
  if(yyin==NULL) {
    printf("No se pudo abrir %s\n",argv[1]);
    return 1;
  }
  if(yyparse()==0 && errores==0)
    printf("Programa correcto\n");
  else
    printf("El programa tiene errores\n");
  fclose(yyin);
  return 0;
}
void yyerror (char *s){
printf ("Error sintactico en linea %d: no se esperaba '%s'\n",yylineno,yytext);
}
int existe(char *id) {
  int i;
  for(i=0;i<cantidad;i++)
    if(strcmp(tabla[i],id)==0)
      return 1;
  return 0;
}
/* rutina semantica 1 */
void declarar(char *id) {
  if(strlen(id)>32) {
    printf("Error semantico en linea %d: el identificador '%s' supera los 32 caracteres\n",yylineno,id);
    errores++;
  }
  else if(!existe(id)) {
    tabla[cantidad]=id;
    cantidad++;
  }
}
/* rutina semantica 2 */
void usar(char *id) {
  if(!existe(id)) {
    printf("Error semantico en linea %d: la variable '%s' no tiene un valor asignado\n",yylineno,id);
    errores++;
  }
}
int yywrap()  {
  return 1;
}
