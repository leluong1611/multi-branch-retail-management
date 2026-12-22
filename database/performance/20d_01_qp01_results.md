# QP01 - Benchmark Results

- Dataset: 10,000 invoices
- Invoice details: 100,000
- PostgreSQL: 17
- work_mem: 32MB

| Metric | Original | Optimized |
|---|---:|---:|
| Execution Time | 373.019 ms | 52.262 ms |
| Output rows | 65 | 65 |
| Shared buffers hit | 1054 | 1054 |
| Sort memory | 9323 KB | 775 KB |

- Improvement: 85.99%
- Speedup: 7.14x
- Result equivalence: PASS

Conclusion: Pre-aggregation by invoice reduces
the number of rows entering final grouping.
