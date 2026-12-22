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

  def test_a_charstring_of_65535_bytes_runs = assert_equal [[[0, 0], [10, 400]]], points(long(65_535))

  def test_a_charstring_of_65536_bytes_is_malformed = assert_malformed long(65_536)

  def test_a_subroutine_of_65535_bytes_runs = assert_equal [[[0, 0], [10, 400]]], points([-107, :callsubr], local: [long(65_535)])

  def test_a_subroutine_of_65536_bytes_is_malformed = assert_malformed [-107, :callsubr], local: [long(65_536)]

  # Ten calls of a subroutine of 65,533 bytes, in a charstring of 20, run
  # 655,350 bytes.
  def test_a_program_of_655350_bytes_in_all_runs = assert_equal 11, points([-107, :callsubr] * 10, local: [long(65_533)]).first.size

  def test_a_program_of_655351_bytes_in_all_is_malformed = assert_malformed [*[-107, :callsubr] * 10, :endchar], local: [long(65_533)]

  # Ten subroutines, each of which calls the next 200 times, stand for more
  # code than a computer could run in years.
  def test_subroutines_that_call_each_other_many_times_are_malformed = assert_malformed [-107, :callsubr], local: (1..9).map { [*padding(30_000), *[it - 107, :callsubr] * 200] } << LINE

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

  # Each operator that calculates, after its operands, and the length of the
  # line that is drawn with what it leaves. Numbers left before it are lines
  # by turns.
  {
    "and of two numbers" => [[3, 4, :and], [1]],
    "and with 0" => [[3, 0, :and], [0]],
    "or of 0 and a number" => [[0, 4, :or], [1]],
    "or of zeros" => [[0, 0, :or], [0]],
    "not of a number" => [[3, :not], [0]],
    "not of 0" => [[0, :not], [1]],
    "abs" => [[-3.5, :abs], [3.5]],
    "add" => [[3, 4.5, :add], [7.5]],
    "sub" => [[3, 4.5, :sub], [-1.5]],
    "div" => [[3, 4, :div], [0.75]],
    "neg" => [[3, :neg], [-3]],
    "eq of equal numbers" => [[3, 3, :eq], [1]],
    "eq of others" => [[3, 4, :eq], [0]],
    "drop" => [[3, 4, :drop], [3]],
    "ifelse of a lesser number and a greater" => [[5, 6, 1, 2, :ifelse], [5]],
    "ifelse of equal numbers" => [[5, 6, 2, 2, :ifelse], [5]],
    "ifelse of a greater number and a lesser" => [[5, 6, 2, 1, :ifelse], [6]],
    "random" => [[:random], [1]],
    "mul" => [[3, -1.5, :mul], [-4.5]],
    "sqrt" => [[2.25, :sqrt], [1.5]],
    "dup" => [[3, :dup], [3, 3]],
    "exch" => [[3, 4, :exch], [4, 3]],
    "index" => [[5, 6, 7, 1, :index], [5, 6, 7, 6]],
    "index below 0" => [[5, 6, 7, -2, :index], [5, 6, 7, 7]],
    "roll up" => [[5, 6, 7, 3, 1, :roll], [7, 5, 6]],
    "roll down" => [[4, 5, 6, 7, 3, -1, :roll], [4, 6, 7, 5]],
    "put and get" => [[8, 31, :put, 31, :get], [8]],
    "get of a place nothing is put in" => [[31, :get], [0]],
  }.each do |name, (program, left)|
    define_method(:"test_#{name.tr(' ', '_')}") { assert_equal points([*left, :hlineto]), points([*program, :hlineto]) }
  end

  {
    "a division by 0" => [1, 0, :div],
    "a square root of a number below 0" => [-1, :sqrt],
    "a number too large to store" => [30_000, 30_000, :add],
    "a product too large to store" => [300, 300, :mul],
    "an addition without two numbers" => [1, :add],
    "a roll of more numbers than there are" => [1, 2, 3, 1, :roll],
    "a roll of a number of numbers below 0" => [1, 2, -1, 1, :roll],
    "an index of more numbers than there are" => [1, 2, 2, :index],
    "a place past the last" => [1, 32, :put],
    "a place before the first" => [-1, :get],
  }.each do |name, program|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_malformed program }
  end

  private def nest(depth) = (1...depth).map { [it - 107, :callsubr] } << LINE

  # A program of +length+ bytes that draws one line.
  private def long(length) = [*padding(length - Charstring.new(LINE).cast.bytesize), *LINE]

  # +length+ bytes that draw nothing and run in few steps: stem hints, mostly
  # of numbers that take up 5 bytes each.
  private def padding(length)
    hints, rest = length.divmod(2561)

    [*[*[0.5] * 512, :hstem] * hints, "\x01" * rest]
  end

  # The points of each contour that +program+ draws, in design units.
  private def points(program, local: [], global: []) = Fount.const_get(:Pen).new.tap { program({ local: subroutines(local), global: subroutines(global) }, it).run(Charstring.new(program).cast) }.contours.map { |contour| contour.map { [it.x.fdiv(65_536), it.y.fdiv(65_536)] } }

  # A program with the operators of a CFF font, which draws with +pen+.
  private def program(subroutines, pen) = Fount.const_get(:OperandStack).new.then { Fount.const_get(:GlyphProgram).of(subroutines, it, Fount.const_get(:Calculators).on(it, nil).merge(Fount.const_get(:PathOperators).new(it, pen).by_operator)) }

  private def assert_malformed(program, **) = assert_raises(Fount::Malformed) { points(program, **) }

  private def subroutines(programs) = Fount.const_get(:Subroutines).new(Fount.const_get(:ObjectIndex).new(Fount.const_get(:Bytes).of(index(programs.map { Charstring.new(it).cast })), 2))

  # An index of +objects+, whose offsets each take up 4 bytes.
  private def index(objects) = [objects.size, 4, *objects.each_with_object([1]) { |object, offsets| offsets << (offsets.last + object.bytesize) }].pack("nCN*") + objects.join
end
