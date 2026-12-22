# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"
require "foundry/charstring"

# A glyph in compact outlines is a program, its charstring, that may call
# subroutines of its font. A font file can hold any program, so what one runs
# has a limit.
class GlyphProgramTest < Minitest::Test
  LINE = [10, 400, :rlineto].freeze

  def test_a_program_draws_until_it_ends = assert_equal [[[0, 0], [10, 400]]], points([*LINE, :endchar, *LINE])

  def test_a_program_may_end_without_saying_so = assert_equal [[[0, 0], [10, 400]]], points(LINE)

  def test_numbers_may_have_a_fraction = assert_equal [[[0, 0], [0.5, -1.25]]], points([0.5, -1.25, :rlineto])

  def test_a_program_without_a_stroke_draws_nothing = assert_empty points([500, :endchar])

  def test_the_bytes_of_a_mask_are_no_operators = assert_equal [[[0, 0], [10, 400]]], points([*[1, 2] * 8, :hstemhm, 1, 2, :vstemhm, :hintmask, "\x0E\x0E", :cntrmask, "\x0E\x0E", *LINE])

  def test_the_last_hints_may_come_before_a_mask_alone = assert_equal [[[0, 0], [10, 400]]], points([*[1, 2] * 8, :hstemhm, 1, 2, :hintmask, "\x0E\x0E", *LINE])

  def test_a_width_before_the_hints_is_no_hint = assert_equal [[[0, 0], [10, 400]]], points([500, *[1, 2] * 8, :hstem, :hintmask, "\x0E", *LINE])

  def test_a_program_calls_subroutines_of_two_kinds = assert_equal [[[0, 0], [10, 400], [15, 400]]], points([-107, :callsubr, -106, :callgsubr], local: [LINE], global: [[], [5, 0, :rlineto]])

  def test_a_subroutine_ends_where_it_returns = assert_equal [[[0, 0], [10, 400], [15, 405]]], points([-107, :callsubr, 5, 5, :rlineto], local: [[*LINE, :return, *LINE]])

  def test_a_subroutine_may_end_the_program = assert_equal [[[0, 0], [10, 400]]], points([-107, :callsubr, *LINE], local: [[*LINE, :endchar]])

  def test_a_subroutine_may_leave_operands = assert_equal [[[0, 0], [10, 400]]], points([-107, :callsubr, :rlineto], local: [[10, 400]])

  # Adobe Technical Note 5177, "Subroutine Operators": the number of the first
  # subroutine depends on how many there are.
  { 1239 => -107, 1240 => -1131, 33_899 => -1131, 33_900 => -32_768 }.each do |count, first|
    define_method(:"test_the_first_of_#{count}_subroutines_is_#{first.abs}_below_0") { assert_equal [[[0, 0], [10, 400]]], points([first, :callsubr], local: [LINE, *[[]] * (count - 1)]) }
  end

  def test_subroutines_nest_10_deep = assert_equal [[[0, 0], [10, 400]]], points([-107, :callsubr], local: nest(10))

  def test_subroutines_nested_11_deep_are_malformed = assert_malformed [-107, :callsubr], local: nest(11)

  # Ten subroutines, each of which calls the next 200 times, stand for more
  # code than a computer could run in years.
  def test_a_program_that_runs_out_of_proportion_is_malformed = assert_malformed [-107, :callsubr], local: (1..9).map { [it - 107, :callsubr] * 200 } << LINE

  def test_a_larger_font_may_have_longer_programs
    code = [1, 1, :rlineto] * 30_000

    assert_malformed code
    assert_equal 30_001, points(code, size: 30_000).first.size
  end

  {
    "a subroutine that calls itself" => [-107, :callsubr],
    "a call without a number" => [:callsubr],
    "a call of a subroutine the font lacks" => [-106, :callsubr],
    "a call of a global subroutine the font lacks" => [-107, :callgsubr],
    "a mask cut off" => [*[1, 2] * 9, :hintmask, "\x0E"],
    "an operator that doesn't exist" => ["\x02"],
  }.each do |name, program|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_malformed program, local: [[-107, :callsubr]] }
  end

  private def nest(depth) = (1...depth).map { [it - 107, :callsubr] } << LINE

  # The points of each contour that +program+ draws, in design units.
  private def points(program, local: [], global: [], size: 0) = Fount.const_get(:GlyphProgram).of({ local: subroutines(local), global: subroutines(global) }, Fount.const_get(:RunLimit).new(size)).contours(Charstring.new(program).cast).map { |contour| contour.flatten.map { [it.across.fdiv(65_536), it.up.fdiv(65_536)] } }

  private def assert_malformed(program, **) = assert_raises(Fount::Malformed) { points(program, **) }

  private def subroutines(programs) = Fount.const_get(:Subroutines).new(Fount.const_get(:ObjectIndex).new(Fount.const_get(:Bytes).of(index(programs.map { Charstring.new(it).cast })), 2))

  # An index of +objects+, whose offsets each take up 4 bytes.
  private def index(objects) = [objects.size, 4, *objects.each_with_object([1]) { |object, offsets| offsets << (offsets.last + object.bytesize) }].pack("nCN*") + objects.join
end
