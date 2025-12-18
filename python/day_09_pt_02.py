from collections.abc import Iterator
from pathlib import Path
from sys import argv

from shapely.geometry import Polygon, box

MyPoint = tuple[int, int]


def get_points(input_path: Path) -> list[MyPoint]:
    points = []
    with input_path.open("r") as file:
        for line in file:
            point = tuple(int(n) for n in line.strip().split(","))
            points.append(point)
    return points


def minmax(a: int, b: int) -> tuple[int, int]:
    return (a, b) if b > a else (b, a)


def get_rectangle(p1: MyPoint, p2: MyPoint) -> Polygon:
    minx, maxx = minmax(p1[0], p2[0])
    miny, maxy = minmax(p1[1], p2[1])
    return box(minx, miny, maxx, maxy)


def compute_area(rect: Polygon) -> int:
    minx, miny, maxx, maxy = rect.bounds
    width = int(maxx - minx) + 1
    height = int(maxy - miny) + 1
    return width * height


def all_valid_areas(input_path: Path) -> Iterator[int]:
    vertices = get_points(input_path)
    poly = Polygon(vertices)
    for i, p1 in enumerate(vertices[:-1]):
        for p2 in vertices[i + 1 :]:
            rect = get_rectangle(p1, p2)
            if rect.covered_by(poly):
                yield compute_area(rect)


if __name__ == "__main__":
    input_path = Path(argv[1]).expanduser().resolve()
    max_area = max(all_valid_areas(input_path))
    print(f"Largest area: {max_area}")
