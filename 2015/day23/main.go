package main

import (
	"fmt"
	"log"
	"os"
	"strconv"
	"strings"
)

type Opcode uint8

const (
	HLF Opcode = iota
	TPL
	INC
	JMP
	JIE
	JIO
)

type Register uint8

const (
	NONE Register = iota
	A
	B
)

type Instruction struct {
	opcode   Opcode
	register Register
	offset   int
}

func (i Instruction) Run(currN int, a, b *int) (newN int) {
	var reg *int
	switch i.register {
	case A:
		reg = a
	case B:
		reg = b
	}

	switch i.opcode {
	case INC:
		*reg++
	case HLF:
		*reg /= 2
	case TPL:
		*reg *= 3
	}

	newN = currN
	switch i.opcode {
	case JMP:
		newN += i.offset
	case JIE:
		if *reg%2 == 0 {
			newN += i.offset
		} else {
			newN++
		}
	case JIO:
		if *reg == 1 {
			newN += i.offset
		} else {
			newN++
		}
	default:
		newN++
	}

	return newN
}

type Program []Instruction

func (p Program) Run(a, b int) (int, int) {
	i := 0
	for 0 <= i && i < len(p) {
		i = p[i].Run(i, &a, &b)
	}

	return a, b
}

func ParseFile(path string) Program {
	content, err := os.ReadFile(path)
	if err != nil {
		log.Fatal(err)
	}

	lines := strings.Split(strings.TrimRight(string(content), "\n"), "\n")
	program := make([]Instruction, len(lines))
	for i, line := range lines {
		program[i] = ParseLine(line)
	}

	return program
}

func ParseLine(line string) Instruction {
	parts := strings.FieldsFunc(line, func(r rune) bool {
		return r == ' ' || r == ','
	})

	opcode := ParseOpcode(parts[0])
	var register Register
	var offset int

	switch opcode {
	case INC, HLF, TPL:
		register = ParseRegister(parts[1])
	case JMP:
		offset, _ = strconv.Atoi(parts[1])
	case JIO, JIE:
		register = ParseRegister(parts[1])
		offset, _ = strconv.Atoi(parts[2])
	}

	return Instruction{opcode, register, offset}
}

func ParseRegister(r string) Register {
	switch r {
	case "a":
		return A
	case "b":
		return B
	default:
		log.Fatalf("Error parsing register: Unknown register %s", r)
		return NONE
	}
}

func ParseOpcode(op string) Opcode {
	switch op {
	case "inc":
		return INC
	case "hlf":
		return HLF
	case "tpl":
		return TPL
	case "jmp":
		return JMP
	case "jio":
		return JIO
	case "jie":
		return JIE
	default:
		log.Fatalf("Error parsing opcode: Unknown opcode %s", op)
		return 0
	}
}

func main() {
	program := ParseFile("./input.txt")
	_, b := program.Run(0, 0)
	fmt.Println(b)
	_, b = program.Run(1, 0)
	fmt.Println(b)
}
