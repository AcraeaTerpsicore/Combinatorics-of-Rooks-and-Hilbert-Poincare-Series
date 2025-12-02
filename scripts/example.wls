(* Sample run for the HilbertSeries package *)

scriptPath = Which[
  ValueQ[$InputFileName] && StringQ[$InputFileName], $InputFileName,
  ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0, First[$ScriptCommandLine],
  True, Directory[]
];
projectRoot = ExpandFileName[FileNameJoin[{DirectoryName[scriptPath], ".."}]];
Get[FileNameJoin[{projectRoot, "src", "HilbertSeries.wl"}]];

t = Symbol["t"];
(* 3 x 2 rectangle with lower-left at {0,0} *)
sampleCollection = Flatten[Table[CellFromLL[{i, j}], {i, 0, 2}, {j, 0, 1}], 1];

Print["Condition (#) satisfied (best-effort): ", ConditionHashQ[sampleCollection]];
rookData = SwitchingRookPolynomialData[sampleCollection, Variable -> t];
Print["Switching rook polynomial: ", rookData["Polynomial"]];
Print["Rook number: ", rookData["RookNumber"]];
hilbData = HilbertSeriesData[sampleCollection, Variable -> t, AssumeCondition -> True];
Print["h-polynomial: ", hilbData["hPolynomial"]];
Print["Hilbert series: ", hilbData["HilbertSeries"]];
Print["Dimension: ", hilbData["Dimension"]];
