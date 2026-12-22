# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A face whose OS/2 table doesn't give its cap height or x-height, as one
# of a version before 2 doesn't, measures them as the OpenType
# specification says to set them: the tops of the outlines of H and x.
class HeightsTest < Minitest::Test
  include Casting

  # H and x, whose outlines reach 690 and 470 units above the baseline.
  OUTLINED = Foundry.new(glyphs: { "H" => 600, "x" => 500 }, tops: { "H" => 690, "x" => 470 }, os2_version: 1)

  def test_a_faces_cap_height_is_its_hs_top_when_its_os2_table_lacks_it = assert_in_delta 69.0, face(OUTLINED).at(100).cap_height

  def test_a_faces_x_height_is_its_xs_top_when_its_os2_table_lacks_it = assert_in_delta 47.0, face(OUTLINED).at(100).x_height

  def test_an_os2_table_of_the_first_version_lacks_them_too = assert_in_delta 69.0, face(OUTLINED.with(os2_version: 0)).at(100).cap_height

  def test_an_os2_table_that_gives_them_as_0_lacks_them = assert_in_delta 69.0, face(OUTLINED.with(os2_version: 4, cap_height: 0)).at(100).cap_height

  def test_an_os2_table_that_gives_them_is_read_first = assert_in_delta 70.0, face(OUTLINED.with(os2_version: 4)).at(100).cap_height

  def test_outlines_found_by_long_offsets_measure_alike = assert_in_delta 47.0, face(OUTLINED.with(long_offsets: true)).at(100).x_height

  def test_a_face_without_an_h_has_no_cap_height = assert_in_delta 0.0, face(OUTLINED.with(glyphs: { "x" => 500 })).at(100).cap_height

  def test_a_face_without_an_h_does_not_measure_its_missing_glyph = assert_in_delta 0.0, face(OUTLINED.with(glyphs: { "x" => 500 }, tops: { "x" => 470 }, notdef_top: 777)).at(100).cap_height

  def test_a_face_without_an_x_does_not_measure_its_missing_glyph = assert_in_delta 0.0, face(OUTLINED.with(glyphs: { "H" => 600 }, tops: { "H" => 690 }, notdef_top: 777)).at(100).x_height

  def test_a_face_without_a_character_map_does_not_measure_its_missing_glyph = assert_in_delta 0.0, face(OUTLINED.with(cmaps: [], notdef_top: 777)).at(100).cap_height

  def test_an_h_without_an_outline_has_no_height = assert_in_delta 0.0, face(OUTLINED.with(tops: { "x" => 470 })).at(100).cap_height

  def test_a_face_without_truetype_outlines_has_no_height_to_measure = assert_in_delta 0.0, face(OUTLINED.with(tops: {})).at(100).cap_height
end
