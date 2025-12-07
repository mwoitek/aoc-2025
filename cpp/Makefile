CXX = clang
CXXFLAGS = -xc++ -std=c++17 -Wall -Wextra -Werror -Wpedantic -O2

SRC ?= day_07_pt_01.cpp
INPUT ?= ../data/day_07_example.txt
OUT = solution

all: $(OUT)

$(OUT): $(SRC)
	$(CXX) $(CXXFLAGS) -o $(OUT) $(SRC)

run: $(OUT)
	./$(OUT) $(INPUT)

clean:
	$(RM) $(OUT)

.PHONY: all run clean
