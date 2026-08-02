public class Benchmark {
    private static final int DEFAULT_BUBBLE_SIZE = 6_000;
    private static final int DEFAULT_N_QUEENS_SIZE = 11;
    private static final int DEFAULT_RUNS = 10;

    public static void main(String[] args) {
        int bubbleSize = args.length > 0 ? Integer.parseInt(args[0]) : DEFAULT_BUBBLE_SIZE;
        int nQueensSize = args.length > 1 ? Integer.parseInt(args[1]) : DEFAULT_N_QUEENS_SIZE;
        int runs = args.length > 2 ? Integer.parseInt(args[2]) : DEFAULT_RUNS;

        System.out.println("Benchmark Java - Bubble Sort y Backtracking");
        System.out.println("Ejecuciones por algoritmo: " + runs);

        benchmarkBubbleSort(bubbleSize, runs);
        benchmarkBacktracking(nQueensSize, runs);
    }

    private static void benchmarkBubbleSort(int bubbleSize, int runs) {
        int[] original = createData(bubbleSize);
        long totalNanos = 0;
        long checksum = 0;

        for (int run = 0; run < runs; run++) {
            int[] copy = copyArray(original);

            long start = System.nanoTime();
            bubbleSort(copy);
            long end = System.nanoTime();

            totalNanos += end - start;
            checksum += (long) copy[0] + copy[copy.length / 2] + copy[copy.length - 1];
        }

        printResult("Bubble Sort", bubbleSize, runs, totalNanos, checksum);
    }

    private static void benchmarkBacktracking(int nQueensSize, int runs) {
        long totalNanos = 0;
        long checksum = 0;

        for (int run = 0; run < runs; run++) {
            long start = System.nanoTime();
            int solutions = solveNQueens(nQueensSize);
            long end = System.nanoTime();

            totalNanos += end - start;
            checksum += solutions;
        }

        printResult("Backtracking N-Reinas", nQueensSize, runs, totalNanos, checksum);
    }

    private static void bubbleSort(int[] values) {
        for (int i = 0; i < values.length - 1; i++) {
            boolean swapped = false;
            for (int j = 0; j < values.length - i - 1; j++) {
                if (values[j] > values[j + 1]) {
                    int temp = values[j];
                    values[j] = values[j + 1];
                    values[j + 1] = temp;
                    swapped = true;
                }
            }
            if (!swapped) {
                return;
            }
        }
    }

    private static int solveNQueens(int size) {
        boolean[] columns = new boolean[size];
        boolean[] diag1 = new boolean[size * 2 - 1];
        boolean[] diag2 = new boolean[size * 2 - 1];
        return placeQueen(0, size, columns, diag1, diag2);
    }

    private static int placeQueen(int row, int size, boolean[] columns, boolean[] diag1, boolean[] diag2) {
        if (row == size) {
            return 1;
        }

        int solutions = 0;
        for (int col = 0; col < size; col++) {
            int d1 = row - col + size - 1;
            int d2 = row + col;
            if (!columns[col] && !diag1[d1] && !diag2[d2]) {
                columns[col] = true;
                diag1[d1] = true;
                diag2[d2] = true;

                solutions += placeQueen(row + 1, size, columns, diag1, diag2);

                columns[col] = false;
                diag1[d1] = false;
                diag2[d2] = false;
            }
        }
        return solutions;
    }
// https://www.javatips.net/api/jgap_3.6.2_full-master/jgap_3.6.2_full/src/org/jgap/util/randomLCG.java
    private static int[] createData(int size) {
        int[] values = new int[size];
        int seed = 123456789;
        for (int i = 0; i < size; i++) {
            seed = seed * 1103515245 + 12345;
            values[i] = seed & 0x7fffffff;
        }
        return values;
    }

    private static int[] copyArray(int[] original) {
        int[] copy = new int[original.length];
        for (int i = 0; i < original.length; i++) {
            copy[i] = original[i];
        }
        return copy;
    }

    private static void printResult(String algorithm, int inputSize, int runs, long totalNanos, long checksum) {
        double averageMillis = (totalNanos / (double) runs) / 1_000_000.0;
        System.out.printf("%s | entrada=%d | promedio=%.3f ms | checksum=%d%n", algorithm, inputSize, averageMillis, checksum);
    }
}
