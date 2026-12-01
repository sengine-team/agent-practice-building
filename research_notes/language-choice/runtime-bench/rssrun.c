/* rssrun FILE CMD...: fork+exec CMD, wait4, write child's ru_maxrss (KiB) to FILE, exit with child's status.
   A small static wrapper so the child's peak RSS is not inflated by a large parent (maxrss survives exec). */
#include <stdio.h>
#include <stdlib.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>
int main(int argc, char **argv) {
    pid_t pid = fork();
    if (pid == 0) { execvp(argv[2], argv + 2); _exit(127); }
    int st; struct rusage ru; wait4(pid, &st, 0, &ru);
    FILE *f = fopen(argv[1], "w"); fprintf(f, "%ld\n", ru.ru_maxrss); fclose(f);
    return WIFEXITED(st) ? WEXITSTATUS(st) : 128;
}
