import std.stdio;
import std.algorithm.comparison : max;
import std.algorithm.iteration : reduce;
import std.format.read : formattedRead;
import std.math.algebraic : abs;

struct Vec2d
{
    int x, y;

    Vec2d opBinary(string op : "-")(in Vec2d rhs) const
    {
        return Vec2d(x - rhs.x, y - rhs.y);
    }
}

Vec2d[] get_tile_positions(in string input_path)
{
    Vec2d[] positions;
    auto file = File(input_path, "r");
    int x, y;
    foreach(line; file.byLine) {
        formattedRead(line, "%d,%d", &x, &y);
        positions ~= Vec2d(x, y);
    }
    return positions;
}

ulong compute_area(in Vec2d tile1, in Vec2d tile2)
{
    auto diff = tile1 - tile2;
    auto width = abs(diff.x) + 1;
    auto height = abs(diff.y) + 1;
    return cast(ulong)width * cast(ulong)height;
}

ulong[] compute_areas(in Vec2d[] tiles)
{
    auto num_tiles = tiles.length;
    auto num_pairs = (num_tiles * (num_tiles - 1)) / 2;
    ulong[] areas;
    areas.reserve(num_pairs);
    foreach(i, tile1; tiles[0 .. $-1]) {
        foreach(tile2; tiles[i+1 .. $]) {
            areas ~= compute_area(tile1, tile2);
        }
    }
    return areas;
}

void main(string[] args)
{
    auto input_path = args[1];
    auto tiles = get_tile_positions(input_path);
    auto areas = compute_areas(tiles);
    auto max_area = areas.reduce!(max);
    writeln("Largest area: ", max_area);
}
