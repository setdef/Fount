# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FaceTest < Minitest::Test
  include Casting

  # A face of a typographic family of more than four styles, as Avenir
  # Next's Demi Bold Italic is.
  DEMI = Foundry.new(names: { 1 => "Proof Sans Demi", 2 => "Italic", 16 => "Proof Sans", 17 => "Demi Bold Italic" }, weight: 600)

  def test_a_faces_family_is_its_typographic_family = assert_equal "Proof Sans", face(DEMI).family

  def test_a_face_without_a_typographic_family_is_of_its_family = assert_equal "Proof Sans", face.family

  def test_a_faces_style_is_its_typographic_subfamily = assert_equal "Demi Bold Italic", face(DEMI).style

  def test_a_face_without_a_typographic_subfamily_is_of_its_subfamily = assert_equal "Regular", face.style

  def test_a_face_names_its_family_by_its_macintosh_name_when_it_has_no_other = assert_equal "Proof Mac", face(Foundry.new(names: {}, mac_names: { 1 => "Proof Mac", 2 => "Bold" })).family

  def test_a_face_names_its_family_by_its_unicode_platform_name_when_it_has_no_other = assert_equal "Proof Uni", face(Foundry.new(names: {}, unicode_names: { 1 => "Proof Uni" })).family

  def test_a_face_names_its_family_in_windows_english_before_the_unicode_platform = assert_equal "Proof Sans", face(Foundry.new(unicode_names: { 1 => "Proof Uni" })).family

  def test_a_face_names_its_family_by_its_unicode_platform_name_before_another_language = assert_equal "Proof Uni", face(Foundry.new(names: { [1, 0x404] => "校樣" }, unicode_names: { 1 => "Proof Uni" })).family

  # macOS's Al Nile lists its Unicode platform record before its Arabic one.
  def test_the_order_of_records_doesnt_put_another_language_first = assert_equal "Proof Uni", face_listing_names_backwards(Foundry.new(names: { [1, 0x404] => "校樣" }, unicode_names: { 1 => "Proof Uni" })).family

  def test_a_face_names_its_family_in_macintosh_english_before_another_language_for_windows = assert_equal "Proof Mac", face(Foundry.new(names: { [1, 0x404] => "校樣" }, mac_names: { 1 => "Proof Mac" })).family

  # macOS's Thonburi Bold names its style in Chinese for Windows, and in
  # English for the Macintosh alone.
  def test_a_face_names_its_style_in_macintosh_english_before_another_language_for_windows = assert_equal "Bold", face(Foundry.new(names: { 1 => "Proof Sans", [2, 0x404] => "粗體" }, mac_names: { 2 => "Bold" })).style

  # The Macintosh's French is 1.
  def test_a_faces_names_come_in_the_order_of_their_platforms_and_languages
    names = { names: { [1, 0x404] => "校樣", 1 => "Proof Sans" }, unicode_names: { 1 => "Proof Uni" }, mac_names: { [1, 1] => "Preuve", 1 => "Proof Mac" } }

    assert_equal ["Proof Sans", "Proof Uni", "Proof Mac", "校樣", "Preuve"], face(Foundry.new(**names)).families
  end

  # The Macintosh's French is 1.
  def test_a_face_names_its_family_in_macintosh_english_before_another_language = assert_equal "Proof Mac", face_listing_names_backwards(Foundry.new(names: {}, mac_names: { 1 => "Proof Mac", [1, 1] => "Preuve" })).family

  # Enough names that a sort which didn't keep their order would move some.
  def test_a_faces_names_that_rank_alike_keep_the_order_of_their_records
    languages = (0x401..0x440).reject { it == 0x409 }

    assert_equal languages.map { "Proof #{it}" }, face(Foundry.new(names: languages.to_h { [[1, it], "Proof #{it}"] })).families
  end

  # Traditional Chinese, 0x404, comes before American English in the table.
  def test_a_face_names_its_family_in_english_before_another_language = assert_equal "Proof Sans", face(Foundry.new(names: { [1, 0x404] => "校樣", 1 => "Proof Sans" })).family

  def test_a_face_is_of_its_family_in_another_language = assert face(Foundry.new(names: { [1, 0x404] => "校樣", 1 => "Proof Sans" })).family?("校樣")

  def test_a_name_in_an_encoding_the_gem_doesnt_read_is_passed_over = assert_equal "Proof Mac", face(Foundry.new(names: {}, mac_names: { 1 => "Proof Mac" }, other_names: { 1 => "Proof Symbol" })).family

  def test_a_face_without_a_family_name_has_an_empty_one = assert_equal "", face(Foundry.new(names: {})).family

  def test_a_face_is_of_its_typographic_family = assert face(DEMI).family?("Proof Sans")

  def test_a_face_is_of_its_family = assert face(DEMI).family?("Proof Sans Demi")

  def test_a_face_is_of_its_macintosh_family = assert face(DEMI.with(mac_names: { 1 => "Proof Sans DemiBold" })).family?("Proof Sans DemiBold")

  def test_a_family_matches_in_any_case = assert face(DEMI).family?("proof SANS")

  def test_a_face_is_not_of_another_family = refute face(DEMI).family?("Proof Serif")

  def test_a_faces_weight_is_its_weight_class = assert_equal 600, face(DEMI).weight

  def test_a_face_is_upright_by_default = refute_predicate face, :italic?

  def test_a_face_is_italic_when_its_selection_says_so = assert_predicate face(Foundry.new(fs_selection: 0x0001)), :italic?

  def test_a_face_is_italic_when_its_selection_says_it_is_oblique = assert_predicate face(Foundry.new(fs_selection: 0x0200)), :italic?

  # Avenir Next's Bold Italic sets the italic bit of its macStyle alone.
  def test_a_face_is_italic_when_its_header_says_so = assert_predicate face(Foundry.new(mac_style: 0x0002)), :italic?

  # Avenir Next's Ultra Light Italic gives only its italic angle.
  def test_a_face_is_italic_when_it_slants = assert_predicate face(Foundry.new(italic_angle: -10.0)), :italic?

  def test_a_face_without_a_postscript_table_doesnt_slant = refute_predicate Fount::FontFile.new(cast(Foundry.sfnt(Foundry.new.tables.except("post"), at: 0))).faces.first, :italic?

  # Apple's Courier has no OS/2 table, and says in its font header only
  # whether a face is bold, italic, or both.
  def test_a_face_without_an_os2_table_is_regular_unless_its_header_says_bold = assert_equal [400, 700], [Foundry.new, Foundry.new(mac_style: 0x0001)].map { unmeasured(it).weight }

  def test_a_face_without_an_os2_table_is_italic_when_its_header_says_so = assert_predicate unmeasured(Foundry.new(mac_style: 0x0002)), :italic?

  def test_a_face_without_an_os2_table_is_upright_unless_it_says_otherwise = refute_predicate unmeasured(Foundry.new), :italic?

  def test_a_face_without_an_os2_table_measures_its_heights_from_its_outlines = assert_equal [69.0, 47.0], unmeasured(Foundry.new(glyphs: { "H" => 600, "x" => 500 }, tops: { "H" => 690, "x" => 470 })).at(100).then { [it.cap_height, it.x_height] }

  def test_a_bold_face_is_not_italic_for_it = refute_predicate face(Foundry.new(fs_selection: 0x0020, mac_style: 0x0001)), :italic?

  # A face whose naming table lists its records from last to first, as a
  # font file may, though the specification sorts them.
  private def face_listing_names_backwards(foundry)
    name = foundry.tables.fetch("name")
    count = name.unpack1("@2n")
    records = name.byteslice(6, 12 * count).bytes.each_slice(12).to_a.reverse.flatten.pack("C*")
    Fount::FontFile.new(cast(Foundry.sfnt(foundry.tables.merge("name" => name.byteslice(0, 6) + records + name.byteslice((6 + (12 * count))..)), at: 0))).faces.first
  end

  private def unmeasured(foundry) = Fount::FontFile.new(cast(Foundry.sfnt(foundry.tables.except("OS/2"), at: 0))).faces.first
end
