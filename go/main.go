package main

import (
	"errors"
	"fmt"
	"os"
	"strconv"

	"day8/disjointsets"
)

func connect(points []*Point, numConnections int) (*disjointsets.DisjointSets, error) {
	numPoints := len(points)
	circuits := disjointsets.NewDisjointSets(numPoints)
	dists := ComputeAllDistances(points)
	if len(dists) < numConnections {
		return circuits, errors.New("number of connections is too high")
	}
	for i := range numConnections {
		dist := dists[i]
		label1 := dist.p1.label
		label2 := dist.p2.label
		circuits.Union(label1, label2)
	}
	return circuits, nil
}

func getLargestCircuits(points []*Point, numConnections, numCircuits int) ([]int, error) {
	circuits, err := connect(points, numConnections)
	if err != nil {
		return make([]int, 0), err
	}
	sizes := circuits.GetSizes()
	if len(sizes) < numCircuits {
		return make([]int, 0), errors.New("number of circuits is too high")
	}
	return sizes[:numCircuits], nil
}

func connectSingleCircuit(points []*Point) *DistPair {
	numPoints := len(points)
	circuits := disjointsets.NewDisjointSets(numPoints)
	dists := ComputeAllDistances(points)
	var dist *DistPair
	i := 0
	for circuits.MaxSize() < numPoints {
		dist = dists[i]
		label1 := dist.p1.label
		label2 := dist.p2.label
		circuits.Union(label1, label2)
		i++
	}
	return dist
}

func main() {
	inputPath := os.Args[1]
	numConnections, _ := strconv.Atoi(os.Args[2])
	numCircuits, _ := strconv.Atoi(os.Args[3])
	points := GetPoints(&inputPath)

	// Solution to part 1
	sizes, err := getLargestCircuits(points, numConnections, numCircuits)
	if err != nil {
		fmt.Fprintf(os.Stderr, "error: %v\n", err)
		os.Exit(1)
	}
	ans := 1
	for _, size := range sizes {
		ans *= size
	}
	fmt.Printf("Part 1: %d\n", ans)

	// Solution to part 2
	pair := connectSingleCircuit(points)
	x1 := pair.p1.x
	x2 := pair.p2.x
	fmt.Printf("Part 2: %d\n", x1*x2)
}
