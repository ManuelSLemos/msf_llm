/*
 * vulnserver-dks  -  Servicio TCP DELIBERADAMENTE VULNERABLE
 * Solo para uso educativo en un laboratorio aislado (Docker).
 *
 * Protocolo de texto muy simple:
 *     TRUN <datos>\r\n   -> copia <datos> en un buffer de pila pequeño (strcpy)
 *     HELP              -> ayuda
 *
 * La vulnerabilidad es un stack buffer overflow clasico en strcpy().
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
#include <arpa/inet.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <sys/wait.h>

#define PORT 9999

/* Funcion vulnerable: 'vuln' solo tiene 500 bytes, strcpy no comprueba limites. */
void procesar(char *entrada) {
    char vuln[500];
    strcpy(vuln, entrada);          /* <-- DESBORDAMIENTO DE PILA */
}

void manejar_cliente(int cliente) {
    char buffer[4096];
    /* Redirigimos el socket a stdin/stdout/stderr: asi una shell (execve /bin/sh)
       o un payload interactivo hablan directamente por la conexion. */
    dup2(cliente, 0);
    dup2(cliente, 1);
    dup2(cliente, 2);

    char *bienvenida = "Bienvenido a vulnserver-dks. Comandos: TRUN <datos>, HELP\n";
    write(cliente, bienvenida, strlen(bienvenida));

    int n = recv(cliente, buffer, sizeof(buffer) - 1, 0);
    if (n <= 0) return;
    buffer[n] = '\0';
    /* quitar \r\n finales */
    while (n > 0 && (buffer[n-1] == '\n' || buffer[n-1] == '\r')) buffer[--n] = '\0';

    if (strncmp(buffer, "TRUN ", 5) == 0) {
        procesar(buffer + 5);
        char *ok = "TRUN COMPLETE\n";
        write(cliente, ok, strlen(ok));
    } else if (strncmp(buffer, "HELP", 4) == 0) {
        char *h = "Comandos disponibles:\n  TRUN <datos>\n  HELP\n";
        write(cliente, h, strlen(h));
    } else {
        char *e = "Comando no reconocido. Use HELP.\n";
        write(cliente, e, strlen(e));
    }
}

/* Gadget: contiene los bytes de 'jmp esp' (FF E4) en .text (binario no-PIE => direccion fija). */
void gadget_jmp_esp() {
    asm volatile ("jmp *%esp");
}

int main() {
    signal(SIGCHLD, SIG_IGN);                 /* evitar zombies */
    int s = socket(AF_INET, SOCK_STREAM, 0);
    int opt = 1;
    setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

    struct sockaddr_in addr;
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = INADDR_ANY;
    addr.sin_port = htons(PORT);

    if (bind(s, (struct sockaddr*)&addr, sizeof(addr)) < 0) { perror("bind"); return 1; }
    listen(s, 5);
    printf("[*] vulnserver-dks escuchando en 0.0.0.0:%d\n", PORT);
    fflush(stdout);

    while (1) {
        int c = accept(s, NULL, NULL);
        if (c < 0) continue;
        if (fork() == 0) {                    /* hijo atiende la conexion */
            close(s);
            manejar_cliente(c);
            close(c);
            _exit(0);
        }
        close(c);
    }
    return 0;
}
