# QP02 - Benchmark Results

- Dataset: PERF20D
- Invoices: 10,000
- Invoice details: 100,000
- Products: 100
- PostgreSQL: 17

| Metric | Original | Optimized |
|---|---:|---:|
| Execution Time | 86.975 ms | 60.254 ms |
| Planning Time | 2.248 ms | 1.587 ms |
| Shared buffers hit | 1056 | 1056 |
| Output rows | 20 | 20 |

- Execution time improvement: 30.72%
- Speedup: 1.44x
- Result equivalence: PASS

## Optimization

Pre-aggregate sales by product before joining
the product master table.

## Conclusion

The optimized query reduces execution time
while preserving the exact Top 20 result.
No additional indexes were required.
