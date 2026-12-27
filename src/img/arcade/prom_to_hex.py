#!/usr/bin/env python3

from pathlib import Path


def resistor_weights():
    pulldown = 470
    resistors = (470, 220)
    weights = []

    for index, resistor in enumerate(resistors):
        other = resistors[1 - index]
        r0 = 1 / (1 / pulldown + 1 / other)
        r1 = resistor
        weights.append(255 * r0 / (r0 + r1))

    scale = 255 / sum(weights)
    return tuple(weight * scale for weight in weights)


def component(data, resistor_470_bit, resistor_220_bit, weights):
    bit_470 = (data >> resistor_470_bit) & 1
    bit_220 = (data >> resistor_220_bit) & 1
    return int(weights[0] * bit_470 + weights[1] * bit_220 + 0.5)


weights = resistor_weights()
prom = Path(__file__).with_name("10-2.k1").read_bytes()

for value in prom:
    data = (~value) & 0xff
    red = component(data, 0, 5, weights)
    green = component(data, 2, 6, weights)
    blue = component(data, 4, 7, weights)
    print(f"{red:02X}{green:02X}{blue:02X}")
