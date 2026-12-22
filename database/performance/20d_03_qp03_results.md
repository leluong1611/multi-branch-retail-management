# QP03 - Benchmark Results

- Dataset: PERF20D
- Invoices: 10,000
- Invoice details: 100,000
- PostgreSQL: 17

| Metric | Original | Optimized |
|---|---:|---:|
| Execution Time | 99.431 ms | 80.122 ms |
| Planning Time | 1.529 ms | 1.268 ms |
| Shared buffers hit | 1057 | 1057 |
| Output rows | 10000 | 10000 |
| HashAggregate memory | 4497 KB | 4497 KB |

- Execution time improvement: 19.42%
- Speedup: 1.24x
- Result equivalence: PASS

## Optimization

Pre-aggregate invoice details by invoice
before joining invoice information.

## Conclusion

The optimized query reduces execution time
while preserving the exact ranking results.
