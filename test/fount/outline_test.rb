# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class OutlineTest < Minitest::Test
  include Casting

  # A triangle, and a bowl whose four points are all control points.
  TRIANGLE = [[100, 0], [300, 0], [300, 200]].freeze

  BOWL = [[0, 0, :off], [200, 0, :off], [200, 100, :off], [0, 100, :off]].freeze

  def outlined(*contours, **) = face(Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => Drawing.of(*contours) }, **)).outline("A")

  def on(x, y) = Fount::Point.new(x, y, true)

  def off(x, y) = Fount::Point.new(x, y, false)

  def coordinates(outline) = outline.contours.map { |contour| contour.points.map { [it.x, it.y] } }

  def test_an_outline_has_each_contour_the_font_file_records = assert_equal [[on(100, 0), on(300, 0), on(300, 200)], [off(0, 0), off(200, 0), off(200, 100), off(0, 100)]], outlined(TRIANGLE, BOWL).contours.map(&:points)

  def test_two_points_on_the_curve_make_a_line = assert_equal [Fount::Line.new(on(100, 0), on(300, 0)), Fount::Line.new(on(300, 0), on(300, 200)), Fount::Line.new(on(300, 200), on(100, 0))], outlined(TRIANGLE).contours.first.segments

  def test_a_point_off_the_curve_controls_a_curve = assert_equal [Fount::Curve.new(on(0, 0), [off(50, 90)], on(100, 0)), Fount::Line.new(on(100, 0), on(0, 0))], outlined([[0, 0], [50, 90, :off], [100, 0]]).contours.first.segments

  def test_two_control_points_imply_a_point_halfway_between_them = assert_equal [Fount::Curve.new(on(0, 0), [off(1, 90)], on(50.5, 90)), Fount::Curve.new(on(50.5, 90), [off(100, 90)], on(100, 0)), Fount::Line.new(on(100, 0), on(0, 0))], outlined([[0, 0], [1, 90, :off], [100, 90, :off], [100, 0]]).contours.first.segments

  def test_a_contour_of_control_points_alone_starts_at_the_point_implied_before_the_first = assert_equal [[0, 50], [100, 0], [200, 50], [100, 100]], outlined(BOWL).contours.first.segments.map { [it.from.x, it.from.y] }

  def test_a_contour_that_starts_off_the_curve_and_ends_on_it_starts_from_its_end = assert_equal [Fount::Curve.new(on(100, 0), [off(50, 90)], on(0, 0)), Fount::Line.new(on(0, 0), on(100, 0))], outlined([[50, 90, :off], [0, 0], [100, 0]]).contours.first.segments

  def test_each_segment_starts_where_the_one_before_it_ends = outlined(TRIANGLE, BOWL).contours.each { |contour| assert_equal contour.segments.map(&:to), contour.segments.rotate.map(&:from) }

  def test_a_contour_of_one_point_is_a_line_from_it_to_itself = assert_equal [Fount::Line.new(on(50, 60), on(50, 60))], outlined([[50, 60]]).contours.first.segments

  def test_coordinates_are_floats = assert(coordinates(outlined(TRIANGLE)).flatten.all?(Float))

  # Baskerville's closing quote records its first contour from x 61 on, with
  # a left side bearing of 100, and Core Text sets it at 100.
  def test_a_glyphs_least_x_is_put_at_its_left_side_bearing = assert_equal [[[139.0, 0.0], [339.0, 0.0], [339.0, 200.0]]], coordinates(outlined(TRIANGLE, bearings: { "A" => 139 }))

  def test_a_glyph_past_the_long_metrics_has_a_left_side_bearing_too = assert_equal [[[130.0, 0.0], [330.0, 0.0], [330.0, 200.0]]], coordinates(face(Foundry.new(glyphs: { "A" => 600, "B" => 600, "C" => 600 }, long_metrics: 2, drawings: { "C" => Drawing.of(TRIANGLE) }, bearings: { "B" => 7, "C" => 130 })).outline("C"))

  def test_a_glyphs_recorded_bounds_say_what_its_least_x_is = assert_equal 110.0, face(Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => Drawing.of(TRIANGLE, left: 90) }, bearings: { "A" => 100 })).outline("A").contours.first.points.first.x

  def test_packed_coordinates_and_repeated_flags_read_alike
    contour = [[0, 0], [10, 0], [20, 5], [30, 10], [30, 300], [-270, 300, :off], [-280, 290], [-280, 100]]

    assert_equal coordinates(outlined(contour)), coordinates(face(Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => Drawing.of(contour, form: :packed) })).outline("A"))
  end

  def test_a_flag_repeated_past_the_last_point_is_read_for_the_points_there_are = assert_equal 3, drawn([1, 0, 0, 0, 0, 2, 0].pack("s>5nn") + [0x39, 200].pack("CC")).contours.first.points.size

  def test_instructions_are_passed_over = assert_equal [[[100.0, 0.0], [300.0, 0.0], [300.0, 200.0]]], coordinates(drawn(Drawing.of(TRIANGLE, instructions: "\x01\x02\x03")))

  def test_a_contour_without_a_point_is_passed_over = assert_equal 2, drawn(Drawing.of(TRIANGLE, [], TRIANGLE)).contours.size

  def test_a_font_gives_the_outline_at_its_size = assert_equal [[1.7675, 0.0], [5.827500000000001, 0.0], [5.2675, 3.5175000000000005]], coordinates(face(Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => Drawing.of([[101, 0], [333, 0], [301, 201]]) })).at(17.5).outline("A")).first

  def test_a_glyph_without_an_outline_has_an_empty_one = assert_empty face(Foundry.new(glyphs: { "A" => 600, " " => 250 }, drawings: { "A" => Drawing.of(TRIANGLE) })).outline(" ")

  def test_a_glyph_of_no_contours_has_an_empty_outline = assert_empty drawn([0, 0, 0, 0, 0].pack("s>5"))

  def test_a_glyph_with_contours_is_not_empty = refute_empty outlined(TRIANGLE)

  def test_a_character_the_face_lacks_has_the_missing_glyphs_outline = assert_equal [[[100.0, 0.0], [300.0, 0.0], [300.0, 200.0]]], coordinates(face(Foundry.new(drawings: { nil => Drawing.of(TRIANGLE) })).outline("Z"))

  def test_only_one_character_has_an_outline = ["", "AB", "e\u0301"].each { |text| assert_raises(ArgumentError) { face(Foundry.new(drawings: { nil => Drawing.of(TRIANGLE) })).outline(text) } }

  def test_a_character_in_another_encoding_has_its_glyphs_outline = refute_empty face(Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => Drawing.of(TRIANGLE) })).outline("A".encode("UTF-16LE"))

  def test_a_face_without_truetype_outlines_is_unsupported = [face, face.at(10)].each { |each| assert_raises(Fount::Unsupported) { each.outline("A") } }

  def test_a_truetype_outline_is_filled_by_the_nonzero_rule = assert_equal %i[nonzero nonzero], [outlined(TRIANGLE), drawn("")].map(&:fill_rule)

  def test_outlines_differ_when_their_fill_rules_do = refute_equal outlined(TRIANGLE), outlined(TRIANGLE).with(fill_rule: :even_odd)

  def test_outlines_are_equal_when_their_parts_are = assert_equal outlined(TRIANGLE, BOWL), outlined(TRIANGLE, BOWL)

  def test_outlines_differ_when_a_point_does = refute_equal outlined(TRIANGLE), outlined([[100, 0], [300, 0], [300, 201]])

  def test_an_outline_and_its_parts_are_frozen
    outline = outlined(TRIANGLE, BOWL)
    contour = outline.contours.last

    [outline, outline.contours, contour, contour.points, contour.points.first, contour.segments, contour.segments.first, contour.segments.first.controls].each { |part| assert_predicate part, :frozen? }
  end

  def test_a_value_keeps_its_parts_when_the_array_it_is_made_from_changes
    parts = [on(1, 2)]
    values = [Fount::Outline.new(parts, :nonzero).contours, Fount::Contour.new(parts, parts).points, Fount::Contour.new(parts, parts).segments, Fount::Curve.new(on(0, 0), parts, on(3, 0)).controls]
    parts.clear

    assert_equal [[on(1, 2)]] * 4, values
  end

  def test_a_description_cut_short_is_malformed = assert_malformed(Drawing.of(TRIANGLE).cast({}).byteslice(0..-7))

  def test_a_description_without_a_whole_header_is_malformed = assert_malformed([1, 0].pack("s>2"))

  def test_contours_that_end_out_of_order_are_malformed = assert_malformed(Drawing.of(TRIANGLE, TRIANGLE, ends: [5, 2]))

  def test_a_description_that_ends_before_it_starts_is_malformed = assert_raises(Fount::Malformed) { located([0, 0, 40, 34]).outline("B") }

  def test_a_description_past_the_end_of_the_glyph_data_is_malformed = assert_raises(Fount::Malformed) { located([0, 0, 34, 5000]).outline("B") }

  private def drawn(drawing) = face(Foundry.new(glyphs: { "A" => 600 }, drawings: { "A" => drawing })).outline("A")

  private def assert_malformed(drawing) = assert_raises(Fount::Malformed) { drawn(drawing) }

  # A face of A and B whose descriptions start at +offsets+.
  private def located(offsets) = Foundry.new(glyphs: { "A" => 600, "B" => 600 }, long_offsets: true, drawings: { "A" => Drawing.of(TRIANGLE), "B" => Drawing.of(TRIANGLE) }).tables.merge("loca" => offsets.pack("N*")).then { Fount::FontFile.new(cast(Foundry.sfnt(it, at: 0))).faces.first }
end
