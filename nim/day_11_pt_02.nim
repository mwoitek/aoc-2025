import std/enumerate
import std/os
import std/sequtils
import std/strutils
import std/tables

proc readInputLines(inputPath: string): seq[string] =
  readFile(inputPath)
    .strip()
    .splitLines()

proc getDeviceLabels(inputLines: seq[string]): Table[string, int] =
  var
    labels: Table[string, int]
    names = inputLines.mapIt(it.split(':')[0])
  names.add("out")
  for label, name in enumerate(names):
    labels[name] = label
  labels

proc getAdjacencyList(inputLines: seq[string], deviceLabels: Table[string, int]): Table[int, seq[int]] =
  var adjacencyList: Table[int, seq[int]]
  for label, line in enumerate(inputLines):
    let
      lineParts = line.split(' ')
      neighbors = lineParts[1..high(lineParts)].mapIt(deviceLabels[it])
    adjacencyList[label] = neighbors
  adjacencyList

let
  inputLines = readInputLines(paramStr(1))
  deviceLabels = getDeviceLabels(inputLines)
  label1 = deviceLabels["dac"]
  label2 = deviceLabels["fft"]

proc countPaths(adjacencyList: Table[int, seq[int]], u: int, v: int): int =
  var countMemo: Table[tuple[n: int, visited1: bool, visited2: bool], int]

  proc dfs(n: int, visited1: bool, visited2: bool): int =
    if n == v:
      if visited1 and visited2:
        return 1
      else:
        return 0

    if countMemo.contains((n, visited1, visited2)):
      return countMemo[(n, visited1, visited2)]

    let
      newVisited1 = visited1 or n == label1
      newVisited2 = visited2 or n == label2

    countMemo[(n, newVisited1, newVisited2)] =
      adjacencyList[n]
        .mapIt(dfs(it, newVisited1, newVisited2))
        .foldl(a + b)
    countMemo[(n, newVisited1, newVisited2)]

  dfs(u, false, false)

let
  adjacencyList = getAdjacencyList(inputLines, deviceLabels)
  numPaths = countPaths(adjacencyList, deviceLabels["svr"], deviceLabels["out"])

echo "Number of paths: ", numPaths
