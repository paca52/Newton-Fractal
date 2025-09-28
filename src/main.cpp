#include <cctype>
#include <chrono>
#include <cstring>
#include <iostream>
#include <stdio.h>
#include <stdlib.h>

#define PI 3.1415926535897932
#define TAU (PI * 2)
#define SQ2 1.4142135623730950
#define SQ3 1.7320508075688772
#define PHI 1.6180339887498948

#define SX 1111
#define SY 1111

// #define SX 10200
// #define SY 10200
#define BPL ((SX * 3 + 3) & ~3)

extern "C" void drawit(double gr_r[SY * SX],
                       double gr_g[SY * SX],
                       double gr_b[SY * SX],
                       int n);

unsigned char bhdr[54] = {0x42, 0x4D, 0x36, 0x00, 0x30, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x36, 0x00, 0x00, 0x00, 0x28, 0x00, 0x00, 0x00,
    0x00, 0x04, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x01,
    0x00, 0x18, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x30, 0x00, 0x12, 0x0B, 0x00, 0x00, 0x12, 0x0B, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00};

unsigned char po[BPL];

double *gr = new double[3 * SY * SX];
double* gr_r = gr;
double* gr_g = gr + SY * SX + 1;
double* gr_b = gr + 2 * SY * SX + 1;
// double* gr_r = new double[SY * SX];
// double* gr_g = new double[SY * SX];
// double* gr_b = new double[SY * SX];

void printUsage(char *argv[]) {
    std::cout << "Usage: " << argv[0] << " <exponent>\n";
}

int main(int argc, char *argv[]) {
    FILE *o;
    int x, y, c;
    double t;
    unsigned char *p;

    int n;
    if (argc == 1) {
        n = 5;
    } else if (argc == 2) {
        int len = strlen(argv[1]);
        for (int i = 0; i < len; ++i) {
            if (isdigit(argv[1][i]) == false) {
                printUsage(argv);
                return 0;
            }
        }

        n = atoi(argv[1]);
    } else {
        printUsage(argv);
        return 0;
    }


    // auto start = std::chrono::high_resolution_clock::now();

    drawit(gr_r, gr_g, gr_b, n);

    // auto end = std::chrono::high_resolution_clock::now();
    // std::chrono::duration<double, std::milli> duration = end - start;
    // std::cout << "Execution time: " << duration.count() << " ms\n";

    p = bhdr + 2;
    *p++ = x = 54 + BPL * SY;
    *p++ = x >>= 8;
    *p++ = x >>= 8;
    *p = x >>= 8;
    p = bhdr + 18;
    *p++ = x = SX;
    *p++ = x >>= 8;
    *p++ = x >>= 8;
    *p++ = x >>= 8;
    *p++ = x = SY;
    *p++ = x >>= 8;
    *p++ = x >>= 8;
    *p = x >>= 8;

    if (!(o = fopen("newtroot.bmp", "wb"))) {
        printf("Couldn't open output file.\n");
        return 0;
    }

    fwrite(bhdr, 54, 1, o);

    for (x = SX * 3; x < BPL; ++x) {
        po[x] = 0;
    }

    // BGR order
    for (y = SY - 1; ~y; --y) {
        for (x = 0, p = po; x < SX; ++x) {
            int idx = y * SX + x;
            *p++ = (t = gr_b[idx]) <= 0 ? 0 : (t >= 1 ? 255 : t * 255);
            *p++ = (t = gr_g[idx]) <= 0 ? 0 : (t >= 1 ? 255 : t * 255);
            *p++ = (t = gr_r[idx]) <= 0 ? 0 : (t >= 1 ? 255 : t * 255);
        }
        fwrite(po, BPL, 1, o);
    }

    fclose(o);
    delete [] gr;

    return 0;
}
