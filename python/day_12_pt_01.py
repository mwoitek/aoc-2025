from pathlib import Path
from typing import cast

import numpy as np
from numpy.lib.stride_tricks import sliding_window_view
from numpy.typing import NDArray

NDArrayBool = NDArray[np.bool_]
NDArrayInt = NDArray[np.int_]


class Shape:
    def __init__(self, matrix: NDArrayBool, label: int, area: int) -> None:
        self.matrix = matrix
        self.label = label
        self.area = area
        self.position: NDArrayInt | None = None

    def __repr__(self) -> str:
        return np.array2string(self.matrix.astype(np.int_))

    def set_position(self, position: NDArrayInt) -> None:
        self.position = position

    def clear_position(self) -> None:
        self.position = None


class ShapeVariations:
    def __init__(self, lines: list[str]) -> None:
        self._label = int(lines[0][:-1]) + 1
        self._matrix = self._build_matrix(lines)
        self._area = self._compute_area()

    def _build_matrix(self, lines: list[str]) -> NDArrayBool:
        return np.vstack(
            [np.fromiter((c == "#" for c in line), dtype=np.bool_) for line in lines[1:]]
        )

    def _compute_area(self) -> int:
        return int(np.sum(self._matrix))

    def get_shapes(self) -> list[Shape]:
        variations = [
            self._matrix,
            np.fliplr(self._matrix),
            np.flipud(self._matrix),
            np.rot90(self._matrix, k=1),
            np.rot90(self._matrix, k=2),
            np.rot90(self._matrix, k=3),
        ]
        unique_variations = []
        for matrix in variations:
            if all(not np.array_equal(matrix, m) for m in unique_variations):
                unique_variations.append(matrix)
        unique_variations = sorted(unique_variations, key=lambda m: m[0, 0], reverse=True)
        return [Shape(m, self._label, self._area) for m in unique_variations]


class Grid:
    def __init__(self, rows: int, cols: int, window_size: int) -> None:
        self.matrix = np.zeros((rows, cols), dtype=np.int_)
        self._windows = sliding_window_view(self.matrix, (window_size, window_size), writeable=True)
        self._shapes: list[Shape] = []

    def _available_positions_for_shape(self, shape: Shape) -> NDArrayInt | None:
        idxs = np.argwhere(np.all(self._windows[:, :, shape.matrix] == 0, axis=-1))
        return idxs if len(idxs) > 0 else None

    def find_available_positions(self, shapes: list[Shape]) -> list[NDArrayInt | None] | None:
        positions = [self._available_positions_for_shape(shape) for shape in shapes]
        return positions if any(position is not None for position in positions) else None

    def place_shape(self, shape: Shape, position: NDArrayInt) -> None:
        shape.set_position(position)
        self._shapes.append(shape)
        window = self._windows[position[0], position[1], :, :]
        window[shape.matrix] = shape.label

    def remove_shape(self, index: int = -1) -> Shape:
        shape = self._shapes.pop(index)
        position = cast("NDArrayInt", shape.position)
        shape.clear_position()
        window = self._windows[position[0], position[1], :, :]
        window[shape.matrix] = 0
        return shape


class Problem:
    def __init__(self, grid: Grid, shapes: list[list[Shape]], goal: list[int]) -> None:
        self.grid = grid
        self.shapes = shapes
        self.goal = goal


class InputProcessor:
    def __init__(self, path: str) -> None:
        self.path = Path(path).expanduser().resolve()
        self.lines = self._get_lines()
        self.last_blank = self._find_last_blank()

    def _get_lines(self) -> list[str]:
        with self.path.open("r") as file:
            return [line.strip() for line in file]

    def _find_last_blank(self) -> int:
        i = len(self.lines) - 1
        while self.lines[i] != "":
            i -= 1
        return i

    def get_shapes(self) -> list[list[Shape]]:
        shapes: list[list[Shape]] = []
        i = 0
        while i < self.last_blank:
            j = self.lines.index("", i)
            collection = ShapeVariations(self.lines[i:j])
            shapes.append(collection.get_shapes())
            i = j + 1
        return shapes

    def get_grid_sizes(self) -> list[tuple[int, int]]:
        grid_sizes: list[tuple[int, int]] = []
        for line in self.lines[self.last_blank + 1 :]:
            i = line.index(":")
            grid_size = tuple(int(n) for n in line[:i].split("x"))
            grid_sizes.append(grid_size)  # pyright: ignore[reportArgumentType]
        return grid_sizes

    def get_goals(self) -> list[list[int]]:
        goals: list[list[int]] = []
        for line in self.lines[self.last_blank + 1 :]:
            i = line.index(" ")
            goal = [int(n) for n in line[i + 1 :].split(" ")]
            goals.append(goal)
        return goals


input_path = "~/repos/advent_of_code_2025/data/day_12_example.txt"
input_proc = InputProcessor(input_path)
shapes = input_proc.get_shapes()
grid_sizes = input_proc.get_grid_sizes()
goals = input_proc.get_goals()

# rows = 12
# cols = 5
# window_size = 3
# grid = Grid(rows, cols, window_size)
# grid.matrix
