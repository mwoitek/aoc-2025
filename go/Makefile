OUT = day8
INPUT ?= ../data/day_08_example.txt

NUM_CONNECTIONS ?= 10
NUM_CIRCUITS ?= 3

all: $(OUT)

$(OUT): main.go input.go distances.go disjointsets/disjointsets.go
	go build -o $(OUT)

run: $(OUT)
	./$(OUT) $(INPUT) $(NUM_CONNECTIONS) $(NUM_CIRCUITS)

clean:
	$(RM) $(OUT)

.PHONY: all run clean
