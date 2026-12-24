// criterion_bench.rs — annotated Criterion benchmark scaffold for a Rust crate.
//
// Usage:
//   1. Add Criterion to your Cargo.toml:
//
//        [dev-dependencies]
//        criterion = { version = "0.5", features = ["html_reports"] }
//
//        [[bench]]
//        name = "my_benchmark"   # matches the filename under benches/
//        harness = false         # required — disables the default libtest harness
//
//   2. Place this file at benches/my_benchmark.rs (rename as appropriate).
//   3. Replace placeholder function names, types, and logic throughout.
//   4. Run: cargo bench
//      Single benchmark: cargo bench -- process_items
//      Save baseline:    cargo bench -- --save-baseline before_change
//      Compare:          cargo bench -- --baseline before_change
//
// This scaffold demonstrates:
//   • Basic benchmark function                  (Section A)
//   • black_box — preventing dead-code elision  (Section B)
//   • Parameterised / batch benchmarks          (Section C)
//   • Throughput measurement                    (Section D)
//   • criterion_group! and criterion_main!      (Section E)

use criterion::{black_box, criterion_group, criterion_main, BenchmarkId, Criterion, Throughput};

// ─── Example production functions (replace with your own) ─────────────────────

/// Sums every element in a slice.
pub fn sum_slice(data: &[u64]) -> u64 {
    data.iter().sum()
}

/// Encodes a byte slice as a hex string.
pub fn to_hex(data: &[u8]) -> String {
    data.iter().map(|b| format!("{b:02x}")).collect()
}

// ─────────────────────────────────────────────────────────────────────────────

// ── Section A: basic benchmark function ──────────────────────────────────────
//
// A benchmark function receives a `&mut Criterion` argument.
// Call `c.bench_function("name", |b| b.iter(|| …))` to register one benchmark.
//
// `b.iter` runs the closure thousands of times and measures wall time.
// Return the result from the closure (or wrap it with `black_box`) so the
// compiler cannot prove the work is unused and optimise it away entirely.

fn bench_sum_small(c: &mut Criterion) {
    // Arrange — create the input once, outside the timed loop.
    let data: Vec<u64> = (0..100).collect();

    c.bench_function("sum_slice/100", |b| {
        // ── Section B: black_box ─────────────────────────────────────────────
        //
        // `black_box(x)` is an identity function that tells the compiler it
        // cannot reason about `x`'s value.  Use it on:
        //
        //   • Inputs  — prevents the compiler from constant-folding the call.
        //   • Outputs — prevents the compiler from eliding work whose result
        //               is never used.
        //
        // Rule of thumb: wrap the input AND the return value.

        b.iter(|| {
            let result = sum_slice(black_box(&data)); // wrap input
            black_box(result) // wrap output
        })
    });
}

// ── Section C: parameterised benchmarks ──────────────────────────────────────
//
// `BenchmarkId::new("label", parameter)` creates a unique ID for each
// input size so Criterion can plot them on the same chart and compare
// scaling behaviour.
//
// Use this whenever you want to benchmark the same function at multiple
// input sizes to understand how it scales (O(n), O(n log n), etc.).

fn bench_sum_sizes(c: &mut Criterion) {
    let mut group = c.benchmark_group("sum_slice");

    for size in [64_u64, 256, 1_024, 4_096, 16_384] {
        let data: Vec<u64> = (0..size).collect();

        // ── Section D: throughput measurement ────────────────────────────────
        //
        // `group.throughput(Throughput::Elements(n))` tells Criterion how many
        // logical units of work each iteration processes.  The report then shows
        // "elements/second" in addition to raw latency, making it easy to
        // compare different implementations or input sizes on equal footing.
        //
        // Common Throughput variants:
        //   Throughput::Elements(n)  — logical items processed (rows, records…)
        //   Throughput::Bytes(n)     — raw bytes processed (useful for I/O, hashing)
        //
        // Set throughput BEFORE calling bench_with_input so Criterion picks it up.

        group.throughput(Throughput::Elements(size));

        group.bench_with_input(BenchmarkId::new("vec", size), &data, |b, data| {
            b.iter(|| black_box(sum_slice(black_box(data))))
        });
    }

    group.finish(); // flush the group — always call finish() explicitly
}

// Bytes-based throughput example — useful for encoding / hashing / I/O functions.
fn bench_hex_encoding(c: &mut Criterion) {
    let mut group = c.benchmark_group("to_hex");

    for size in [64_usize, 256, 1_024] {
        let data: Vec<u8> = (0..size as u8).cycle().take(size).collect();

        group.throughput(Throughput::Bytes(size as u64)); // bytes per iteration

        group.bench_with_input(BenchmarkId::new("bytes", size), &data, |b, data| {
            b.iter(|| black_box(to_hex(black_box(data))))
        });
    }

    group.finish();
}

// ── Section E: criterion_group! and criterion_main! ───────────────────────────
//
// criterion_group!(group_name, fn1, fn2, …) collects one or more benchmark
// functions into a named group.  You can have multiple groups.
//
// criterion_main!(group1, group2, …) generates the `main` entry point that
// runs every registered group.  This replaces the default libtest harness
// (which is why `harness = false` is required in Cargo.toml).
//
// Naming convention: keep group names short and descriptive; they appear in
// the HTML report's directory structure under target/criterion/.

criterion_group!(
    basic_benches,        // group name
    bench_sum_small,      // basic benchmark (Section A)
);

criterion_group!(
    scaling_benches,      // group name
    bench_sum_sizes,      // parameterised + throughput (Sections C & D)
    bench_hex_encoding,   // bytes throughput example (Section D)
);

criterion_main!(basic_benches, scaling_benches);
