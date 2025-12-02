(* ::Package:: *)

(* ::Title:: *)
(*HilbertSeries: Combinatorics of Rooks and Hilbert-Poincare Series*)

BeginPackage["HilbertSeries`"];

CellFromLL::usage = "CellFromLL[{x,y}] builds the unit square cell with lower-left corner {x,y}.";
NormalizeCollection::usage = "NormalizeCollection[cells] canonicalizes and sorts a collection of cells.";
ConnectedComponentsCells::usage = "ConnectedComponentsCells[cells] splits a collection into weakly connected components (cells sharing at least one vertex).";
ConditionHashQ::usage = "ConditionHashQ[cells] checks the Qureshi Condition (#) on inner intervals (best-effort implementation).";
ConditionHashPrimeQ::usage = "ConditionHashPrimeQ[cells] checks Condition (#') via reflection.";
VerticesOfCollection::usage = "VerticesOfCollection[cells] returns all lattice vertices touched by the cells.";
RookNumber::usage = "RookNumber[cells] gives the rook number computed from the switching rook polynomial.";
NonAttackingConfigurations::usage = "NonAttackingConfigurations[cells] returns configurations of non-attacking rooks grouped by size.";
SwitchOperation::usage = "SwitchOperation[a,b,cells] performs the diagonal/anti-diagonal switch when possible.";
SwitchingRookPolynomialData::usage = "SwitchingRookPolynomialData[cells, opts] returns coefficients, configurations, and polynomial.";
SwitchingRookPolynomial::usage = "SwitchingRookPolynomial[cells, t] gives the switching rook polynomial in variable t.";
HilbertSeriesData::usage = "HilbertSeriesData[cells, opts] returns h-polynomial, Hilbert series, and dimension when Condition (#)/(#') holds.";
HilbertSeriesFunction::usage = "HilbertSeriesFunction[cells, t, opts] gives the rational Hilbert-Poincare series in variable t.";

Begin["`Private`"];

(* Helpers on cells *)
LowerLeft[cell_List /; MatchQ[cell, {{_, _}, {_, _}}]] := Module[{ll = Min /@ Transpose[cell], ur = Max /@ Transpose[cell]},
  {ll[[1]], ll[[2]]}
];
LowerLeft[__] := {};

UpperRight[cell_List /; MatchQ[cell, {{_, _}, {_, _}}]] := Module[{ll = Min /@ Transpose[cell], ur = Max /@ Transpose[cell]},
  {ur[[1]], ur[[2]]}
];
UpperRight[__] := {};
TopLeft[cell_] := Module[{ll = LowerLeft[cell], ur = UpperRight[cell]},
  If[ll === {} || ur === {}, {}, {ll[[1]], ur[[2]]}]
];
BottomRight[cell_] := Module[{ll = LowerLeft[cell], ur = UpperRight[cell]},
  If[ll === {} || ur === {}, {}, {ur[[1]], ll[[2]]}]
];

CellFromLL[{x_, y_}] := {{x, y}, {x + 1, y + 1}};

NormalizeCollection[cells_List] := Module[{valid, norm},
  valid = Select[cells, MatchQ[#, {{_, _}, {_, _}}] &];
  norm = CellFromLL /@ Select[LowerLeft /@ valid, # =!= {} &];
  SortBy[DeleteDuplicatesBy[norm, LowerLeft], LowerLeft]
];

VerticesOfCollection[cells_List] := Module[{verts},
  verts = Flatten[
    Function[cell,
      Module[{ll = LowerLeft[cell]},
        If[ll === {},
          {},
          {
            ll,
            ll + {1, 0},
            ll + {0, 1},
            ll + {1, 1}
          }
        ]
      ]
    ] /@ cells,
    1
  ];
  DeleteDuplicates[DeleteCases[verts, {}]]
];

cellVertices[cell_] := Module[{ll = LowerLeft[cell]},
  If[ll === {}, {}, {ll, ll + {1, 0}, ll + {0, 1}, ll + {1, 1}}]
];

ConnectedComponentsCells[cells_List] := Module[
  {norm = NormalizeCollection[cells], verts, n, edges, g, comps},
  n = Length[norm];
  If[n == 0, Return[{}]];
  verts = cellVertices /@ norm;
  edges = Flatten[
    Table[
      If[Intersection[verts[[i]], verts[[j]]] =!= {}, UndirectedEdge[i, j], Sequence @@ {}],
      {i, 1, n}, {j, i + 1, n}
    ],
    1
  ];
  g = Graph[Range[n], edges];
  comps = ConnectedComponents[g];
  norm[[#]] & /@ comps
];

collectionDimension[cells_List] := Length[VerticesOfCollection[cells]] - Length[cells];

(* Inner intervals *)
Clear[innerIntervalQ];
makeCellSet[cells_List] := Module[{lls = Select[LowerLeft /@ cells, # =!= {} &]},
  AssociationThread[lls -> True]
];

innerIntervalQ[ll_, ur_, cellSet_Association] := Module[{x1 = ll[[1]], y1 = ll[[2]], x2 = ur[[1]], y2 = ur[[2]]},
  If[x2 <= x1 || y2 <= y1, Return[False]];
  Do[
    If[! KeyExistsQ[cellSet, {i, j}], Return[False]],
    {i, x1, x2 - 1},
    {j, y1, y2 - 1}
  ];
  True
];

InnerIntervals[cells_List] := Module[
  {norm = NormalizeCollection[cells], cellSet, xs, ys, intervals = {}, maxX, maxY},
  cellSet = makeCellSet[norm];
  xs = Union[LowerLeft /@ norm][[All, 1]];
  ys = Union[LowerLeft /@ norm][[All, 2]];
  maxX = Max[xs];
  maxY = Max[ys];
  Do[
    Do[
      Do[
        Do[
          With[{ll = {x1, y1}, ur = {x2 + 1, y2 + 1}},
            If[innerIntervalQ[ll, ur, cellSet], intervals = Append[intervals, {ll, ur}]]
          ],
          {y2, y1, maxY}
        ],
        {x2, x1, maxX}
      ],
      {y1, ys}
    ],
    {x1, xs}
  ];
  DeleteDuplicates[intervals]
];

topLeftInterval[{ll_, ur_}] := If[ll === {} || ur === {}, {}, {ll[[1]], ur[[2]]}];
bottomRightInterval[{ll_, ur_}] := If[ll === {} || ur === {}, {}, {ur[[1]], ll[[2]]}];

(* Condition (#) and (#') checks *)
ConditionHashQ[cells_List] := Module[
  {norm = NormalizeCollection[cells], cellSet, intervals, ok = True, unionLL, unionUR, altLL, altUR},
  cellSet = makeCellSet[norm];
  intervals = InnerIntervals[norm];
  Do[
    With[{br1 = bottomRightInterval[i1], tl1 = topLeftInterval[i1], br2 = bottomRightInterval[i2], tl2 = topLeftInterval[i2]},
      If[MemberQ[{br1, tl1, br2, tl2}, {}], Continue[]];
      If[br1 === tl2,
        unionLL = Min /@ Transpose[{i1[[1]], i2[[1]]}];
        unionUR = Max /@ Transpose[{i1[[2]], i2[[2]]}];
        altLL = Min /@ Transpose[{tl1, br2}];
        altUR = Max /@ Transpose[{tl1, br2}];
        If[!(innerIntervalQ[unionLL, unionUR, cellSet] || innerIntervalQ[altLL, altUR, cellSet]), ok = False; Break[]];
      ];
      If[br2 === tl1,
        unionLL = Min /@ Transpose[{i1[[1]], i2[[1]]}];
        unionUR = Max /@ Transpose[{i1[[2]], i2[[2]]}];
        altLL = Min /@ Transpose[{tl2, br1}];
        altUR = Max /@ Transpose[{tl2, br1}];
        If[!(innerIntervalQ[unionLL, unionUR, cellSet] || innerIntervalQ[altLL, altUR, cellSet]), ok = False; Break[]];
      ];
    ],
    {i1, intervals}, {i2, intervals}
  ];
  ok
];

reflectCellX[cell_] := Module[{ll = LowerLeft[cell], ur = UpperRight[cell]},
  CellFromLL[{-ur[[1]], ll[[2]]}]
];

ConditionHashPrimeQ[cells_List] := ConditionHashQ[reflectCellX /@ cells];

(* Attack tests *)
inSameRowQ[a_, b_, cellSet_] := Module[{lla = LowerLeft[a], llb = LowerLeft[b], xs},
  If[lla[[2]] =!= llb[[2]], Return[False]];
  xs = Sort[{lla[[1]], llb[[1]]}];
  Do[
    If[! KeyExistsQ[cellSet, {i, lla[[2]]}], Return[False]],
    {i, xs[[1]], xs[[2]] - 1}
  ];
  True
];

inSameColumnQ[a_, b_, cellSet_] := Module[{lla = LowerLeft[a], llb = LowerLeft[b], ys},
  If[lla[[1]] =!= llb[[1]], Return[False]];
  ys = Sort[{lla[[2]], llb[[2]]}];
  Do[
    If[! KeyExistsQ[cellSet, {lla[[1]], j}], Return[False]],
    {j, ys[[1]], ys[[2]] - 1}
  ];
  True
];

nonAttackingQ[a_, b_, cellSet_] := !(inSameRowQ[a, b, cellSet] || inSameColumnQ[a, b, cellSet]);

(* Switching operation *)
SwitchOperation[a_, b_, cells_List] := Module[
  {norm = NormalizeCollection[cells], cellSet, llPair, urPair, diag, antiDiag, sortedInput},
  If[MemberQ[{LowerLeft[a], LowerLeft[b]}, {}], Return[Missing["NotSwitchable"]]];
  cellSet = makeCellSet[norm];
  If[inSameRowQ[a, b, cellSet] || inSameColumnQ[a, b, cellSet], Return[Missing["NotSwitchable"]]];
  llPair = Min /@ Transpose[{LowerLeft[a], LowerLeft[b]}];
  urPair = Max /@ Transpose[{UpperRight[a], UpperRight[b]}];
  If[! innerIntervalQ[llPair, urPair, cellSet], Return[Missing["NotSwitchable"]]];
  diag = {CellFromLL[llPair], CellFromLL[urPair - {1, 1}]};
  antiDiag = {CellFromLL[{llPair[[1]], urPair[[2]] - 1}], CellFromLL[{urPair[[1]] - 1, llPair[[2]]}]};
  sortedInput = SortBy[{CellFromLL[LowerLeft[a]], CellFromLL[LowerLeft[b]]}, LowerLeft];
  If[SortBy[diag, LowerLeft] === sortedInput, Return[SortBy[antiDiag, LowerLeft]]];
  If[SortBy[antiDiag, LowerLeft] === sortedInput, Return[SortBy[diag, LowerLeft]]];
  Missing["NotSwitchable"]
];

switchEquivalentQ[a_, b_, cells_List] := Module[{diff1, diff2, sw},
  If[Length[a] =!= Length[b], Return[False]];
  diff1 = Complement[a, b, SameTest -> (LowerLeft[#1] === LowerLeft[#2] &)];
  diff2 = Complement[b, a, SameTest -> (LowerLeft[#1] === LowerLeft[#2] &)];
  If[Length[diff1] == 0, Return[True]];
  If[Length[diff1] =!= 2 || Length[diff2] =!= 2, Return[False]];
  sw = SwitchOperation[diff1[[1]], diff1[[2]], cells];
  If[sw === Missing["NotSwitchable"], Return[False]];
  SortBy[sw, LowerLeft] === SortBy[diff2, LowerLeft]
];

(* Non-attacking configurations *)
NonAttackingConfigurations[cells_List] := Module[
  {norm = NormalizeCollection[cells], cellSet = makeCellSet[cells], res = <||>},
  Clear[rec];
  rec[pos_, chosen_] := Module[{k = Length[chosen]},
    res[k] = Append[Lookup[res, k, {}], SortBy[chosen, LowerLeft]];
    Do[
      With[{cell = norm[[i]]},
        If[AllTrue[chosen, nonAttackingQ[cell, #, cellSet] &],
          rec[i + 1, Append[chosen, cell]]
        ]
      ],
      {i, pos, Length[norm]}
    ];
  ];
  rec[1, {}];
  AssociationMap[DeleteDuplicatesBy[#, LowerLeft /@ # &] &, res]
];

(* Switching rook polynomial *)
Options[SwitchingRookPolynomialData] = {Variable -> Symbol["t"], FactorComponents -> True};

SwitchingRookPolynomialData[cells_List, OptionsPattern[]] := Module[
  {configs, variable = OptionValue[Variable], maxK, coeffs, levels, level, edges, graph, comps, norm, compsCells, compData, poly},
  norm = NormalizeCollection[cells];
  compsCells = ConnectedComponentsCells[norm];
  If[OptionValue[FactorComponents] && Length[compsCells] > 1,
    compData = SwitchingRookPolynomialData[#, Variable -> variable, FactorComponents -> True] & /@ compsCells;
    poly = Times @@ (compData[[All, "Polynomial"]]);
    Return[
      <|
        "Coefficients" -> CoefficientList[Expand[poly], variable],
        "Polynomial" -> Expand[poly],
        "RookNumber" -> Total[compData[[All, "RookNumber"]]]
      |>
    ];
  ];
  configs = NonAttackingConfigurations[norm];
  maxK = Max[Keys[configs]];
  coeffs = Table[0, {maxK + 1}];
  coeffs[[1]] = 1;
  Do[
    level = configs[k];
    If[level === {}, coeffs[[k + 1]] = 0,
      edges = {};
      Do[
        Do[
          If[switchEquivalentQ[level[[i]], level[[j]], cells],
            edges = Append[edges, UndirectedEdge[i, j]]
          ],
          {j, i + 1, Length[level]}
        ],
        {i, 1, Length[level]}
      ];
      graph = Graph[Range[Length[level]], edges];
      comps = ConnectedComponents[graph];
      coeffs[[k + 1]] = Length[comps];
    ];
    ,
    {k, 1, maxK}
  ];
  <|
    "Coefficients" -> coeffs,
    "Polynomial" -> Sum[coeffs[[i + 1]] variable^i, {i, 0, maxK}],
    "RookNumber" -> maxK
  |>
];

SwitchingRookPolynomial[cells_List, t_: Symbol["t"]] := "Polynomial" /. SwitchingRookPolynomialData[cells, Variable -> t];

RookNumber[cells_List] := Max[Keys[NonAttackingConfigurations[cells]]];

(* Hilbert series from Theorem 4 (h-polynomial equals switching rook polynomial) *)
Options[HilbertSeriesData] = {Variable -> Symbol["t"], AssumeCondition -> False};
HilbertSeriesData::cond = "Collection failed the automatic Condition (#)/(#') check. Pass AssumeCondition->True to skip verification.";

HilbertSeriesData[cells_List, OptionsPattern[]] := Module[
  {variable = OptionValue[Variable], assume = OptionValue[AssumeCondition], condOk, switchData, dim},
  condOk = True;
  If[! assume,
    condOk = ConditionHashQ[cells] || ConditionHashPrimeQ[cells];
    If[! condOk, Message[HilbertSeriesData::cond]; Return[$Failed]];
  ];
  switchData = SwitchingRookPolynomialData[cells, Variable -> variable];
  dim = collectionDimension[cells];
  <|
    "hPolynomial" -> (switchData["Polynomial"]),
    "Dimension" -> dim,
    "HilbertSeries" -> switchData["Polynomial"]/(1 - variable)^dim,
    "RookNumber" -> switchData["RookNumber"]
  |>
];

HilbertSeriesFunction[cells_List, t_: Symbol["t"], opts : OptionsPattern[HilbertSeriesData]] :=
  Module[{data = HilbertSeriesData[cells, Variable -> t, opts]},
    If[data === $Failed, $Failed, data["HilbertSeries"]]
  ];

End[]; (* `Private` *)
EndPackage[];
