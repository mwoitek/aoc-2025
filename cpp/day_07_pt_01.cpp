#include <algorithm>
#include <fstream>
#include <iostream>
#include <queue>

using std::cout;
using std::size_t;
using std::string;
using std::vector;

using Matrix = vector<vector<int>>;
using Position = std::pair<size_t, size_t>;
using Queue = std::priority_queue<Position, vector<Position>, std::greater<>>;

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

// This is only for debugging
void print_room(const Matrix& room)
{
  std::ofstream out_file("room.txt");

  const auto num_rows = room.size();
  const auto num_cols = room.front().size();

  char c = 0;

  for (size_t i = 0; i < num_rows; i++) {
    for (size_t j = 0; j < num_cols; j++) {
      switch (room[i][j]) {
        case 0:
          c = '.';
          break;
        case 1:
          c = '^';
          break;
        case 2:
          c = '|';
          break;
        default:
          c = 'S';
      }
      out_file << c;
    }
    out_file << '\n';
  }
}

Position get_first_position(const Matrix& room)
{
  const auto& first_row = room.front();
  const auto it = std::find(first_row.begin(), first_row.end(), -1);
  const auto col = std::distance(first_row.begin(), it);
  return {1, col};
}

void propagate(Matrix& room, Position& pos)
{
  auto [r, c] = pos;

  while (r < room.size() && room[r][c] == 0) {
    room[r][c] = 2;
    r++;
  }

  if (r == room.size()) {
    r--;
  }

  pos.first = r;
  pos.second = c;
}

int count_splits(Matrix& room)
{
  int count = 0;
  const auto first_pos = get_first_position(room);

  Queue queue;
  queue.push(first_pos);

  while (!queue.empty()) {
    auto pos = queue.top();
    queue.pop();

    if (room[pos.first][pos.second] == 2) {
      continue;
    }

    propagate(room, pos);
    const auto [r, c] = pos;

    if (room[r][c] == 1) {
      count++;
      queue.emplace(r, c - 1);
      queue.emplace(r, c + 1);
    }
  }

  return count;
}

int main(int argc, char* argv[])
{
  if (argc < 2) {
    cout << "No input file was specified!\n";
    return 1;
  }

  auto room = get_room(argv[1]);
  const auto count = count_splits(room);
  cout << "Number of times a beam has been split: " << count << '\n';

  print_room(room);

  return 0;
}
