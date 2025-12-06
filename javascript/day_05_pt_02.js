import { readFileSync } from "node:fs";

/**
 * @param {string} inputPath
 * @returns {number[][]}
 */
const getInput = (inputPath) => {
  const inputLines = readFileSync(inputPath, "utf8").trimEnd().split("\n");
  const emptyLine = inputLines.indexOf("");

  const ranges = new Array(emptyLine);
  const rangePattern = /^(\d+)-(\d+)$/;
  for (let i = 0; i < emptyLine; i++) {
    const [, beg, end] = inputLines[i].match(rangePattern);
    ranges[i] = [parseInt(beg), parseInt(end)];
  }

  return ranges;
};

/**
 * @param {number[]} range1
 * @param {number[]} range2
 */
const removeOverlap = (range1, range2) => {
  const min = Math.min(range1[1], range2[1]);
  if (range2[0] <= min) {
    range2[0] = min + 1;
  }
};

/**
 * @param {number[][]} ranges
 * @returns {number[][]}
 */
const removeAllOverlaps = (ranges) => {
  ranges.sort((a, b) => a[0] - b[0] || a[1] - b[1]);

  for (let i = 0; i < ranges.length - 1; i++) {
    const range = ranges[i];
    for (let j = i + 1; j < ranges.length; j++) {
      removeOverlap(range, ranges[j]);
    }
  }

  return ranges;
};

/**
 * @param {number[]} range
 * @returns {number}
 */
const rangeSize = (range) => range[1] - range[0] + 1;

/**
 * @param {number[][]} ranges
 * @returns {number}
 */
const countUniqueIds = (ranges) =>
  removeAllOverlaps(ranges).reduce((acc, range) => acc + rangeSize(range), 0);

const ranges = getInput(process.argv[2]);
const count = countUniqueIds(ranges);
console.log(`Total number of IDs for fresh ingredients: ${count}`);
