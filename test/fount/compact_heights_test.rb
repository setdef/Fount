# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A face in CFF outlines, whose OS/2 table doesn't give its cap height or
# x-height, measures them as one in TrueType outlines does: by the tops of H
# and x.
class CompactHeightsTest < Minitest::Test
  include Casting

  # The program of an H that reaches 690 units above the baseline.
  STEM = [100, 0, :rmoveto, 0, 690, 80, 0, 0, -690, :rlineto, :endchar].freeze

  def test_a_faces_cap_height_is_its_hs_top = assert_equal 690, measured({ "H" => STEM }).cap_height

  def test_a_faces_x_height_is_its_xs_top = assert_equal 470, measured({ "x" => [0, 470, :rmoveto, 80, 0, :rlineto, :endchar] }).x_height

  def test_an_os2_table_that_gives_them_is_read_first = assert_equal 700, measured({ "H" => STEM }, os2_version: 4).cap_height

  def test_an_h_without_an_outline_has_no_height = assert_equal 0, measured({ "H" => [:endchar] }).cap_height

  # The curve itself reaches 675 units above the baseline.
  def test_the_top_of_a_curve_is_its_highest_control_point = assert_equal 900, measured({ "H" => [0, 0, :rmoveto, 0, 900, 300, 0, 0, -900, :rrcurveto, :endchar] }).cap_height

  def test_a_top_between_two_units_is_the_higher_one = assert_equal 691, measured({ "H" => [0, 0, :rmoveto, 10, 690.5, :rlineto, :endchar] }).cap_height

  def test_an_outline_below_the_baseline_has_a_top_below_0 = assert_equal(-20, measured({ "H" => [0, -20, :rmoveto, 10, -30, :rlineto, :endchar] }).cap_height)

  def test_programs_call_the_fonts_subroutines = assert_equal 700, measured({ "H" => [-107, :callsubr, -107, :callgsubr, :endchar] }, local_subrs: [[10, 400, :rlineto]], global_subrs: [[10, 300, :rlineto]]).cap_height

  # Two font dictionaries with a subroutine each, and one without any, for a
  # font keyed by character identifiers. H is glyph 1, and x is glyph 2.
  LOCAL_SUBRS = [[[10, 400, :rlineto]], [[10, 300, :rlineto]], []].freeze

  { "each_glyph" => [0, 1, 0, 1].pack("C4"), "ranges" => [3, 2, 0, 0, 2, 1, 3].pack("CnnCnCn"), "wide_ranges" => [4, 2, 0, 0, 2, 1, 3].pack("CNNnNnN") }.each do |name, selection|
    define_method(:"test_programs_call_the_subroutines_selected_for_#{name}") { assert_equal [400, 300], keyed(selection).then { [it.cap_height, it.x_height] } }
  end

  {
    "a font dictionary without the subroutine called" => [0, 0, 2, 2].pack("C4"),
    "a font dictionary the font lacks" => [0, 0, 3, 3].pack("C4"),
    "a glyph without a font dictionary" => [3, 1, 0, 0, 1].pack("CnnCn"),
    "a selection in an unknown form" => "\x01",
  }.each do |name, selection|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_raises(Fount::Malformed) { keyed(selection).cap_height } }
  end

  def test_the_outline_itself_is_unsupported = assert_raises(Fount::Unsupported) { face(Foundry.new(glyphs: { "H" => 600 }, compact: CompactFont.new(charstrings: { "H" => STEM }))).outline("H") }

  def test_a_table_of_another_major_version_is_malformed = assert_raises(Fount::Malformed) { measured({ "H" => STEM }, major: 2).cap_height }

  def test_a_table_that_doesnt_say_where_its_programs_are_is_malformed = assert_raises(Fount::Malformed) { measured({ "H" => STEM }, top_entries: { CompactFont::CHARSTRINGS => [] }).cap_height }

  private def keyed(selection) = measured({ "H" => [-107, :callsubr, :endchar], "x" => [-107, :callsubr, :endchar] }, selection:, local_subrs: LOCAL_SUBRS)

  private def measured(charstrings, os2_version: 1, **) = face(Foundry.new(glyphs: { "H" => 600, "x" => 500 }, os2_version:, compact: CompactFont.new(charstrings:, **))).metrics
end
