import { readFileSync } from "node:fs";

/**
 * @typedef {{ids: number[], ranges: number[][]}} InputData
 */

/**
 * @param {string} inputPath
 * @returns {InputData}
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

  const numLines = inputLines.length;
  const ids = new Array(numLines - emptyLine - 1);
  for (let i = emptyLine + 1; i < numLines; i++) {
    ids[i - emptyLine - 1] = parseInt(inputLines[i]);
  }

  return { ids, ranges };
};

/**
 * @param {number} id
 * @param {number[][]} ranges
 * @returns {boolean}
 */
const isFresh = (id, ranges) => ranges.findIndex((r) => r[0] <= id && r[1] >= id) != -1;

/**
 * @param {number[]} ids
 * @param {number[][]} ranges
 * @returns {number}
 */
const countFresh = (ids, ranges) =>
  ids.reduce((acc, id) => (isFresh(id, ranges) ? acc + 1 : acc), 0);

const { ids, ranges } = getInput(process.argv[2]);
const count = countFresh(ids, ranges);
console.log(`Number of fresh ingredients: ${count}`);
