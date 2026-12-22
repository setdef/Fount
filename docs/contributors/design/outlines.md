<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Outlines

How Fount turns a glyph's bytes into an `Outline`, and why the code for it is divided as it is. The way in is [`Outlines`](../../../lib/fount/outlines.rb), which picks the table that Fount reads.

## Two formats, one form

A TrueType description lists points, or lists other glyphs to compose. A CFF or CFF2 charstring is a program that has to be run. Fount has separate code for each, up to one form that both give: an array of points for each contour. [`Assembly`](../../../lib/fount/assembly.rb) gives it for a TrueType glyph, and [`CompactGlyphs`](../../../lib/fount/compact_glyphs.rb) for a CFF one. From there on the code is shared: a `Transform` scales the points, and a `Path` works out the lines and curves between them.

A composite glyph and a subroutine look like one idea, since a font uses each to record a shape once. They stay apart because what they reuse differs. A component is a whole glyph, which the glyph that uses it places and transforms. A subroutine is a piece of a program, which can leave operands for its caller, or end the program.

## Points first, segments last

Contours stay arrays of points until they have been composed and scaled, and only then become `Contour`s. A `Contour` made earlier would have segments that each composite glyph and each change of scale had to work out again.

A TrueType contour can leave out a point halfway between two control points. Don't add such points to the arrays: a composite glyph can place a component by the numbers of two points, and those numbers count only the points that the font file records. [`TrueTypeContour`](../../../lib/fount/true_type_contour.rb) adds the implied points last, and only to find the segments.

## Running a charstring

Adobe Technical Note 5177 sorts a charstring's operators into groups by what they do, and defines each by what it takes from one stack of operands and leaves there. The classes follow it. [`GlyphProgram`](../../../lib/fount/glyph_program.rb) has the stack, and each group of operators is a class that works on it, such as [`PathOperators`](../../../lib/fount/path_operators.rb) or [`Arithmetic`](../../../lib/fount/arithmetic.rb).

The groups share the stack instead of being given their operands, because some operators, such as `roll` and `blend`, find out from the stack how many operands to take. Several groups also remember something while a program runs, such as where the pen is or what `put` stored, so Fount makes new ones for each glyph.

[`CodeRun`](../../../lib/fount/code_run.rb) runs one piece of the program, the charstring or a subroutine. It does only the operators that have to do with the code itself: those that call, return, or end, and those of stem hints, since a mask of the hints is among the bytes of the code and has to be skipped. Put any other operator in a group. When only one of the two formats has the group, put it with the operators that `Outlines` passes for that format: `Calculators` for CFF, and `Blending` for CFF2.

In a charstring, every number counts 65,536ths, including one that stands for a number of operands or for a subroutine. Take such a number with `OperandStack#whole`. With `pop`, 1 is 65,536.

## What Fount leaves out

- It doesn't fit outlines to pixels, so it passes over a TrueType glyph's instructions, and counts stem hints only to know how long a mask is.
- It gives the outlines of a variable font's default instance alone.
- It doesn't compose the accented letters that `endchar` with four operands stands for, a form that Adobe Technical Note 5177 lists as deprecated.
