# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The outline of a glyph in CFF outlines, whose curves are cubic.
class CompactOutlineTest < Minitest::Test
  include Casting

  # A program that draws a line and a curve from (100, 0), back to it when
  # +back+.
  def bowl(back:) = [100, 0, :rmoveto, 200, 0, :rlineto, 0, 100, -200, 0, 0, back ? -100 : -50, :rrcurveto, :endchar]

  def on(x, y) = Fount::Point.new(x, y, true)

  def off(x, y) = Fount::Point.new(x, y, false)

  def test_an_outline_has_the_points_the_program_draws = assert_equal [[on(100, 0), on(300, 0), off(300, 100), off(100, 100), on(100, 50)]], outlined(bowl(back: false)).contours.map(&:points)

  def test_a_contour_is_closed_by_a_line = assert_equal [Fount::Line.new(on(100, 0), on(300, 0)), Fount::Curve.new(on(300, 0), [off(300, 100), off(100, 100)], on(100, 50)), Fount::Line.new(on(100, 50), on(100, 0))], outlined(bowl(back: false)).contours.first.segments

  def test_a_contour_drawn_back_to_its_start_has_that_point_once = assert_equal [[on(100, 0), on(300, 0), off(300, 100), off(100, 100)]], outlined(bowl(back: true)).contours.map(&:points)

  def test_a_contour_drawn_back_to_its_start_is_closed_already = assert_equal [Fount::Line.new(on(100, 0), on(300, 0)), Fount::Curve.new(on(300, 0), [off(300, 100), off(100, 100)], on(100, 0))], outlined(bowl(back: true)).contours.first.segments

  def test_each_move_starts_a_contour = assert_equal [[on(1, 1), on(11, 1)], [on(16, 6), on(26, 6)]], outlined([1, 1, :rmoveto, 10, :hlineto, 5, 5, :rmoveto, 10, :hlineto, :endchar]).contours.map(&:points)

  def test_a_coordinate_may_have_a_fraction = assert_equal [on(0.5, 0), on(0.5, 9.25)], outlined([0.5, :hmoveto, 9.25, :vlineto, :endchar]).contours.first.points

  def test_a_font_gives_the_outline_at_its_size = assert_equal [on(0.5, 1), on(1, 1)], drawing([50, 100, :rmoveto, 50, :hlineto, :endchar]).at(10).outline("O").contours.first.points

  def test_a_glyph_without_a_contour_has_an_empty_outline = assert_empty outlined([:endchar])

  def test_a_cff_outline_is_filled_by_the_even_odd_rule = assert_equal %i[even_odd even_odd], [outlined(bowl(back: true)), outlined([:endchar])].map(&:fill_rule)

  # Adobe Technical Note 5177, appendix C: endchar with 4 operands, or 5 with
  # the glyph's width, composes an accented letter of two others.
  { "" => [], "_after_a_width" => [500] }.each do |name, width|
    define_method(:"test_an_accented_letter_composed_as_in_a_type_1_font_is_unsupported#{name}") { assert_raises(Fount::Unsupported) { outlined([*width, 10, 20, 65, 72, :endchar]) } }
  end

  def test_the_top_of_a_glyph_fount_doesnt_read_isnt_known = assert_equal 0, face(Foundry.new(glyphs: { "H" => 600 }, os2_version: 1, compact: CompactFont.new(charstrings: { "H" => [10, 20, 65, 72, :endchar] }))).metrics.cap_height

  def test_a_program_that_cant_be_followed_is_malformed = assert_raises(Fount::Malformed) { outlined([1, :rlineto]) }

  private def outlined(program) = drawing(program).outline("O")

  private def drawing(program) = face(Foundry.new(glyphs: { "O" => 600 }, compact: CompactFont.new(charstrings: { "O" => program })))
end
