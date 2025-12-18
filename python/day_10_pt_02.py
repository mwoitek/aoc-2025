import re
from pathlib import Path
from sys import argv
from typing import cast

import numpy as np
import pulp as pp

pattern_1 = re.compile(r"\([,0-9]+\)")
pattern_2 = re.compile(r"\{[,0-9]+\}")


def get_lines(input_path: Path) -> list[str]:
    with input_path.open("r") as file:
        return [line.strip() for line in file]


def get_buttons_matrix(line: str) -> list[list[int]]:
    num_rows = line.index("]") - 1
    cols = []

    for nums in (m.group()[1:-1] for m in pattern_1.finditer(line)):
        idxs = [int(n) for n in nums.split(",")]
        col = np.zeros((num_rows, 1), np.int_)
        col[idxs, 0] = 1
        cols.append(col)

    return np.hstack(cols).tolist()


def get_joltage_vector(line: str) -> list[int]:
    match = cast("re.Match", pattern_2.search(line))
    nums = match.group()[1:-1]
    return [int(n) for n in nums.split(",")]


def min_button_presses(line: str) -> int | None:
    buttons_matrix = get_buttons_matrix(line)
    joltage_vector = get_joltage_vector(line)

    num_vars = len(buttons_matrix[0])
    vars = [pp.LpVariable(f"x_{i}", 0, None, pp.LpInteger) for i in range(num_vars)]

    prob = pp.LpProblem("MinimumButtonPresses", pp.LpMinimize)
    prob += pp.lpSum(vars)

    for b, j in zip(buttons_matrix, joltage_vector, strict=True):
        prob += pp.lpSum(c * v for c, v in zip(b, vars, strict=True)) == j

    prob.solve(pp.PULP_CBC_CMD(msg=False))
    status = pp.LpStatus[prob.status]

    return int(pp.value(prob.objective)) if status == "Optimal" else None


def total_button_presses(input_path: Path) -> int:
    presses = (min_button_presses(l) for l in get_lines(input_path))
    return sum(p for p in presses if p is not None)


if __name__ == "__main__":
    input_path = Path(argv[1]).expanduser().resolve()
    print(f"Total button presses: {total_button_presses(input_path)}")
