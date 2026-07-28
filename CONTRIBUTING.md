# contributing

Thank you for looking to contribute to the obscure tools OSS suite! A few 
recommendations for contributing are listed below.

## before you open a pull request

Open an issue first. We try to keep close alignment with the scope of 
the library, and that is much easier to settle in an issue than in a 
diff that has already been written.

## what a good pull request looks like

- One concern per pull request.
- Tests in the `…Unit` target for anything testable.
- Public API carries doc comments, including `- Complexity:` where it applies (in algorithm-centric packages).
- No new dependencies.

## running the tests

```sh
just test    # correctness
just perf    # timings, with optimization
```

Without [just](https://github.com/casey/just), the underlying commands are in
the [justfile](justfile).

## licensing

The suite is [MIT-0](https://spdx.org/licenses/MIT-0.html) — MIT with the
attribution clause removed. By contributing you license your contribution under
the same terms. If you doubt you are in position to do that (because an employer
owns the code you write on your corporate laptop, for instance), say so in the 
issue and we will think about it.
