package main

import (
	"fmt"
	"log"
	"os"
	"regexp"
	"strconv"
)

func ParseFile(path string) (row int, col int) {
	content, err := os.ReadFile(path)
	if err != nil {
		log.Fatal(err)
	}

	re := regexp.MustCompile(`row (\d+), column (\d+)`)
	m := re.FindStringSubmatch(string(content))
	if m == nil {
		log.Fatal("Error parsing input.txt: No match")
	}
	row, _ = strconv.Atoi(m[1])
	col, _ = strconv.Atoi(m[2])

	return row, col
}

func PartOne(row, col int) int {
	const firstCode = 20151125
	const mult = 252533
	const div = 33554393

	d := (row + col - 1)
	n := (d-1)*d/2 + col
	result := firstCode
	base := mult
	for exp := n - 1; exp > 0; exp >>= 1 {
		if exp&1 == 1 {
			result = result * base % div
		}
		base = base * base % div
	}
	return result
}

func main() {
	row, col := ParseFile("./input.txt")
	fmt.Println(PartOne(row, col))
}
