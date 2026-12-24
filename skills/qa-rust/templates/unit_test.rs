// unit_test.rs — annotated unit test scaffold for a Rust module.
//
// Usage:
//   1. Copy this block into the source file you want to test (e.g. src/math.rs).
//   2. Replace the placeholder function names, types, and expected values throughout.
//   3. Run: cargo test
//      Verbose output: cargo test -- --nocapture
//      Run one case:   cargo test divide_by_zero
//
// This scaffold demonstrates:
//   • #[cfg(test)] module placement          (Section A)
//   • Arrange-Act-Assert (AAA) pattern       (Section B)
//   • Table-driven tests                     (Section C)
//   • Error-case coverage                    (Section D)
//   • Tests returning Result                 (Section E)
//   • should_panic (use sparingly)           (Section F)

// ── Section A: #[cfg(test)] module ───────────────────────────────────────────
//
// Place this module at the bottom of the file containing the code under test.
// #[cfg(test)] means this module is compiled ONLY when running `cargo test`,
// so it adds zero overhead to production builds.
//
// `use super::*` brings all items from the parent module into scope, including
// private functions and types — unit tests are allowed to see private internals.

// ─── Example production code (replace with your own) ─────────────────────────

pub fn add(a: i32, b: i32) -> i32 {
    a + b
}

pub fn divide(a: f64, b: f64) -> Option<f64> {
    if b == 0.0 {
        None
    } else {
        Some(a / b)
    }
}

pub fn parse_positive(s: &str) -> Result<u32, std::num::ParseIntError> {
    s.parse::<u32>()
}

// ─────────────────────────────────────────────────────────────────────────────

#[cfg(test)]
mod tests {
    use super::*;

    // ── Section B: Arrange-Act-Assert (AAA) pattern ──────────────────────────
    //
    // Each test follows three clearly labelled phases:
    //
    //   Arrange — set up inputs, fixtures, and mocks.
    //   Act     — call the function under test (one call per test).
    //   Assert  — verify the result against the expected value.
    //
    // Keep each test focused on a single behaviour. A test that asserts two
    // unrelated things should be split into two tests.

    #[test]
    fn add_positive_numbers() {
        // Arrange
        let a = 2;
        let b = 3;

        // Act
        let result = add(a, b);

        // Assert
        assert_eq!(result, 5, "add({a}, {b}) should equal 5");
    }

    #[test]
    fn add_with_negative_returns_zero() {
        // Arrange
        let a = -1;
        let b = 1;

        // Act
        let result = add(a, b);

        // Assert
        assert_eq!(result, 0);
    }

    // ── Section C: table-driven tests ────────────────────────────────────────
    //
    // Rust has no built-in table syntax, but a slice of tuples achieves the
    // same effect: adding a new case costs one line and all cases share the
    // same assertion logic.
    //
    // Name each tuple element — it makes assertion messages self-explanatory.

    #[test]
    fn add_table() {
        let cases: &[(i32, i32, i32)] = &[
            // (a,  b,  expected)
            (1, 2, 3),
            (0, 0, 0),
            (-5, 5, 0),
            (i32::MAX - 1, 1, i32::MAX),
        ];

        for &(a, b, expected) in cases {
            assert_eq!(
                add(a, b),
                expected,
                "add({a}, {b}) should equal {expected}"
            );
        }
    }

    // ── Section D: error-case coverage ───────────────────────────────────────
    //
    // Test every distinct failure path.  Prefer returning a Result or Option
    // over panicking — it gives callers control over error handling.
    //
    // For Option: assert is_none() / is_some() rather than unwrapping blindly.
    // For Result: assert is_err(), then optionally check the error variant.

    #[test]
    fn divide_nonzero_returns_some() {
        // Arrange
        let (a, b) = (10.0, 4.0);

        // Act
        let result = divide(a, b);

        // Assert — check Some before unwrapping
        assert!(result.is_some(), "divide({a}, {b}) should return Some");
        assert!(
            (result.unwrap() - 2.5).abs() < f64::EPSILON,
            "expected 2.5, got {:?}",
            result
        );
    }

    #[test]
    fn divide_by_zero_returns_none() {
        // Arrange
        let (a, b) = (1.0, 0.0);

        // Act
        let result = divide(a, b);

        // Assert
        assert_eq!(result, None, "dividing by zero should return None");
    }

    // ── Section E: tests that return Result ───────────────────────────────────
    //
    // Returning Result<(), E> from a test lets `?` short-circuit into a
    // clean failure message instead of a panic.  Use this style whenever the
    // function under test also returns a Result.

    #[test]
    fn parse_valid_number() -> Result<(), std::num::ParseIntError> {
        // Arrange
        let input = "42";

        // Act
        let n = parse_positive(input)?; // `?` turns Err into a test failure

        // Assert
        assert_eq!(n, 42);
        Ok(())
    }

    #[test]
    fn parse_negative_string_fails() {
        // Arrange + Act
        let result = parse_positive("-1");

        // Assert
        assert!(result.is_err(), "negative string should not parse as u32");
    }

    // ── Section F: should_panic — use sparingly ───────────────────────────────
    //
    // Reserve #[should_panic] for functions that explicitly panic by contract
    // (e.g. index out of bounds, precondition violations).  For fallible
    // operations that have a natural failure mode, return Result instead.
    //
    // Always supply the `expected` substring so a panic from an unrelated
    // location does not cause a false pass.
    //
    // #[test]
    // #[should_panic(expected = "index out of bounds")]
    // fn accessing_invalid_index_panics() {
    //     let v: Vec<i32> = vec![1, 2, 3];
    //     let _ = v[10]; // panics: index out of bounds
    // }
}
