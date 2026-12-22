# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class PositioningTest < Minitest::Test
  include Casting

  # Latin A, V, T, o, and W, Greek alpha and nu, Arabic beh and teh, and a
  # space, in an em of 1000, every one 500 wide.
  LETTERS = Foundry.new(glyphs: %w[A V T o W α ν ب ت].push(" ").to_h { [it, 500] })

  # A lookup that kerns A and V by -30, as Avenir Next's does.
  AV = [GlyphPairs.new(pairs: { "AV" => -30 })]

  def kerned(gpos, **more) = face(LETTERS.with(gpos:, **more)).at(100)

  def test_a_pair_kerns_as_the_glyph_positioning_table_says = assert_in_delta 97.0, kerned(Positioning.new(lookups: [AV])).width("AV")

  def test_a_pair_the_lookup_lacks_is_not_kerned = assert_in_delta 100.0, kerned(Positioning.new(lookups: [AV])).width("VA")

  def test_pairs_listed_by_ranges_kern = assert_in_delta 97.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30 }, coverage_form: 2)]])).width("AV")

  def test_a_glyph_past_every_range_is_not_covered = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30 }, coverage_form: 2)]])).width("VA")

  def test_a_glyph_before_a_range_is_not_covered = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "VA" => -30 }, coverage_form: 2)]])).width("AV")

  def test_a_glyph_a_list_doesnt_hold_is_not_covered = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "VA" => -30 })]])).width("AA")

  def test_a_glyph_between_two_of_a_sets_second_glyphs_is_not_kerned = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AT" => -30 })]])).width("AV")

  def test_a_covered_glyph_kerns_only_with_the_glyphs_its_set_lists = assert_in_delta 100.0, kerned(Positioning.new(lookups: [AV])).width("AT")

  def test_a_coverage_table_in_a_format_the_specification_lacks_is_malformed = assert_raises(Fount::Malformed) { kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30 }, coverage_form: 3)]])).width("AV") }

  def test_classes_of_pairs_kern = assert_in_delta 194.0, kerned(Positioning.new(lookups: [[ClassPairs.new(firsts: { "A" => 1, "T" => 1 }, seconds: { "V" => 1, "o" => 1 }, values: { [1, 1] => -30 })]])).width("AVTo")

  def test_classes_defined_both_ways_kern = assert_in_delta 97.0, kerned(Positioning.new(lookups: [[ClassPairs.new(firsts: { "A" => 1 }, seconds: { "V" => 2, "T" => 1 }, values: { [1, 2] => -30 }, class_forms: [1, 2])]])).width("AV")

  def test_a_second_glyph_in_no_class_is_in_class_0 = assert_in_delta 98.0, kerned(Positioning.new(lookups: [[ClassPairs.new(firsts: { "A" => 1 }, seconds: { "V" => 1 }, values: { [1, 0] => -20, [1, 1] => -30 })]])).width("AT")

  def test_a_second_glyph_outside_every_range_of_classes_is_in_class_0 = assert_in_delta 98.0, kerned(Positioning.new(lookups: [[ClassPairs.new(firsts: { "A" => 1 }, seconds: { "V" => 1 }, values: { [1, 0] => -20, [1, 1] => -30 }, class_forms: [1, 2])]])).width("AT")

  def test_a_first_glyph_the_classes_dont_cover_is_not_kerned = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[ClassPairs.new(firsts: { "A" => 1 }, seconds: { "V" => 1 }, values: { [0, 1] => -30, [1, 1] => -30 })]])).width("TV")

  def test_only_the_advance_of_a_value_record_changes_the_width = assert_in_delta 97.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => [[40, 15, -30], [25]] }, formats: [0x07, 0x01])]])).width("AV")

  def test_the_second_glyphs_advance_counts_too = assert_in_delta 96.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => [[-30], [-10]] }, formats: [4, 4])]])).width("AV")

  # A pair whose second glyph's record holds values is set whole, so the
  # next pair a lookup tries starts after it.
  def test_a_pair_whose_second_glyph_moves_ends_the_lookups_pair = assert_in_delta 146.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => [[-30], [-10]], "VA" => [[-40], [0]] }, formats: [4, 4])]])).width("AVA")

  def test_a_pair_whose_second_glyph_stays_lets_it_start_the_next_pair = assert_in_delta 143.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30, "VA" => -40 })]])).width("AVA")

  def test_the_first_subtable_that_has_a_pair_kerns_it = assert_in_delta 97.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30 }), GlyphPairs.new(pairs: { "AV" => -50, "To" => -90 })]])).width("AV")

  def test_a_later_subtable_kerns_a_pair_the_first_lacks = assert_in_delta 91.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30 }), GlyphPairs.new(pairs: { "To" => -90 })]])).width("To")

  def test_each_lookup_adds_its_kerning = assert_in_delta 95.0, kerned(Positioning.new(features: [["kern", [0, 1]]], lookups: [AV, [GlyphPairs.new(pairs: { "AV" => -20 })]])).width("AV")

  def test_a_lookup_shared_by_two_kerning_features_kerns_once = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "latn" => [0, 1] }, features: [["kern", [0]], ["kern", [0]]], lookups: [AV])).width("AV")

  def test_a_lookup_in_an_extension_kerns = assert_in_delta 97.0, kerned(Positioning.new(lookups: [[Extension.new(GlyphPairs.new(pairs: { "AV" => -30 }))]])).width("AV")

  def test_a_lookup_that_adjusts_single_glyphs_is_passed_over = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[SingleAdjustment.new(AV.first)]])).width("AV")

  def test_an_extension_that_adjusts_single_glyphs_is_passed_over = assert_in_delta 100.0, kerned(Positioning.new(lookups: [[Extension.new(SingleAdjustment.new(AV.first))]])).width("AV")

  def test_a_feature_other_than_kerning_is_passed_over = assert_in_delta 100.0, kerned(Positioning.new(features: [["mark", [0]]], lookups: [AV])).width("AV")

  def test_a_required_kerning_feature_kerns = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "latn" => [:required, 0] }, lookups: [AV])).width("AV")

  def test_a_required_feature_other_than_kerning_is_passed_over = assert_in_delta 100.0, kerned(Positioning.new(scripts: { "latn" => [:required, 0] }, features: [["mark", [0]]], lookups: [AV])).width("AV")

  def test_the_default_script_kerns_a_script_the_table_lacks = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "DFLT" => [0] }, lookups: [AV])).width("AV")

  def test_the_lowercase_default_script_kerns_a_script_the_table_lacks = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "dflt" => [0] }, lookups: [AV])).width("AV")

  def test_latin_kerns_a_script_the_table_lacks = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "latn" => [0] }, features: [["kern", [0]]], lookups: [[GlyphPairs.new(pairs: { "αν" => -30 })]])).width("αν")

  def test_a_scripts_own_kerning_comes_before_the_defaults = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "DFLT" => [0], "grek" => [1] }, features: [["kern", [0]], ["kern", [1]]], lookups: [[GlyphPairs.new(pairs: { "αν" => -50 })], [GlyphPairs.new(pairs: { "αν" => -30 })]])).width("αν")

  def test_a_table_without_the_script_or_a_default_doesnt_kern = assert_in_delta 100.0, kerned(Positioning.new(scripts: { "cyrl" => [0] }, lookups: [AV])).width("AV")

  def test_a_script_without_a_default_language_system_doesnt_kern = assert_in_delta 100.0, kerned(Positioning.new(scripts: { "latn" => nil }, lookups: [AV])).width("AV")

  def test_characters_of_two_scripts_dont_kern_with_each_other = assert_in_delta 100.0, kerned(Positioning.new(scripts: { "DFLT" => [0] }, lookups: [[GlyphPairs.new(pairs: { "Aα" => -30 })]])).width("Aα")

  def test_each_script_kerns_by_its_own_lookups = assert_in_delta 191.0, kerned(Positioning.new(scripts: { "grek" => [1], "latn" => [0] }, features: [["kern", [0]], ["kern", [1]]], lookups: [AV, [GlyphPairs.new(pairs: { "αν" => -60 })]])).width("AVαν")

  def test_spaces_and_punctuation_kern_with_the_script_around_them = assert_in_delta 147.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { "A " => -30 })]])).width("A V")

  def test_spaces_and_punctuation_before_any_script_kern_with_the_first = assert_in_delta 97.0, kerned(Positioning.new(lookups: [[GlyphPairs.new(pairs: { " A" => -30 })]])).width(" A")

  def test_a_script_without_a_tag_kerns_by_the_default_script = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "DFLT" => [0] }, lookups: [[GlyphPairs.new(pairs: { "بت" => -30 })]])).width("بت")

  def test_text_of_no_script_kerns_by_the_default_script = assert_in_delta 97.0, kerned(Positioning.new(scripts: { "DFLT" => [0] }, lookups: [[GlyphPairs.new(pairs: { "  " => -30 })]])).width("  ")

  # Each list says that it has 100 numbers, and starts 2 bytes after the one
  # before it.
  def test_features_whose_lookups_overlap_are_malformed = assert_raises(Fount::Malformed) { kerned(SharedPositioning.new(features: Array.new(50) { 302 + (2 * it) }, feature_list: [100].pack("n") * 200, lookups: [204] * 101, lookup_list: "\0" * 6)).width("AV") }

  def test_lookups_whose_subtables_overlap_are_malformed = assert_raises(Fount::Malformed) { kerned(SharedPositioning.new(features: [8], feature_list: [0, 50, *0...50].pack("n*"), lookups: Array.new(50) { 102 + (2 * it) }, lookup_list: [100].pack("n") * 200)).width("AV") }

  def test_the_kerning_table_doesnt_kern_a_face_whose_positioning_kerns = assert_in_delta 97.0, kerned(Positioning.new(lookups: [AV]), kern: [{ "AV" => -50 }]).width("AV")

  def test_the_kerning_table_kerns_a_face_whose_positioning_doesnt = assert_in_delta 95.0, kerned(Positioning.new(features: [["mark", [0]]], lookups: [AV]), kern: [{ "AV" => -50 }]).width("AV")

  def test_the_kerning_table_doesnt_kern_across_scripts = assert_in_delta 100.0, face(LETTERS.with(kern: [{ "Aα" => -50 }])).at(100).width("Aα")
end
