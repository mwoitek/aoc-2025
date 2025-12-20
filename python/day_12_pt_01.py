"""
NOTE: In general, this kind of problem is very hard. However, in this case the
input makes the puzzle trivial. There are only two possibilities:
- The area that would be occupied by all the shapes is greater than the grid
  area. In other words, there isn't enough room for all the shapes, and the
  problem is UNSOLVABLE.
- The other case corresponds to the situation where there is clearly more than
  enough room for all the shapes. Every shape fits inside a 3x3 cell. It's easy
  to count the number of non-overlapping cells with these dimensions: this
  count is given by the grid area divided by 9. If this quantity is greater
  than or equal to the number of shapes we must place on the grid, then there
  is a TRIVIAL SOLUTION: we can simply put each shape in a separate cell. We
  don't have to worry about making the shapes fit together.
Therefore, to solve this puzzle, all we need to do is determine how many
problems correspond to the second possibility.
"""

from itertools import dropwhile
from pathlib import Path
from sys import argv

import numpy as np
from numpy.typing import NDArray

NDArrayInt = NDArray[np.int_]


class InputProcessor:
    def __init__(self, path: str) -> None:
        self.path = Path(path).expanduser().resolve()
        self.lines = self._get_lines()
        self.last_blank = self._find_last_blank()

    def _get_lines(self) -> list[str]:
        with self.path.open("r") as file:
            return [line.strip() for line in file]

    def _find_last_blank(self) -> int:
        idx, _ = next(dropwhile(lambda x: len(x[1]) > 0, enumerate(reversed(self.lines))))
        return len(self.lines) - idx - 1

    def _get_shape_array(self, i: int, j: int) -> NDArrayInt:
        return np.vstack(
            [np.fromiter((c == "#" for c in line), dtype=np.int_) for line in self.lines[i:j]]
        )

    def get_shapes(self) -> NDArrayInt:
        shapes = []
        i = 0
        while i <= self.last_blank:
            j = self.lines.index("", i)
            shape = self._get_shape_array(i + 1, j)
            shapes.append(shape)
            i = j + 1
        return np.array(shapes)

    def get_grid_sizes(self) -> NDArrayInt:
        grid_sizes = []
        for line in self.lines[self.last_blank + 1 :]:
            i = line.index(":")
            grid_size = [int(n) for n in line[:i].split("x")]
            grid_sizes.append(grid_size)
        return np.array(grid_sizes)

    def get_goals(self) -> NDArrayInt:
        goals = []
        for line in self.lines[self.last_blank + 1 :]:
            i = line.index(" ")
            goal = [int(n) for n in line[i + 1 :].split(" ")]
            goals.append(goal)
        return np.array(goals)


def get_unsolvable_problems(
    shapes: NDArrayInt,
    grid_sizes: NDArrayInt,
    goals: NDArrayInt,
) -> NDArrayInt:
    shape_areas = np.sum(shapes, axis=(-2, -1))
    needed_area = np.sum(shape_areas * goals, axis=-1)
    available_area = np.prod(grid_sizes, axis=-1)
    return np.squeeze(np.argwhere(available_area < needed_area))


def get_trivially_solvable_problems(
    shapes: NDArrayInt,
    grid_sizes: NDArrayInt,
    goals: NDArrayInt,
) -> NDArrayInt:
    cell_area = np.prod(shapes.shape[1:])
    num_shapes = np.sum(goals, axis=-1)
    available_area = np.prod(grid_sizes, axis=-1)
    return np.squeeze(np.argwhere(available_area >= cell_area * num_shapes))


if __name__ == "__main__":
    input_path = argv[1]
    input_proc = InputProcessor(input_path)

    shapes = input_proc.get_shapes()
    grid_sizes = input_proc.get_grid_sizes()
    goals = input_proc.get_goals()

    idxs_unsolvable = get_unsolvable_problems(shapes, grid_sizes, goals)
    idxs_solvable = get_trivially_solvable_problems(shapes, grid_sizes, goals)

    assert len(idxs_unsolvable) + len(idxs_solvable) == goals.shape[0]
    assert len(np.intersect1d(idxs_unsolvable, idxs_solvable)) == 0

    print(f"Solvable problems: {len(idxs_solvable)}")
