package disjointsets

import (
	"cmp"
	"slices"
)

type DisjointSets struct {
	parents, sizes []int
	maxSize        int
}

func NewDisjointSets(numSets int) *DisjointSets {
	parents := make([]int, numSets)
	sizes := make([]int, numSets)
	for i := range numSets {
		parents[i] = i
		sizes[i] = 1
	}
	return &DisjointSets{parents: parents, sizes: sizes, maxSize: 1}
}

func (ds *DisjointSets) Find(i int) int {
	if i != ds.parents[i] {
		ds.parents[i] = ds.Find(ds.parents[i])
	}
	return ds.parents[i]
}

func (ds *DisjointSets) Union(i, j int) {
	iId := ds.Find(i)
	jId := ds.Find(j)
	if iId == jId {
		return
	}
	if ds.sizes[iId] < ds.sizes[jId] {
		iId, jId = jId, iId
	}
	ds.parents[jId] = iId
	ds.sizes[iId] += ds.sizes[jId]
	if ds.sizes[iId] > ds.maxSize {
		ds.maxSize = ds.sizes[iId]
	}
}

// Non-standard operations just for this problem

func (ds *DisjointSets) MaxSize() int {
	return ds.maxSize
}

func (ds *DisjointSets) getRootNodes() []int {
	roots := make([]int, 0, len(ds.parents))
	for i, parent := range ds.parents {
		if i == parent {
			roots = append(roots, i)
		}
	}
	slices.SortFunc(roots, func(a, b int) int {
		return cmp.Compare(ds.sizes[b], ds.sizes[a])
	})
	return roots
}

func (ds *DisjointSets) GetSizes() []int {
	roots := ds.getRootNodes()
	sizes := make([]int, len(roots))
	for i, root := range roots {
		sizes[i] = ds.sizes[root]
	}
	return sizes
}
