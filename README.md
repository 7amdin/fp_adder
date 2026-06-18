# IEEE-754 Single-Precision Floating-Point Adder

A behavioral VHDL implementation of a 32-bit IEEE-754 single-precision floating-point adder/subtractor.

## Interface

`fp_adder`

| Port     | Dir | Width | Description                      |
|----------|-----|-------|------------------------------------|
| `a`, `b` | in  | 32    | Operands in IEEE-754 format       |
| `result` | out | 32    | `a + b`, in IEEE-754 format       |

Each 32-bit operand follows the standard layout: bit 31 = sign, bits 30–23 = exponent, bits 22–0 = mantissa.

## How it works

1. **Field extraction** – sign, 8-bit exponent, and 23-bit mantissa are split out of each operand.
2. **Implicit bit** – a `1` is prepended to each mantissa to restore the implicit leading bit of normalized IEEE-754 numbers, producing 24-bit mantissas.
3. **Exponent alignment** – the operand with the smaller exponent has its mantissa right-shifted by the exponent difference so both mantissas refer to the same scale; the result keeps the larger exponent as a working value.
4. **Add/subtract** – if the operands share the same sign, the mantissas are added; if signs differ, the smaller-magnitude mantissa is subtracted from the larger, and the sign of the larger-magnitude operand is kept.
5. **Normalization** – the summed mantissa is inspected from its MSB down to find the leading `1`, and the result is shifted (and the exponent adjusted) so the mantissa is back in normalized form.
6. **Output** – the final sign, exponent, and 23-bit mantissa are concatenated into the IEEE-754 result.

## Known limitations

This is a teaching/exercise implementation, not a production-grade FPU:

- The exponent-alignment shifter only handles differences of 0–4 (`case` statement); larger differences fall into the `others` branch and zero out the shifted mantissa instead of fully right-shifting it.
- No rounding mode is implemented (results are truncated, not rounded-to-nearest).
- Special IEEE-754 cases — zero, infinities, NaNs, and subnormal numbers — are not specifically detected or handled.
