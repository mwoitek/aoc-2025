#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>

using std::cout;
using std::size_t;
using std::string;
using std::unordered_map;
using std::vector;

using Matrix = vector<vector<int>>;
using Position = std::pair<size_t, size_t>;

vector<string> get_lines(const char* input_path)
{
  vector<string> lines;
  string line;
  std::ifstream input_file(input_path);
  while (std::getline(input_file, line)) {
    lines.push_back(line);
  }
  return lines;
}

Matrix get_room(const char* input_path)
{
  const auto lines = get_lines(input_path);
  const auto num_rows = lines.size();
  const auto num_cols = lines.front().length();

  Matrix room(num_rows, vector<int>(num_cols));

  for (size_t i = 0; i < num_rows; i++) {
    const auto& line = lines[i];
    for (size_t j = 0; j < num_cols; j++) {
      switch (line[j]) {
        case '.':
          continue;
          break;
        case '^':
          room[i][j] = 1;
          break;
        default:
          room[i][j] = -1;
      }
    }
  }

  return room;
}

Position get_first_position(const Matrix& room)
{
  const auto& first_row = room.front();
  const auto it = std::find(first_row.begin(), first_row.end(), -1);
  const auto col = std::distance(first_row.begin(), it);
  return {0, col};
}

Position propagate(const Matrix& room, const Position& pos)
{
  auto [r, c] = pos;

  while (r < room.size() && room[r][c] <= 0) {
    r++;
  }

  if (r == room.size()) {
    r--;
  }

  return {r, c};
}

uint64_t count_paths(const Matrix& room,
                     const Position& pos,
                     unordered_map<size_t, uint64_t>& counts)
{
  const auto key = pos.first * room.front().size() + pos.second;

  if (counts.find(key) != counts.end()) {
    return counts[key];
  }

  const auto [r, c] = propagate(room, pos);

  if (room[r][c] == 1) {
    counts[key] = count_paths(room, {r, c - 1}, counts)
                + count_paths(room, {r, c + 1}, counts);
  } else {
    counts[key] = 1;
  }

  return counts[key];
}

uint64_t count_timelines(const Matrix& room)
{
  const auto first_pos = get_first_position(room);
  unordered_map<size_t, uint64_t> counts;
  return count_paths(room, first_pos, counts);
}

int main(int argc, char* argv[])
{
  if (argc < 2) {
    cout << "No input file was specified!\n";
    return 1;
  }

  const auto room = get_room(argv[1]);
  const auto count = count_timelines(room);
  cout << "Number of timelines: " << count << '\n';

  return 0;
}
