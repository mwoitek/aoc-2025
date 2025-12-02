from functools import reduce
from pathlib import Path
from sys import argv

State = tuple[int, int]


def get_rotations(input_path: Path) -> list[str]:
    with input_path.open() as f:
        return [line.strip() for line in f]


def rotate(curr_state: State, rotation: str) -> State:
    curr_pos, zero_crosses = curr_state
    rot_val = int(rotation[1:]) * (-1 if rotation[0] == "L" else 1)
    tmp = curr_pos + rot_val
    new_pos = tmp % 100
    quot = (tmp - new_pos) // 100
    zero_crosses += abs(quot if rot_val >= 0 else quot + int(curr_pos == 0) - int(new_pos == 0))
    return new_pos, zero_crosses


def get_password(input_path: Path, initial_state: State = (50, 0)) -> int:
    rotations = get_rotations(input_path)
    _, password = reduce(rotate, rotations, initial_state)
    return password


if __name__ == "__main__":
    input_path = Path(argv[1]).resolve()
    print(f"Password: {get_password(input_path)}")
