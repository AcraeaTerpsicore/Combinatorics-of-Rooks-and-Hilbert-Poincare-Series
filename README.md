# Hilbert Series and Switching Rook Polynomials (Wolfram Language)

This repository provides a Wolfram Language implementation of the constructions from the paper ["Switching rook polynomial of collections of cells"](https://arxiv.org/abs/2511.22346). It builds switching rook polynomials, rook numbers, and Hilbert–Poincaré series for convex collections of cells that satisfy Condition (#) or its reflection (#').

## Layout
- `src/HilbertSeries.wl` — package with all exported functions.
- `scripts/example.wls` — runnable demo using `wolframscript`.
- `reference_paper/` — source paper (ignored by Git).

## Data model
A **cell** is a pair of diagonal lattice corners: `{{x1, y1}, {x2, y2}}` with `x2 = x1 + 1`, `y2 = y1 + 1`. A **collection** is a list of such cells. Utilities assume convexity when using the Hilbert-series shortcut.

## Key functions
Load the package from the repo root:

```wolfram
Needs["HilbertSeries`", "src/HilbertSeries.wl"];
```

- `CellFromLL[{x, y}]` — build a unit cell from its lower-left corner.
- `NormalizeCollection[cells]` — sanitize and sort a collection.
- `ConditionHashQ[cells]`, `ConditionHashPrimeQ[cells]` — best-effort checks for Condition (#)/(#').
- `SwitchingRookPolynomialData[cells, Variable -> t]` — coefficients, polynomial, and rook number.
- `SwitchingRookPolynomial[cells, t]` — switching rook polynomial in variable `t`.
- `HilbertSeriesData[cells, Variable -> t, AssumeCondition -> True|False]` — returns `"hPolynomial"`, `"HilbertSeries"`, `"Dimension"`, and `"RookNumber"` using $h_{K[\mathcal{P}]}(t) = \tilde r_{\mathcal{P}}(t)$ when the Condition check passes or is assumed.
- `HilbertSeriesFunction[cells, t, opts]` — convenience wrapper returning only the Hilbert–Poincaré series.

## Running the demo
From the repo root on WSL, using the provided Windows install:

```bash
/mnt/d/Software/Wolfram\ Research/Mathematica/14.0/wolframscript.exe -script scripts/example.wls
```

The script builds a $3 \times 2$ rectangle, verifies Condition (#) (best-effort), and prints the switching rook polynomial together with the Hilbert–Poincaré series.

## Notes
- `HilbertSeriesData` skips the structural check when `AssumeCondition -> True`; otherwise it runs the built-in approximation of Condition (#)/(#').
- The switch-equivalence classes follow Algorithm 2.6 of the paper: each coefficient counts connected components of the switch graph on $k$-rook configurations.
- Component factorization is automatic: disjoint weakly connected components are detected and their switching polynomials are multiplied, avoiding cross-component configuration enumeration.
- All files are ASCII-only; `reference_paper/` is intentionally ignored by Git.

## Future extensions
- [ ] **Exact Condition checks:** replace the current best-effort `ConditionHashQ/ConditionHashPrimeQ` with a certified implementation that exhaustively enumerates inner intervals as in Theorem 4.1 (status: not started).
- [ ] **Recursive Hilbert decomposition:** add the Proposition 4.6 recursion via $\mathcal{P}', \mathcal{P}''$ and the exponent $d$ to compute Hilbert–Poincaré series without enumerating switch graphs (status: not started).
- [ ] **Classical rook polynomial:** extend the API to produce $r_{\mathcal{P}}(t)$ alongside $\tilde r_{\mathcal{P}}(t)$, using the switch graph plus the $k!$ relation on rectangles and a general counting routine for non-attacking rooks (status: not started).
- [ ] **Conjecture test harness:** implement the `TestConj` workflow from Section 2 to enumerate collections of rank $n$, compute both polynomials/regularity, and report counterexamples (status: not started).
- [ ] **Rectangular closed forms:** add fast routines for boards $\mathcal{B}_{m,n}$ using $r_{\mathcal{B}_{m,n}}(t) = \sum_{k=0}^{\min\{m,n\}} \binom{m}{k} P(n,k) t^k$ and $r_k = k! \tilde r_k$ (Proposition 2.1) to bypass graph construction (status: not started).
