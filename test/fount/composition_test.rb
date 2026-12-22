# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Glyphs composed of other glyphs, as an accented letter is of a letter and
# an accent.
class CompositionTest < Minitest::Test
  include Casting

  E = Drawing.of([[100, 0], [300, 0], [300, 200]])

  ACUTE = Drawing.of([[10, 20], [60, 20], [10, 80]])

  UNPLACED = [[100.0, 0.0], [300.0, 0.0], [300.0, 200.0]].freeze

  # The coordinates of each contour of the glyph composed of +parts+.
  def composed(*parts, drawings: {}, **) = coordinates(face(foundry({ "é" => Composite.of(*parts), **drawings }, **)).outline("é"))

  def test_components_are_put_together_in_their_order = assert_equal [UNPLACED, [[110.0, 220.0], [160.0, 220.0], [110.0, 280.0]]], composed(Part.of("e"), Part.of("´", 100, 200))

  def test_an_offset_can_be_a_byte = assert_equal [[[50.0, -60.0], [250.0, -60.0], [250.0, 140.0]]], composed(Part.of("e", -50, -60, bytes: true))

  def test_a_component_is_scaled_before_it_is_moved = assert_equal [[[100.0, 60.0], [200.0, 60.0], [200.0, 160.0]]], composed(Part.of("e", 50, 60, matrix: [0.5]))

  def test_a_component_can_be_scaled_by_another_factor_along_each_axis = assert_equal [[[-50.0, 60.0], [-250.0, 60.0], [-250.0, 160.0]]], composed(Part.of("e", 50, 60, matrix: [-1, 0.5]))

  def test_a_component_can_be_sheared_and_turned = assert_equal [[[150.0, 85.0], [350.0, 135.0], [450.0, 335.0]]], composed(Part.of("e", 50, 60, matrix: [1, 0.25, 0.5, 1]))

  def test_an_offset_can_be_scaled_with_its_component = assert_equal [[[75.0, 15.0], [175.0, 15.0], [175.0, 65.0]]], composed(Part.of("e", 50, 60, matrix: [0.5, 0.25], flags: 0x0800))

  def test_an_offset_flagged_as_scaled_and_as_not_is_not = assert_equal [[[100.0, 60.0], [200.0, 60.0], [200.0, 160.0]]], composed(Part.of("e", 50, 60, matrix: [0.5], flags: 0x1800))

  # Core Text lengthens the offset by the scale, and doesn't turn it.
  def test_a_turned_components_scaled_offset_keeps_its_direction = assert_equal [[[50.0, 160.0], [50.0, 360.0], [-150.0, 360.0]]], composed(Part.of("e", 50, 60, matrix: [0, 1, -1, 0], flags: 0x0800))

  def test_a_component_can_be_placed_by_matching_two_points = assert_equal [[300.0, 200.0], [350.0, 200.0], [300.0, 260.0]], composed(Part.of("e"), Part.of("´", 2, 0, match: true)).last

  def test_a_matched_point_can_be_in_any_component_before = assert_equal [[510.0, 80.0], [560.0, 80.0], [510.0, 140.0]], composed(Part.of("e"), Part.of("´", 500, 0), Part.of("´", 5, 0, match: true, bytes: true)).last

  def test_points_match_once_the_component_is_scaled = assert_equal [[300.0, 170.0], [325.0, 170.0], [300.0, 200.0]], composed(Part.of("e"), Part.of("´", 2, 2, match: true, matrix: [0.5])).last

  def test_each_component_is_put_at_its_left_side_bearing = assert_equal [[[80.0, 60.0], [280.0, 60.0], [280.0, 260.0]]], composed(Part.of("e", 50, 60), bearings: { "e" => 30 })

  # Core Text places a composed glyph by its components alone.
  def test_a_composed_glyphs_left_side_bearing_doesnt_move_it = assert_equal [UNPLACED], composed(Part.of("e"), bearings: { "é" => 40 })

  def test_a_component_can_be_composed_too = assert_equal [[[60.0, 50.0], [110.0, 50.0], [110.0, 100.0]]], composed(Part.of("ê", 10, 20, matrix: [0.5]), drawings: { "ê" => Composite.of(Part.of("e", 50, 60, matrix: [0.5])) })

  def test_a_component_without_an_outline_adds_nothing = assert_equal [UNPLACED], composed(Part.of(" "), Part.of("e"))

  def test_implied_points_are_worked_out_where_the_composition_puts_them = assert_equal [50.0, 45.0], face(foundry({ "é" => Composite.of(Part.of("e", matrix: [0.5])), "e" => Drawing.of([[0, 0], [0, 90, :off], [200, 90, :off], [200, 0]]) })).outline("é").contours.first.segments.first.to.then { [it.x, it.y] }

  def test_glyphs_nest_16_deep = assert_equal [[[116.0, 0.0], [316.0, 0.0], [316.0, 200.0]]], coordinates(nested(16))

  def test_glyphs_nested_deeper_are_malformed = assert_raises(Fount::Malformed) { nested(17) }

  def test_a_glyph_composed_of_itself_is_malformed = assert_malformed(Part.of("é"))

  def test_two_glyphs_composed_of_each_other_are_malformed = assert_malformed(Part.of("ê"), drawings: { "ê" => Composite.of(Part.of("é")) })

  def test_a_component_the_face_lacks_is_malformed = assert_malformed(Part.of("e"), Part.of(77))

  def test_a_composition_cut_short_is_malformed = assert_malformed(Part.of("e", flags: 0x20))

  def test_a_match_with_a_point_not_yet_composed_is_malformed = assert_malformed(Part.of("e"), Part.of("´", 3, 0, match: true))

  def test_a_match_with_a_point_the_component_lacks_is_malformed = assert_malformed(Part.of("e"), Part.of("´", 0, 3, match: true))

  # A 'maxp' table counts the points of a composite glyph in 16 bits.
  def test_a_composition_of_more_than_65535_points_is_malformed
    heavy = Drawing.of(Array.new(20_000) { [0, 0] }, form: :packed)

    assert_equal 60_000, composed(*Array.new(3) { Part.of("e") }, drawings: { "e" => heavy }).sum(&:size)
    assert_malformed(*Array.new(4) { Part.of("e") }, drawings: { "e" => heavy })
  end

  # Sixteen glyphs, each composed of the next 50 times, would take 50 to the
  # 16th power readings if each component were read anew.
  def test_a_glyph_used_many_times_is_read_once = assert_empty nested(16, width: 50, leaf: nil)

  private def foundry(drawings, **) = Foundry.new(glyphs: { "e" => 600, "´" => 300, "é" => 600, "ê" => 600, " " => 250 }, drawings: { "e" => E, "´" => ACUTE, **drawings }, **)

  private def coordinates(outline) = outline.contours.map { |contour| contour.points.map { [it.x, it.y] } }

  private def assert_malformed(*, **) = assert_raises(Fount::Malformed) { composed(*, **) }

  # The outline of the first of +depth+ glyphs, each composed of the next
  # +width+ times, 1 unit to the right, and the last of the glyph +leaf+.
  private def nested(depth, width: 1, leaf: E)
    chars = ("一".."龥").first(depth + 1)
    drawings = chars.each_cons(2).to_h { |char, component| [char, Composite.of(*Array.new(width) { Part.of(component, 1, 0) })] }
    face(Foundry.new(glyphs: chars.to_h { [it, 600] }, drawings: { **drawings, chars.last => leaf || "" })).outline(chars.first)
  end
end
