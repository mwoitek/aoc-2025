SRC ?= day_11_pt_01.nim
INPUT ?= ../data/day_11_example.txt
OUT = day11

all: $(OUT)

$(OUT): $(SRC)
	nim c --verbosity:0 -d:release --out:$(OUT) $(SRC)

run: $(OUT)
	./$(OUT) $(INPUT)

clean:
	$(RM) $(OUT)

.PHONY: all run clean
