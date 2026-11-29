# Moonshine Conjecture in Lean

A Lean formalization of the celebrated Moonshine conjecture:

> There is a vertex operator algebra with graded character `j(τ) - 744` and automorphism group isomorphic to the Monster group.

The final Lean theorem is `MoonshineMinimal.moonshineConjecture`:

```lean
theorem moonshineConjecture :
    ∃ e : VOA.Aut Vnat ≃* MonsterGroup,
      char Vnat = fun τ => VOA.jInvariant τ - 744
```

## Reproduce

Restore the public VOA base and the included compatibility patch:

```sh
python3 tools/restore_voa.py
lake build
```

Use matching caches to avoid rebuilding large dependencies. See
[vendor/README.md](vendor/README.md) for source and cache requirements.

## Dependencies

- [Lean and Lake](https://github.com/leanprover/lean4/releases/tag/v4.35.0-rc3): `4.35.0-rc3`
- [Mathlib](https://github.com/leanprover-community/mathlib4/commit/b63f6e8a68d220e3b3bc4f3792bb53650d375f24): `b63f6e8a`
- [CFSG](https://github.com/AxiomMath/CFSG/commit/69cb972f587a3ecc035e092253167ff2e303c962): `69cb972f`
- [VOA](https://github.com/Fedor-Popov/Lean_VOA/commit/013a799ca834a8a6b3afa8129e3e522025b3f45c): `013a799`
- [TauCeti](https://github.com/TauCetiProject/TauCeti/commit/6e0c6acab5f4c6f42e5f5bab9bd5e4e84f74c380): `6e0c6aca`
- Linux x86_64

Full dependency revisions are pinned in the Lake configuration and source lock.
