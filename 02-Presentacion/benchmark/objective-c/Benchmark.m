#import <Foundation/Foundation.h>
#include <time.h>

static const int DEFAULT_BUBBLE_SIZE = 6000;
static const int DEFAULT_N_QUEENS_SIZE = 11;
static const int DEFAULT_RUNS = 5;

static double currentTimeNanos(void) {
    struct timespec time;
    clock_gettime(CLOCK_MONOTONIC, &time);
    return (double)time.tv_sec * 1000000000.0 + (double)time.tv_nsec;
}

static int *createData(int size) {
    int *values = malloc(sizeof(int) * size);
    int seed = 123456789;
    for (int i = 0; i < size; i++) {
        seed = seed * 1103515245 + 12345;
        values[i] = seed & 0x7fffffff;
    }
    return values;
}

static int *copyArray(const int *original, int size) {
    int *copy = malloc(sizeof(int) * size);
    for (int i = 0; i < size; i++) {
        copy[i] = original[i];
    }
    return copy;
}

static void bubbleSort(int *values, int size) {
    for (int i = 0; i < size - 1; i++) {
        BOOL swapped = NO;
        for (int j = 0; j < size - i - 1; j++) {
            if (values[j] > values[j + 1]) {
                int temp = values[j];
                values[j] = values[j + 1];
                values[j + 1] = temp;
                swapped = YES;
            }
        }
        if (!swapped) {
            return;
        }
    }
}

static int placeQueen(int row, int size, BOOL *columns, BOOL *diag1, BOOL *diag2) {
    if (row == size) {
        return 1;
    }

    int solutions = 0;
    for (int col = 0; col < size; col++) {
        int d1 = row - col + size - 1;
        int d2 = row + col;
        if (!columns[col] && !diag1[d1] && !diag2[d2]) {
            columns[col] = YES;
            diag1[d1] = YES;
            diag2[d2] = YES;

            solutions += placeQueen(row + 1, size, columns, diag1, diag2);

            columns[col] = NO;
            diag1[d1] = NO;
            diag2[d2] = NO;
        }
    }
    return solutions;
}

static int solveNQueens(int size) {
    BOOL *columns = calloc(size, sizeof(BOOL));
    BOOL *diag1 = calloc(size * 2 - 1, sizeof(BOOL));
    BOOL *diag2 = calloc(size * 2 - 1, sizeof(BOOL));

    int solutions = placeQueen(0, size, columns, diag1, diag2);

    free(columns);
    free(diag1);
    free(diag2);
    return solutions;
}

static void printResult(NSString *algorithm, int inputSize, int runs, double totalNanos, long long checksum) {
    double averageMillis = (totalNanos / runs) / 1000000.0;
    NSLog(@"%@ | entrada=%d | promedio=%.3f ms | checksum=%lld", algorithm, inputSize, averageMillis, checksum);
}

static void benchmarkBubbleSort(int bubbleSize, int runs) {
    int *original = createData(bubbleSize);
    double totalNanos = 0.0;
    long long checksum = 0;

    for (int run = 0; run < runs; run++) {
        int *copy = copyArray(original, bubbleSize);

        double start = currentTimeNanos();
        bubbleSort(copy, bubbleSize);
        double end = currentTimeNanos();

        totalNanos += end - start;
        checksum += (long long)copy[0] + copy[bubbleSize / 2] + copy[bubbleSize - 1];
        free(copy);
    }

    free(original);
    printResult(@"Bubble Sort", bubbleSize, runs, totalNanos, checksum);
}

static void benchmarkBacktracking(int nQueensSize, int runs) {
    double totalNanos = 0.0;
    long long checksum = 0;

    for (int run = 0; run < runs; run++) {
        double start = currentTimeNanos();
        int solutions = solveNQueens(nQueensSize);
        double end = currentTimeNanos();

        totalNanos += end - start;
        checksum += solutions;
    }

    printResult(@"Backtracking N-Reinas", nQueensSize, runs, totalNanos, checksum);
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        int bubbleSize = argc > 1 ? atoi(argv[1]) : DEFAULT_BUBBLE_SIZE;
        int nQueensSize = argc > 2 ? atoi(argv[2]) : DEFAULT_N_QUEENS_SIZE;
        int runs = argc > 3 ? atoi(argv[3]) : DEFAULT_RUNS;

        NSLog(@"Benchmark Objective-C - Bubble Sort y Backtracking");
        NSLog(@"Ejecuciones por algoritmo: %d", runs);

        benchmarkBubbleSort(bubbleSize, runs);
        benchmarkBacktracking(nQueensSize, runs);
    }
    return 0;
}
