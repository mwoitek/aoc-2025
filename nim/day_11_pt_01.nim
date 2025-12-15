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

var countMemo: Table[int, int]

proc countPaths(adjacencyList: Table[int, seq[int]], vertex: int): int =
  if vertex == adjacencyList.len(): # label of "out" was chosen to match the size of this table
    return 1
  if vertex in countMemo:
    return countMemo[vertex]
  countMemo[vertex] =
    adjacencyList[vertex]
      .mapIt(countPaths(adjacencyList, it))
      .foldl(a + b)
  countMemo[vertex]

let
  inputLines = readInputLines(paramStr(1))
  deviceLabels = getDeviceLabels(inputLines)
  adjacencyList = getAdjacencyList(inputLines, deviceLabels)
  numPaths = countPaths(adjacencyList, deviceLabels["you"])

echo "Number of paths: ", numPaths
