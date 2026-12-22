# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A face in CFF2 outlines, whose programs may say how its numbers change
# across a variable font's design space.
class VariableCompactTest < Minitest::Test
  include Casting

  # The program of an H from (100, 0) up to (400, 690), after its move.
  STEM = [0, 690, 300, 0, 0, -690, :rlineto].freeze

  POINTS = [[100, 0], [100, 690], [400, 690], [400, 0]].freeze

  def test_a_program_draws_an_outline = assert_equal POINTS, points([100, 0, :rmoveto, *STEM])

  def test_a_faces_cap_height_is_its_hs_top = assert_equal 690, drawing([100, 0, :rmoveto, *STEM]).metrics.cap_height

  def test_a_cff2_outline_is_filled_by_the_nonzero_rule = assert_equal :nonzero, drawing([]).outline("H").fill_rule

  def test_a_glyph_without_a_program_has_an_empty_outline = assert_empty drawing([]).outline("H")

  # Each number blended has 2 changes after them all, one for each region.
  def test_a_blended_number_is_the_default_instances = assert_equal POINTS, points([100, 0, 20, 30, 40, 50, 2, :blend, :rmoveto, *STEM], regions: [2])

  def test_operands_before_the_blended_ones_stay = assert_equal POINTS, points([100, 0, 20, 1, :blend, :rmoveto, *STEM], regions: [1])

  def test_a_program_may_select_other_regions = assert_equal POINTS, points([1, :vsindex, 100, 20, 30, 1, :blend, 0, :rmoveto, *STEM], regions: [1, 2])

  def test_a_private_dictionary_may_select_other_regions = assert_equal POINTS, points([100, 20, 30, 1, :blend, 0, :rmoveto, *STEM], regions: [1, 2], fonts: [{ vsindex: 1 }])

  def test_a_program_calls_the_fonts_subroutines = assert_equal POINTS, points([-107, :callsubr, -107, :callgsubr], fonts: [{ subrs: [[100, 0, :rmoveto]] }], global_subrs: [STEM])

  # H is glyph 1.
  def test_a_program_calls_the_subroutines_selected_for_its_glyph = assert_equal POINTS, points([-107, :callsubr, *STEM], fonts: [{}, { subrs: [[100, 0, :rmoveto]] }], selection: "\x00\x00\x01")

  {
    "a blend in a font without variations" => [[1, 1, 1, :blend], {}],
    "a blend without enough changes" => [[1, 1, :blend], { regions: [2] }],
    "a selection of regions the font lacks" => [[2, :vsindex, 1, 1, 1, :blend], { regions: [1, 1] }],
    "a selection of regions before the first" => [[-1, :vsindex, 1, 1, 1, :blend], { regions: [1, 1] }],
    "an operator of version 1 alone" => [[1, 1, :add], {}],
  }.each do |name, (program, font)|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_raises(Fount::Malformed) { points(program, **font) } }
  end

  def test_a_table_of_another_major_version_is_malformed
    foundry = Foundry.new(glyphs: { "H" => 600 }, compact: VariableCompactFont.new)
    table = foundry.tables.fetch("CFF2").sub("\x02", "\x03")

    assert_raises(Fount::Malformed) { Fount::FontFile.new(cast(Foundry.sfnt(foundry.tables.merge("CFF2" => table), at: 0))).faces.first.outline("H") }
  end

  private def points(program, **) = drawing(program, **).outline("H").contours.flat_map(&:points).map { [it.x, it.y] }

  private def drawing(program, **) = face(Foundry.new(glyphs: { "H" => 600 }, os2_version: 1, compact: VariableCompactFont.new(charstrings: { "H" => program }, **)))
end
