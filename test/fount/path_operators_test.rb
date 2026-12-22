# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The operators that draw a glyph in compact outlines, as Adobe Technical Note
# 5177 numbers and defines them. Each point is relative to the one before it.
class PathOperatorsTest < Minitest::Test
  # Each operator with its operands, and the strokes they draw: a line as its
  # end, and a curve as its two control points and its end.
  {
    "rlineto draws lines" => [5, [1, 2, 3, 4], [[[1, 2]], [[3, 4]]]],
    "hlineto draws lines across and up" => [6, [1, 2, 3], [[[1, 0]], [[0, 2]], [[3, 0]]]],
    "vlineto draws lines up and across" => [7, [1, 2], [[[0, 1]], [[2, 0]]]],
    "rrcurveto draws curves" => [8, [*1..12], [[[1, 2], [3, 4], [5, 6]], [[7, 8], [9, 10], [11, 12]]]],
    "rcurveline draws curves and a line" => [24, [*1..8], [[[1, 2], [3, 4], [5, 6]], [[7, 8]]]],
    "rlinecurve draws lines and a curve" => [25, [*1..8], [[[1, 2]], [[3, 4], [5, 6], [7, 8]]]],
    "vvcurveto draws curves up" => [26, [*1..8], [[[0, 1], [2, 3], [0, 4]], [[0, 5], [6, 7], [0, 8]]]],
    "vvcurveto may start off its axis" => [26, [9, *1..8], [[[9, 1], [2, 3], [0, 4]], [[0, 5], [6, 7], [0, 8]]]],
    "hhcurveto draws curves across" => [27, [*1..8], [[[1, 0], [2, 3], [4, 0]], [[5, 0], [6, 7], [8, 0]]]],
    "hhcurveto may start off its axis" => [27, [9, *1..8], [[[1, 9], [2, 3], [4, 0]], [[5, 0], [6, 7], [8, 0]]]],
    "vhcurveto draws curves that turn" => [30, [*1..8], [[[0, 1], [2, 3], [4, 0]], [[5, 0], [6, 7], [0, 8]]]],
    "vhcurveto may end off its axis" => [30, [*1..5], [[[0, 1], [2, 3], [4, 5]]]],
    "hvcurveto draws curves that turn" => [31, [*1..8], [[[1, 0], [2, 3], [0, 4]], [[0, 5], [6, 7], [8, 0]]]],
    "hvcurveto may end off its axis" => [31, [*1..9], [[[1, 0], [2, 3], [0, 4]], [[0, 5], [6, 7], [8, 9]]]],
    "hflex draws two curves" => [0x0C22, [*1..7], [[[1, 0], [2, 3], [4, 0]], [[5, 0], [6, -3], [7, 0]]]],
    "flex draws two curves" => [0x0C23, [*1..12, 50], [[[1, 2], [3, 4], [5, 6]], [[7, 8], [9, 10], [11, 12]]]],
    "hflex1 ends at the height it starts at" => [0x0C24, [*1..9], [[[1, 2], [3, 4], [5, 0]], [[6, 0], [7, 8], [9, -14]]]],
    "flex1 ends at the height it starts at when it goes further across" => [0x0C25, [9, 1, 9, 2, 9, 3, 9, 4, 9, 5, 6], [[[9, 1], [9, 2], [9, 3]], [[9, 4], [9, 5], [6, -15]]]],
    "flex1 ends straight above its start when it goes further up" => [0x0C25, [1, -9, 2, -9, 3, -9, 4, -9, 5, -9, 6], [[[1, -9], [2, -9], [3, -9]], [[4, -9], [5, -9], [-15, 6]]]],
  }.each do |name, (operator, operands, strokes)|
    define_method(:"test_#{name.tr(' ', '_')}") { assert_equal strokes, drawn(operator, operands) }
  end

  # The pen is at (10, 20) before each. The first operand of the first
  # operator may be the glyph's width.
  { "vmoveto" => [4, [3], [10, 23]], "vmoveto after a width" => [4, [500, 3], [10, 23]], "rmoveto" => [21, [3, 4], [13, 24]], "rmoveto after a width" => [21, [500, 3, 4], [13, 24]], "hmoveto" => [22, [3], [13, 20]], "hmoveto after a width" => [22, [500, 3], [13, 20]] }.each do |name, (operator, operands, start)|
    define_method(:"test_#{name.tr(' ', '_')}_starts_a_contour") { assert_equal [[start, [start.first + 1, start.last]]], points([21, [10, 20]], [operator, operands], [6, [1]]) }
  end

  def test_a_contour_starts_where_the_one_before_it_ends = assert_equal [[[1, 1], [2, 1]], [[7, 6], [8, 6]]], points([21, [1, 1]], [6, [1]], [21, [5, 5]], [6, [1]])

  def test_a_path_may_start_without_a_move = assert_equal [[[0, 0], [1, 0]]], points([6, [1]])

  def test_a_move_alone_draws_nothing = assert_empty points([21, [1, 1]], [22, [1]])

  {
    "vmoveto without operands" => [4, []],
    "rlineto with an odd number of operands" => [5, [1, 2, 3]],
    "rrcurveto with 8 operands" => [8, [1] * 8],
    "rmoveto with one operand" => [21, [1]],
    "rcurveline with one operand" => [24, [1]],
    "rlinecurve with 7 operands" => [25, [1] * 7],
    "hhcurveto with one operand" => [27, [1]],
    "vhcurveto with one operand" => [30, [1]],
    "hvcurveto with 6 operands" => [31, [1] * 6],
    "hflex with 6 operands" => [0x0C22, [1] * 6],
    "flex with 11 operands" => [0x0C23, [1] * 11],
    "flex1 with 10 operands" => [0x0C25, [1] * 10],
  }.each do |name, (operator, operands)|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_raises(Fount::Malformed) { points([operator, operands]) } }
  end

  private def contours(*operators) = Fount.const_get(:Pen).new.tap { |pen| operators.each { |operator, operands| perform(operator, operands, pen) } }.contours

  private def perform(operator, operands, pen) = Fount.const_get(:OperandStack).new.then do |stack|
    operands.each { stack.push(it) }
    Fount.const_get(:PathOperators).new(stack, pen).perform(operator)
  end

  # The points of each contour, from the glyph's origin.
  private def points(*operators) = contours(*operators).map { |contour| contour.map { [it.x, it.y] } }

  # The strokes that +operator+ draws, each point from the one before it.
  private def drawn(operator, operands)
    at = [0, 0]
    contours([operator, operands]).first.drop(1).slice_after(&:on_curve?).map { |stroke| stroke.map { |point| [point.x - at.first, point.y - at.last].tap { at = [point.x, point.y] } } }
  end
end
