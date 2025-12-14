package main

import (
	"errors"
	"fmt"
	"math"
	"os"
	"strconv"

	"day8/disjointsets"
)

func connect(dists []*DistPair, numConnections int) (*disjointsets.DisjointSets, error) {
	if len(dists) < numConnections {
		return disjointsets.NewDisjointSets(0), errors.New("number of connections is too high")
	}
	numPoints := int((1.0 + math.Sqrt(1.0+8.0*float64(len(dists)))) / 2.0)
	circuits := disjointsets.NewDisjointSets(numPoints)
	for i := range numConnections {
		dist := dists[i]
		label1 := dist.p1.label
		label2 := dist.p2.label
		circuits.Union(label1, label2)
	}
	return circuits, nil
}

func getLargestCircuits(dists []*DistPair, numConnections, numCircuits int) ([]int, error) {
	circuits, err := connect(dists, numConnections)
	if err != nil {
		return make([]int, 0), err
	}
	sizes := circuits.GetSizes()
	if len(sizes) < numCircuits {
		return make([]int, 0), errors.New("number of circuits is too high")
	}
	return sizes[:numCircuits], nil
}

func connectSingleCircuit(dists []*DistPair) *DistPair {
	numPoints := int((1.0 + math.Sqrt(1.0+8.0*float64(len(dists)))) / 2.0)
	circuits := disjointsets.NewDisjointSets(numPoints)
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
	dists := ComputeAllDistances(points)

	// Solution to part 1
	sizes, err := getLargestCircuits(dists, numConnections, numCircuits)
	if err != nil {
		fmt.Fprintf(os.Stderr, "error: %v\n", err)
		os.Exit(1)
	}
	ans1 := 1
	for _, size := range sizes {
		ans1 *= size
	}
	fmt.Printf("Part 1: %d\n", ans1)

	// Solution to part 2
	pair := connectSingleCircuit(dists)
	x1 := pair.p1.x
	x2 := pair.p2.x
	ans2 := x1 * x2
	fmt.Printf("Part 2: %d\n", ans2)
}
