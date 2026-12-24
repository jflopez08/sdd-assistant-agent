// table_test.go — annotated table-driven test scaffold for a standard Go function.
//
// Usage:
//   1. Copy this file next to the package under test (e.g. mypackage/widget_test.go).
//   2. Replace the package declaration, import path, and function name throughout.
//   3. Add or remove table rows to cover your own cases.
//   4. Run: go test -v ./...
//
// This scaffold demonstrates:
//   • Named struct-based test tables        (section A)
//   • t.Run subtests with -v/-run filtering (section B)
//   • Error-case coverage                   (section C)
//   • t.Parallel() for concurrent subtests  (section D)
//   • Test helper with t.Helper()           (section E)

package mypackage_test // _test suffix keeps the test in its own package (black-box testing).

import (
	"errors"
	"testing"

	"github.com/example/myapp/mypackage" // TODO: replace with your import path.
)

// ── Section A: define the test table ────────────────────────────────────────
//
// Each row is a self-contained test case.  Give every row a unique, descriptive
// name — it becomes the subtest name in -v output and the -run filter key.

func TestMyFunction(t *testing.T) {
	// t.Helper() is NOT called here; it belongs inside assertion helpers (Section E).

	tests := []struct {
		name    string // human-readable case label — required, must be unique
		input   string // TODO: replace with your function's actual argument type(s)
		want    string // TODO: replace with your function's actual return type(s)
		wantErr bool   // set true when the call is expected to return a non-nil error
	}{
		// ── happy-path cases ────────────────────────────────────────────────
		{
			name:    "empty input returns empty",
			input:   "",
			want:    "",
			wantErr: false,
		},
		{
			name:    "typical input",
			input:   "hello",
			want:    "HELLO", // TODO: replace with expected output
			wantErr: false,
		},
		// ── error-case coverage (Section C) ─────────────────────────────────
		//
		// Add one row per distinct error path.  wantErr:true lets the assertion
		// check that an error was returned without caring about the exact value.
		// Use wantErrIs / wantErrAs variants (see Section C below) for sentinel
		// or typed errors.
		{
			name:    "invalid input returns error",
			input:   "INVALID",
			want:    "",   // expected output is irrelevant when an error is returned
			wantErr: true,
		},
	}

	// ── Section B: run each case as a named subtest ──────────────────────────
	//
	// t.Run creates a subtest named "<TestMyFunction>/<tt.name>".
	//   • go test -v         shows each subtest separately.
	//   • go test -run=empty runs only the "empty input" case.
	//
	for _, tt := range tests {
		tt := tt // capture loop variable — required when using t.Parallel() (Section D)
		t.Run(tt.name, func(t *testing.T) {

			// ── Section D: parallel subtests ────────────────────────────────
			//
			// t.Parallel() marks this subtest as safe to run concurrently with
			// others.  Only enable it when test cases share NO mutable state.
			// Comment it out if your function under test is not goroutine-safe.
			t.Parallel()

			// TODO: call the function under test.
			got, err := mypackage.MyFunction(tt.input)

			// ── Section C: error assertions ─────────────────────────────────
			//
			// Check whether an error was returned, matching the wantErr flag.
			if (err != nil) != tt.wantErr {
				t.Fatalf("MyFunction(%q) error = %v, wantErr %v", tt.input, err, tt.wantErr)
			}

			// Sentinel / typed error check (optional — uncomment when needed):
			//
			//   var target *mypackage.ValidationError
			//   if tt.wantErrAs && !errors.As(err, &target) {
			//       t.Fatalf("expected *ValidationError, got %T", err)
			//   }
			//
			// errors.Is check for a specific sentinel:
			//
			//   if tt.wantErrIs != nil && !errors.Is(err, tt.wantErrIs) {
			//       t.Fatalf("want err %v, got %v", tt.wantErrIs, err)
			//   }
			_ = errors.New // suppress unused-import warning while the checks above are commented out

			// Happy-path result check — skip when we expected an error.
			if !tt.wantErr {
				assertEqual(t, tt.want, got, "MyFunction(%q)", tt.input)
			}
		})
	}
}

// ── Section E: test helper ───────────────────────────────────────────────────
//
// t.Helper() marks this function as a test helper so that failures report the
// CALLER's line number rather than the line inside the helper.  Always call
// t.Helper() as the first statement of any assertion helper.

func assertEqual(t *testing.T, want, got string, msgAndArgs ...any) {
	t.Helper()
	if got != want {
		t.Errorf("want %q, got %q — %v", want, got, msgAndArgs)
	}
}
