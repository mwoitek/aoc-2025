CXX = clang++
CXXFLAGS = -xc++ -std=c++17 -Wall -Wextra -Werror -Wpedantic -O2

SRC ?= day_07_pt_01.cpp
INPUT ?= ../data/day_07.txt
OUT = solution

all: $(OUT)

$(OUT): $(SRC)
	$(CXX) $(CXXFLAGS) -o $(OUT) $(SRC)

run: $(OUT)
	./$(OUT) $(INPUT)

clean:
	$(RM) $(OUT)

check:
	cppcheck --language=c++ --std=c++17 --enable=all \
	--suppressions-list=./.cppcheck-suppressions --inconclusive \
	--cppcheck-build-dir=./.cppcheck-build $(SRC)

.PHONY: all run clean check
