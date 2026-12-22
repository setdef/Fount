# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class KerningTest < Minitest::Test
  include Casting

  # A, V, T, and o, in an em of 1000.
  LETTERS = Foundry.new(glyphs: { "A" => 600, "V" => 580, "T" => 560, "o" => 520 })

  # Avenir Next Regular's kerning of A and V, and of T and o.
  KERNED = LETTERS.with(kern: [{ "AV" => -30, "To" => -96 }])

  def test_a_kerned_pair_is_as_much_narrower_as_its_kerning = assert_in_delta 115.0, face(KERNED).at(100).width("AV")

  def test_each_pair_of_a_string_is_kerned = assert_in_delta 213.4, face(KERNED).at(100).width("AVTo")

  def test_a_pair_the_table_lacks_is_not_kerned = assert_in_delta 114.0, face(KERNED).at(100).width("VT")

  def test_a_pair_kerns_only_in_its_order = assert_in_delta 118.0, face(KERNED).at(100).width("VA")

  def test_a_face_without_kerning_sets_each_character_at_its_advance = assert_in_delta 118.0, face(LETTERS).at(100).width("AV")

  def test_a_string_of_one_character_is_not_kerned = assert_in_delta 60.0, face(KERNED).at(100).width("A")

  def test_apples_layout_kerns_the_same = assert_in_delta 115.0, face(KERNED.with(kern_layout: :apple)).at(100).width("AV")

  def test_each_subtable_adds_its_kerning = assert_in_delta 113.0, face(LETTERS.with(kern: [{ "AV" => -30 }, { "AV" => -20 }])).at(100).width("AV")

  def test_each_of_apples_subtables_adds_its_kerning = assert_in_delta 113.0, face(LETTERS.with(kern: [{ "AV" => -30 }, { "AV" => -20 }], kern_layout: :apple)).at(100).width("AV")

  # Avenir Next's subtable of 10,920 pairs says it is 65534 bytes long.
  def test_a_subtable_of_pairs_is_as_long_as_its_pairs_whatever_length_it_says = assert_in_delta 113.0, face(LETTERS.with(kern: [[0x01, { "AV" => -30 }, 0, 65534], { "AV" => -20 }])).at(100).width("AV")

  def test_a_subtable_in_another_format_is_passed_over = assert_in_delta 115.0, face(LETTERS.with(kern: [:format2, { "AV" => -30 }])).at(100).width("AV")

  def test_an_apple_subtable_in_another_format_is_passed_over = assert_in_delta 115.0, face(LETTERS.with(kern: [:format2, { "AV" => -30 }], kern_layout: :apple)).at(100).width("AV")

  def test_a_vertical_subtable_is_passed_over = assert_in_delta 118.0, face(LETTERS.with(kern: [[0x00, { "AV" => -30 }]])).at(100).width("AV")

  def test_a_subtable_of_minimums_is_passed_over = assert_in_delta 118.0, face(LETTERS.with(kern: [[0x03, { "AV" => -30 }]])).at(100).width("AV")

  def test_a_cross_stream_subtable_is_passed_over = assert_in_delta 118.0, face(LETTERS.with(kern: [[0x05, { "AV" => -30 }]])).at(100).width("AV")

  def test_an_apple_vertical_subtable_is_passed_over = assert_in_delta 118.0, face(LETTERS.with(kern: [[0x80, { "AV" => -30 }]], kern_layout: :apple)).at(100).width("AV")

  def test_an_apple_cross_stream_subtable_is_passed_over = assert_in_delta 118.0, face(LETTERS.with(kern: [[0x40, { "AV" => -30 }]], kern_layout: :apple)).at(100).width("AV")

  def test_an_apple_subtable_of_variations_is_passed_over = assert_in_delta 118.0, face(LETTERS.with(kern: [[0x20, { "AV" => -30 }]], kern_layout: :apple)).at(100).width("AV")

  # A subtable of 0 bytes would be followed by itself without end.
  { "a subtable" => [:open_type, 0x01, 2, [0, 5]], "an apple subtable" => [:apple, 0x00, 0, [0, 7]] }.each do |name, (kern_layout, coverage, format, lengths)|
    lengths.each do |length|
      define_method(:"test_#{name.tr(' ', '_')}_of_#{length}_bytes_before_another_is_malformed") { assert_raises(Fount::Malformed) { face(LETTERS.with(kern: [[coverage, {}, format, length], { "AV" => -30 }], kern_layout:)).at(100).width("AV") } }

      define_method(:"test_#{name.tr(' ', '_')}_that_says_it_is_#{length}_bytes_long_may_be_the_last") { assert_in_delta 115.0, face(LETTERS.with(kern: [{ "AV" => -30 }, [coverage, {}, format, length]], kern_layout:)).at(100).width("AV") }
    end
  end

  # Of the OpenType layout's subtables, a table can have 65,535.
  %i[open_type apple].each do |kern_layout|
    define_method(:"test_a_table_in_#{kern_layout}_layout_may_have_thousands_of_subtables") { assert_in_delta 115.0, face(LETTERS.with(kern: [*[{}] * 20_000, { "AV" => -30 }], kern_layout:)).at(100).width("AV") }
  end

  def test_a_table_that_ends_before_its_last_subtable_is_malformed = assert_raises(Fount::Malformed) { face_with(LETTERS.tables.merge("kern" => [0x00010000, 0xFFFFFFFF, 16, 0, 0, 0, 0, 0].pack("NNNCCnnn"))).at(100).width("AV") }

  # Core Text moves the pen by each glyph's scaled advance and then by its
  # scaled kerning, so that Avenir Next Regular's "To", whose T and o are
  # 570 and 611 wide and kern by -96, measures 18.987500000000004 at 17.5,
  # not the 18.9875 that scaling the sum of the three gives.
  def test_a_kerned_string_measures_as_core_text_adds_it = assert_equal 18.987500000000004, face(Foundry.new(glyphs: { "T" => 570, "o" => 611 }, kern: [{ "To" => -96 }])).at(17.5).width("To")

  private def face_with(tables) = Fount::FontFile.new(cast(Foundry.sfnt(tables, at: 0))).faces.first
end
