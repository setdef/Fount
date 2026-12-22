# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FontTest < Minitest::Test
  include Casting

  def test_an_em_is_the_size = assert_in_delta 100.0, face.at(100).em

  def test_the_ascent_is_the_ascender_at_the_size = assert_in_delta 80.0, face.at(100).ascent

  def test_the_descent_is_the_descender_below_the_baseline = assert_in_delta 20.0, face.at(100).descent

  def test_the_line_gap_is_the_line_gap_at_the_size = assert_in_delta 9.0, face(Foundry.new(line_gap: 90)).at(100).line_gap

  # Core Text rounds each of these to a 65536th of an em, as Avenir Next's
  # descender of 366 thousandths of an em measures 36.5997314453125 at 100.
  def test_lines_measure_to_a_65536th_of_an_em = assert_equal [36.5997314453125, 27.00042724609375, 2.79998779296875], face(Foundry.new(descender: -366, ascender: 270, line_gap: 28)).at(100).then { [it.descent, it.ascent, it.line_gap] }

  def test_the_cap_height_is_the_capitals_height_at_the_size = assert_in_delta 35.0, face.at(50).cap_height

  def test_the_x_height_is_the_lowercase_height_at_the_size = assert_in_delta 25.0, face.at(50).x_height

  # Core Text multiplies each by the size over the units per em.
  def test_heights_measure_as_core_text_multiplies_them = assert_equal [70.10000000000001, 52.300000000000004], face(Foundry.new(cap_height: 701, x_height: 523)).at(100).then { [it.cap_height, it.x_height] }

  def test_a_size_in_any_unit_gives_measures_in_that_unit = assert_in_delta 8.0, face.at(10).ascent
end
