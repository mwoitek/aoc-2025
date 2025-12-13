package main

import (
	"cmp"
	"slices"
)

func squaredDistance(p1, p2 *Point) int {
	deltaX := p1.x - p2.x
	deltaY := p1.y - p2.y
	deltaZ := p1.z - p2.z
	return deltaX*deltaX + deltaY*deltaY + deltaZ*deltaZ
}

type DistPair struct {
	p1    *Point
	p2    *Point
	value int
}

func newDistPair(p1, p2 *Point) *DistPair {
	return &DistPair{p1: p1, p2: p2, value: squaredDistance(p1, p2)}
}

func ComputeAllDistances(points []*Point) []*DistPair {
	numPoints := len(points)
	dists := make([]*DistPair, 0, (numPoints*(numPoints-1))/2)
	for i, point := range points[:numPoints-1] {
		for j := i + 1; j < numPoints; j++ {
			dists = append(dists, newDistPair(point, points[j]))
		}
	}
	slices.SortFunc(dists, func(a, b *DistPair) int {
		return cmp.Compare(a.value, b.value)
	})
	return dists
}
