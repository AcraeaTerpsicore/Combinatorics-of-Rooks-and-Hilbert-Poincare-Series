# Formulas referenced in the code

- **Hilbert function and series:** For a graded algebra $R/I$, $
  \mathrm{HP}_{R/I}(t) = \sum_{k \ge 0} \dim_K (R/I)_k \, t^k$ and there is a unique $h$-polynomial with $\mathrm{HP}_{R/I}(t) = \dfrac{h(t)}{(1 - t)^d}$ where $d = \dim R/I$.
- **Switching rook polynomial:** $\tilde r_{\mathcal{P}}(t) = \sum_{j=0}^{r(\mathcal{P})} \tilde r_j(\mathcal{P}) t^j$, where $\tilde r_j(\mathcal{P})$ counts switch-equivalence classes of $j$ non-attacking rooks. Each $\tilde r_j$ equals the number of connected components of the switch graph on $j$-rook configurations.
- **Main identification (Theorem 4.1):** If a convex collection of cells $\mathcal{P}$ satisfies Condition (#) or Condition ($\#'$), then $h_{K[\mathcal{P}]}(t) = \tilde r_{\mathcal{P}}(t)$ and $\operatorname{reg}(K[\mathcal{P}]) = r(\mathcal{P})$.
- **Hilbert–Poincaré series in code:** Using the previous identity and $d = |V(\mathcal{P})| - |\mathcal{P}|$, the implementation returns
  $$\mathrm{HP}_{K[\mathcal{P}]}(t) = \frac{\tilde r_{\mathcal{P}}(t)}{(1 - t)^d}.$$
- **Condition (#) multiplicativity remark:** For weakly connected components $\mathcal{P}_i$, both $\mathrm{HP}_{K[\mathcal{P}] }(t)$ and $\tilde r_{\mathcal{P}}(t)$ factor as the product over $\mathcal{P}_i$, which is used implicitly when building rook configurations componentwise.
