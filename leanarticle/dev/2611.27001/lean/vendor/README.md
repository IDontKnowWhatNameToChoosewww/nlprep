# VOA source restoration

The VOA source is the public [013a799](https://github.com/Fedor-Popov/Lean_VOA/commit/013a799ca834a8a6b3afa8129e3e522025b3f45c)
base plus the complete [compatibility patch](voa-compat.patch).
From the repository root, run:

```sh
python3 tools/restore_voa.py
```

The script fetches the exact public base into `vendor/VOA`, checks the patch
SHA256, applies it, and verifies the complete patched Git tree against
[VOA.lock.json](VOA.lock.json). No private source bundle is required.
The checkout stays at the public base with the patch staged; its tree, rather
than a newly invented commit ID, identifies the restored compatibility source.
Do not discard these staged changes.

The patch changes 383 Lean files to restore compatibility with the pinned
Lean/Mathlib environment. It is not just the original one-line import edit.
The historical `compatibility_commit` identifies the previously checked tree;
it is not an upstream revision readers need to fetch. Historical bundle and
cache fields in the lock retain provenance, not additional download requirements.
The historical `P_proved` field is not the current theorem's proof status.

## Caches

Lean caches must match the pinned toolchain and the sources from which they
were compiled. A cache built from unmodified VOA v1.0.5 does not establish
that the patched sources elaborate. The previously accepted VOA cache was
compiled from the patched source, not unmodified v1.0.5.
