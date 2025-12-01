from itertools import accumulate
from operator import add, sub
from pathlib import Path
from sys import argv


def get_rotations(input_path: Path) -> list[str]:
    with input_path.open() as f:
        return [line.strip() for line in f]


def rotate(curr_pos: int, rotation: str) -> int:
    op = sub if rotation[0] == "L" else add
    rot_val = int(rotation[1:])
    return op(curr_pos, rot_val) % 100


def get_positions(rotations: list[str], initial_pos: int = 50) -> list[int]:
    return list(accumulate(rotations, rotate, initial=initial_pos))


def get_password(input_path: Path) -> int:
    rotations = get_rotations(input_path)
    positions = get_positions(rotations)
    return sum(p == 0 for p in positions)


if __name__ == "__main__":
    input_path = Path(argv[1]).resolve()
    print(f"Password: {get_password(input_path)}")
