# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class WidthTest < Minitest::Test
  include Casting

  # A face whose A is 600 units wide and whose V is 580, in an em of 1000.
  AV = Foundry.new(glyphs: { "A" => 600, "V" => 580 })

  def test_a_string_is_as_wide_as_its_characters_advances_at_the_size = assert_in_delta 118.0, face(AV).at(100).width("AV")

  def test_an_empty_string_has_no_width = assert_in_delta 0.0, face(AV).at(100).width("")

  def test_a_character_the_face_lacks_is_as_wide_as_its_missing_glyph = assert_in_delta 110.0, face(AV).at(100).width("AZ")

  def test_a_glyph_past_the_long_metrics_is_as_wide_as_the_last_of_them = assert_in_delta 120.0, face(Foundry.new(glyphs: { "A" => 600, "V" => 600 }, long_metrics: 2)).at(100).width("AV")

  def test_a_face_that_gives_no_glyph_an_advance_is_malformed = assert_raises(Fount::Malformed) { face(AV.with(long_metrics: 0)).at(100).width("AV") }

  def test_a_map_through_its_glyph_id_array_maps_each_character = assert_in_delta 118.0, face(AV.with(cmaps: [[3, 1, :array]])).at(100).width("AV")

  def test_a_code_in_a_segment_that_its_glyph_id_array_maps_to_nothing_is_the_missing_glyph = assert_in_delta 110.0, face(Foundry.new(glyphs: { "A" => 600, "C" => 650 }, cmaps: [[3, 1, :array]])).at(100).width("AB")

  def test_a_character_past_the_basic_plane_is_missing_from_a_map_of_segments = assert_in_delta 50.0, face(AV).at(100).width("😀")

  def test_a_character_before_a_group_is_missing_from_a_map_of_groups = assert_in_delta 50.0, face(Foundry.new(glyphs: { "😀" => 700 }, cmaps: [[3, 10, :groups]])).at(100).width("A")

  def test_a_character_past_the_last_group_is_missing_from_a_map_of_groups = assert_in_delta 50.0, face(Foundry.new(glyphs: { "A" => 700 }, cmaps: [[3, 10, :groups]])).at(100).width("😀")

  def test_a_map_of_groups_maps_characters_past_the_basic_plane = assert_in_delta 70.0, face(Foundry.new(glyphs: { "😀" => 700 }, cmaps: [[3, 10, :groups]])).at(100).width("😀")

  def test_a_map_of_the_full_repertoire_comes_before_one_of_the_basic_plane = assert_in_delta 70.0, face(Foundry.new(glyphs: { "😀" => 700 }, cmaps: [[3, 1, :deltas], [3, 10, :groups]])).at(100).width("😀")

  def test_a_unicode_platform_map_maps_characters = assert_in_delta 118.0, face(AV.with(cmaps: [[0, 3, :deltas]])).at(100).width("AV")

  def test_a_face_without_a_unicode_map_measures_every_character_as_its_missing_glyph = assert_in_delta 100.0, face(AV.with(cmaps: [[1, 0, :trimmed]])).at(100).width("AV")

  def test_a_map_in_a_form_other_than_4_or_12_is_passed_over = assert_in_delta 100.0, face(AV.with(cmaps: [[0, 3, :trimmed]])).at(100).width("AV")

  # Core Text adds each advance to where the pen is, without compensating
  # for rounding as Array#sum does, so Avenir Next Regular's ten digits,
  # each 580 wide, measure 101.50000000000001 at 17.5, not 101.5.
  def test_a_string_measures_as_core_text_adds_its_advances = assert_equal 101.50000000000001, face(Foundry.new(glyphs: "1234567890".chars.to_h { [it, 580] })).at(17.5).width("1234567890")

  def test_a_string_in_another_encoding_is_measured_by_its_characters = assert_in_delta 118.0, face(AV).at(100).width("AV".encode("UTF-16LE"))
end
