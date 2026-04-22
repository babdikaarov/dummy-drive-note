package vin

import (
	"strings"
	"unicode"
)

// ValidFormat checks that the VIN is 17 characters and contains only allowed characters (0-9, A-Z except I, O, Q).
func ValidFormat(vin string) bool {
	vin = strings.TrimSpace(strings.ToUpper(vin))
	if len(vin) != 17 {
		return false
	}
	for _, c := range vin {
		if c == 'I' || c == 'O' || c == 'Q' {
			return false
		}
		if !unicode.IsDigit(c) && !(c >= 'A' && c <= 'Z') {
			return false
		}
	}
	return true
}

// vinTransliteration maps VIN characters to numeric values (I,O,Q not used in VINs).
var vinTransliteration = map[rune]int{
	'0': 0, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, '6': 6, '7': 7, '8': 8, '9': 9,
	'A': 1, 'B': 2, 'C': 3, 'D': 4, 'E': 5, 'F': 6, 'G': 7, 'H': 8, 'J': 1, 'K': 2,
	'L': 3, 'M': 4, 'N': 5, 'P': 7, 'R': 9, 'S': 2, 'T': 3, 'U': 4, 'V': 5, 'W': 6,
	'X': 7, 'Y': 8, 'Z': 9,
}

var vinWeights = []int{8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2}

// ValidChecksum validates the 9th character (index 8) as the check digit.
func ValidChecksum(vin string) bool {
	vin = strings.TrimSpace(strings.ToUpper(vin))
	if len(vin) != 17 {
		return false
	}
	var sum int
	for i, r := range vin {
		v, ok := vinTransliteration[r]
		if !ok {
			return false
		}
		sum += v * vinWeights[i]
	}
	rem := sum % 11
	var check rune
	if rem == 10 {
		check = 'X'
	} else {
		check = rune('0' + rem)
	}
	return rune(vin[8]) == check
}

// Validate returns true if VIN format and checksum are valid.
func Validate(vin string) bool {
	return ValidFormat(vin) && ValidChecksum(vin)
}
