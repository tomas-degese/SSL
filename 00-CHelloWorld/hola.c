#include <stdio.h>

int main() {
    FILE *archivo;
    archivo = fopen("output.txt", "w");
    if (archivo == NULL) {
        printf("Error al abrir el archivo!\n");
        return 1;
    }
    fprintf(archivo, "Hola mundo desde VS Code hacia un archivo txt!\n");
    fclose(archivo);
    printf("El archivo output.txt ha sido generado con éxito.\n");

    return 0;
}