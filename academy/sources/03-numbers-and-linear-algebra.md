# 3. Numbers and linear algebra: how machines count, and what AI multiplies

## The one-sentence idea

Everything an AI model "knows" is stored as decimal fractions in binary, and almost all
of its work is one operation — **multiplying matrices** — repeated trillions of times.
Understand how the fractions are stored and what a matrix multiply *means*, and most
later chapters become exercises rather than mysteries.

## Floating point: a scientific-notation machine

Integers are exact but run out of room. **Floating-point** numbers store a value the way
you write `3.5 × 10^8`: a sign, a mantissa (the significant digits), and an exponent (how
far to slide the decimal point). In binary the same trick applies. The trade-off is
inescapable: more mantissa bits = more precision; more exponent bits = wider range.

The formats you will meet everywhere in AI, largest to smallest:

- **FP32** (32 bits): the classic default; ~7 decimal digits of precision.
- **FP16** (16 bits): half the storage and bandwidth, but a narrow range — big numbers
  overflow to infinity.
- **BF16** (16 bits): same range as FP32, fewer mantissa bits (coarser steps). AI training
  loves it because models tolerate coarse steps far better than overflow.
- **INT8** and below (8 bits and fewer): integers only — blazing fast and tiny, but you
  must choose a scale factor, and values outside the chosen range clip.

![Floating-point bit fields by format: FP64, FP32, TF32, BF16, FP16 and FP8 variants, showing sign, exponent and mantissa widths](../assets/fig-float-bits.svg)

A useful mental image: FP32 is a ruler marked every millimeter over a kilometer; BF16
marks every centimeter over the same kilometer; INT8 is a ruler with only 256 marks total,
placed wherever you choose. AI mostly needs the *shape* right, not the last digit — which
is why the whole field shifted to BF16/FP16/INT8 (see the quantization kernels in the
Kernel Academy track).

Rounding is real: adding 0.1 ten times in floating point does not give exactly 1.0.
Programs that sum billions of terms (Chapter 4) must be designed knowing errors creep in
from the low bits upward.

## Vectors and matrices: lists and tables with rules

A **vector** is an ordered list of numbers, `[3, 1, 4]`. A **matrix** is a rectangular
table of numbers, rows × columns. Two operations cover nearly everything in this Academy:

- **Dot product:** multiply matching entries and add them. `[1, 2, 3] · [4, 5, 6] =
  1*4 + 2*5 + 3*6 = 32`. Geometrically it measures *alignment*: big when two vectors point
  the same way, near zero when perpendicular, negative when opposite. A neural network
  neuron is, at heart, computing dot products against everything it sees.
- **Matrix multiplication:** every output entry is one dot product — a row of the first
  matrix against a column of the second. Shapes must line up: `(2×3) × (3×4) → (2×4)`.

<p class="figure-label">Code: Matrix multiplication as dot products (shapes must line up)</p>
```python
# Matrix multiplication is just many dot products. Shapes: (2x3) @ (3x2) -> (2x2)
A = [[1, 2, 3],
     [4, 5, 6]]
B = [[7,  8],
     [9,  10],
     [11, 12]]
C = [[sum(a*b for a, b in zip(row, col))
      for col in zip(*B)] for row in A]
print(C)  # [[58, 64], [139, 154]]
```

## Why this operation dominates AI

![Floating-point bit layouts and matrix-multiply shapes](../assets/fig-numbers-matmul.svg)

A transformer layer (Chapter 5) is a stack of matrix multiplications: projections, attention
scores, feed-forward networks — all matmuls against model weights, billions of multiply-adds
per token. That is why the Kernel Academy begins with "Dense [GEMM](../hwaccel/docs/kernels.html)" (general matrix
multiplication), why GPUs with tensor cores exist (Chapter 2's crowd, specialized for
matmul), and why memory bandwidth (Chapter 6) so often decides speed: generating one token
means streaming the *entire weight matrix* past the arithmetic units.

**Check yourself**

1. Why would BF16 overflow less often than FP16 on the same data, and what do you lose?
2. Compute `[2, -1] · [3, 4]`. Is the result positive, negative, or zero — and what does
   that say geometrically?
3. A model has 70 billion parameters stored in BF16. How many gigabytes is that, roughly,
   and why does that number haunt every [LLM](../llm/index.html) inference discussion?

**Go deeper in researchagent:** [`tensorverify`](../tensorverify/index.html) proves what
these operations compute exactly, bit for bit; the Kernel Academy track's sections 1–3
walk GEMM variants end-first.

<div class="takeaways"><strong>Takeaways — Ch 3</strong>
<ul>
<li>Floating-point formats trade precision against range; BF16 keeps FP32-like range with coarser steps, while FP16 can overflow.</li>
<li>Lower-precision integer formats are fast and compact but need a chosen scale and can clip out-of-range values.</li>
<li>A dot product measures vector alignment, and matrix multiplication is many such dot products with matching shapes.</li>
<li>Most AI computation is repeated matrix multiplication against model weights, making memory bandwidth often decisive.</li>
<li>Floating-point rounding errors are unavoidable and accumulate when summing many terms.</li>
</ul></div>
