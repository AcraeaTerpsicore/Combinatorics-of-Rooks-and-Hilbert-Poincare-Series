# Test Summary

- Ran `/mnt/d/Software/Wolfram\ Research/Mathematica/14.0/wolframscript.exe -script scripts/example.wls`.
  - Verified Condition (#) check returned `True` for the $3 \times 2$ rectangle sample.
  - Switching rook polynomial output: $1 + 6t + 3t^2$ with rook number $2$.
  - Hilbert–Poincaré series output: $\dfrac{1 + 6t + 3t^2}{(1 - t)^6}$ (dimension $6$).
- Ran `/mnt/d/Software/Wolfram\ Research/Mathematica/14.0/wolframscript.exe -code 'Needs["HilbertSeries`","src/HilbertSeries.wl"]; comp1={CellFromLL[{0,0}]}; comp2={CellFromLL[{2,0}]}; combo=Join[comp1,comp2]; SwitchingRookPolynomialData[combo,Variable->t]'`.
  - Verified component factorization: output coefficients $\{1,2,1\}$ and polynomial $1 + 2t + t^2$ with rook number $2$, matching $(1+t)^2$ for two disjoint single-cell components.
