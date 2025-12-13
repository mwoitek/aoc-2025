package main

import (
	"bufio"
	"os"
	"strconv"
	"strings"
)

type Point struct {
	x     int
	y     int
	z     int
	label int
}

func newPoint(x, y, z, label int) *Point {
	return &Point{x, y, z, label}
}

func newPointFromLine(line *string, label int) *Point {
	lineParts := strings.Split(*line, ",")
	coords := make([]int, len(lineParts))
	for i, part := range lineParts {
		coord, _ := strconv.Atoi(part)
		coords[i] = coord
	}
	return newPoint(coords[0], coords[1], coords[2], label)
}

func GetPoints(inputPath *string) []*Point {
	file, _ := os.Open(*inputPath)
	defer file.Close()

	var points []*Point
	fileScanner := bufio.NewScanner(file)
	fileScanner.Split(bufio.ScanLines)
	label := 0

	for fileScanner.Scan() {
		line := fileScanner.Text()
		points = append(points, newPointFromLine(&line, label))
		label++
	}

	return points
}
