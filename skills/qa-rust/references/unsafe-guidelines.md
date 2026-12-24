# Unsafe Rust Guidelines

Reference for writing, reviewing, and auditing `unsafe` code in Rust projects. Covers when unsafe
is justified, required `// SAFETY:` comment conventions, ownership invariant documentation, and an
audit checklist.

---

## Contents

- [When `unsafe` Is Justified](#when-unsafe-is-justified)
- [`// SAFETY:` Comment Convention](#safety-comment-convention)
- [Ownership Invariant Documentation](#ownership-invariant-documentation)
- [Unsafe Code Audit Checklist](#unsafe-code-audit-checklist)
- [Further Reading](#further-reading)

---

## When `unsafe` Is Justified

`unsafe` is a last resort, not a stylistic choice. Reach for it only when the Rust type system
genuinely cannot express the required invariant and all safe alternatives have been exhausted.

**Acceptable uses:**

| Use case | Example |
|---|---|
| FFI — calling C library functions | `libc`, `openssl-sys`, platform syscalls |
| Raw pointer arithmetic for performance-critical data structures | custom arena allocators, lock-free queues |
| Implementing safe abstractions over OS primitives | `std::sync::Mutex`, `std::thread` internals |
| Transmuting between types with identical memory representations | `u32` ↔ `[u8; 4]` with documented layout |
| Inline assembly for crypto or SIMD hot paths | AES-NI, AVX2 |

**Do not use `unsafe` for:**

- Bypassing borrow-checker errors that a redesign would fix
- "Convenience" (e.g., avoiding `Option` unwrapping)
- Performance optimisations that have not been profiled and shown to matter
- Sharing non-`Send` data across threads by casting away the restriction

---

## `// SAFETY:` Comment Convention

Every `unsafe` block **must** begin with a `// SAFETY:` comment that explains why the operation is
sound. The comment must be placed immediately before the `unsafe` block or expression — never
above an unrelated line.

### Format

```rust
// SAFETY: <one-sentence invariant> because <reason>.
unsafe { ... }
```

The comment must answer two questions:
1. **What contract is being upheld?** (the invariant required for soundness)
2. **Why is that contract satisfied here?** (the justification specific to this call site)

### Examples

#### Raw pointer dereference

```rust
// SAFETY: `ptr` is non-null and aligned because it was obtained from `Box::into_raw`,
// and we have exclusive ownership — no other reference to this allocation exists.
let value = unsafe { *ptr };
```

#### FFI call

```rust
// SAFETY: `buf` is a valid, non-null pointer to at least `len` initialised bytes,
// and `len` does not exceed `isize::MAX`. The C function does not retain the pointer
// after returning.
let n = unsafe { c_read(fd, buf.as_mut_ptr(), len) };
```

#### `slice::from_raw_parts`

```rust
// SAFETY: `data` was obtained from a live `Vec<u8>` whose lifetime outlives this
// slice. `len` equals the original `Vec` length so the range is within bounds, and
// `u8` has alignment 1 so no alignment requirement is violated.
let slice = unsafe { std::slice::from_raw_parts(data, len) };
```

#### `transmute` between integer and byte array

```rust
// SAFETY: `u32` and `[u8; 4]` have the same size (4 bytes) and there are no invalid
// bit patterns for either type, so every possible `u32` value produces a valid `[u8; 4]`.
let bytes: [u8; 4] = unsafe { std::mem::transmute(value) };
```

#### Inline assembly

```rust
// SAFETY: The `cpuid` instruction is available on all x86-64 targets we support
// (enforced by the `target_feature = "sse2"` cfg). The output registers are written
// before they are read, and no memory is aliased.
let result = unsafe {
    std::arch::asm!(
        "cpuid",
        inout("eax") leaf => eax,
        out("ebx") ebx,
        out("ecx") ecx,
        out("edx") edx,
    );
};
```

#### `send`/`sync` impl for a wrapper type

```rust
// SAFETY: `AtomicPtr<T>` is always `Send + Sync` when `T: Send`. Our wrapper adds
// no additional shared-mutable state, so the same reasoning applies.
unsafe impl<T: Send> Send for MyWrapper<T> {}
unsafe impl<T: Send> Sync for MyWrapper<T> {}
```

---

## Ownership Invariant Documentation

Complex unsafe data structures must document their ownership invariants in the module or type
doc comment. Use the following headings as a template:

```rust
/// # Ownership invariants
///
/// - **Allocation**: The raw pointer `self.ptr` owns the heap allocation returned by
///   the global allocator for `self.cap * mem::size_of::<T>()` bytes.
///
/// - **Initialised region**: Indices `0..self.len` contain fully initialised values of
///   type `T`. Indices `self.len..self.cap` are uninitialized and must not be read.
///
/// - **Aliasing**: No other `&T` or `&mut T` pointing into this allocation may exist
///   while a `&mut Self` is live.
///
/// - **Drop**: `drop` is responsible for running destructors on `0..self.len` and
///   then freeing the allocation. This must happen exactly once.
pub struct RawVec<T> { ... }
```

When calling `unsafe` functions on external types (e.g. C libraries), document the contract
in the wrapping safe function's doc comment:

```rust
/// Reads exactly `n` bytes from the file descriptor into `buf`.
///
/// # Safety contract (internal)
///
/// The following invariants are maintained by this function before delegating to the
/// underlying C call:
/// - `buf` has capacity ≥ `n`.
/// - `fd` is a valid open file descriptor for the duration of the call.
pub fn read_exact(fd: RawFd, buf: &mut [u8], n: usize) -> io::Result<usize> { ... }
```

---

## Unsafe Code Audit Checklist

Use this checklist whenever reviewing or self-reviewing a PR that introduces or modifies `unsafe`
blocks. Every item must have a clear answer before the change is approved.

- [ ] **`// SAFETY:` present** — Every `unsafe` block has a `// SAFETY:` comment immediately
  before it explaining the invariant and why it holds at this call site.

- [ ] **Pointer validity** — All raw pointer dereferences have been proven (in the comment) to be
  non-null, properly aligned, and within the bounds of the original allocation. No dangling
  pointers can be formed by the time of dereference.

- [ ] **Aliasing rules respected** — No two live mutable references alias the same memory. If
  multiple raw pointers into the same allocation coexist, their lifetimes and usage are
  non-overlapping and documented.

- [ ] **Ownership and lifetime correctness** — The unsafe block does not allow values to escape
  their intended lifetime (e.g., via `mem::forget`, `transmute`, or pointer casts that extend
  lifetime). Drop is called exactly once for every owned value.

- [ ] **No undefined behaviour via transmute** — All `transmute` calls are between types of equal
  size and alignment. Every possible bit pattern of the source type is a valid value of the
  destination type, OR the transmuted value is used in a way that prevents invalid patterns from
  being observed.

- [ ] **Thread safety** — Any data accessed across thread boundaries is either `Send + Sync` or
  protected by a lock. Manual `Send`/`Sync` impls are justified in comments and cover all fields
  of the type.

- [ ] **FFI contract met** — Every parameter passed to a C function satisfies the documented C
  preconditions (nullability, length, alignment, lifetime). Return values are checked before use.

- [ ] **No safe API available** — The same result cannot be achieved using safe Rust (including
  standard library abstractions, existing crates, or a modest redesign). This has been confirmed
  by the author in the PR description or commit message.

- [ ] **Minimal `unsafe` surface** — The `unsafe` block is as small as possible. The unsafe
  operation is wrapped in a safe function with a documented contract so callers do not need to
  reason about the invariants themselves.

- [ ] **Tests cover the unsafe path** — Unit or integration tests exercise the unsafe code path
  with typical, boundary, and adversarial inputs. Miri or address-sanitizer has been run if the
  change is non-trivial.

---

## Further Reading

- [The Rustonomicon](https://doc.rust-lang.org/nomicon/) — authoritative guide to unsafe Rust
- [Unsafe Code Guidelines Reference](https://rust-lang.github.io/unsafe-code-guidelines/) — formal memory model
- [`rust-clippy` `undocumented_unsafe_blocks`](https://rust-lang.github.io/rust-clippy/master/index.html#undocumented_unsafe_blocks) — lint that enforces `// SAFETY:` comments
- [Miri](https://github.com/rust-lang/miri) — interpreter for detecting UB in unsafe code
