# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FontFileTest < Minitest::Test
  include Casting

  def test_a_font_file_holds_one_face = assert_equal 1, Fount::FontFile.new(cast(Foundry.new.cast)).faces.size

  def test_a_font_file_of_cff_outlines_is_read_alike = assert_in_delta 70.0, face_of(Foundry.sfnt(Foundry.new.tables, at: 0, version: 0x4F54544F)).at(100).cap_height

  def test_a_font_file_of_apples_truetype_version_is_read_alike = assert_in_delta 70.0, face_of(Foundry.sfnt(Foundry.new.tables, at: 0, version: 0x74727565)).at(100).cap_height

  def test_a_collection_holds_each_of_its_faces = assert_equal [70.0, 90.0], Fount::FontFile.new(cast(Foundry.collection(Foundry.new, Foundry.new(cap_height: 900)), name: "proof.ttc")).faces.map { it.at(100).cap_height }

  def test_a_collection_of_one_face_holds_it = assert_equal 1, Fount::FontFile.new(cast(Foundry.collection(Foundry.new))).faces.size

  def test_a_file_that_holds_no_font_is_malformed = assert_raises(Fount::Malformed) { Fount::FontFile.new(cast(["wOF2", 0, 0, 0, 0].pack("a4nnnn"))).faces }

  def test_an_empty_file_is_malformed = assert_raises(Fount::Malformed) { Fount::FontFile.new(cast("")).faces }

  # The last table, hhea, cut off after its ascender.
  def test_a_font_file_cut_short_is_malformed = assert_raises(Fount::Malformed) { face_of(Foundry.sfnt(Foundry.new.tables.slice("OS/2", "head", "hhea"), at: 0).then { it.byteslice(0, it.bytesize - 30) }).at(10).ascent }

  def test_a_face_without_a_table_it_needs_is_malformed = assert_raises(Fount::Malformed) { face_of(Foundry.sfnt(Foundry.new.tables.except("hhea"), at: 0)).at(10).ascent }

  def test_a_table_that_ends_before_a_field_is_malformed = assert_raises(Fount::Malformed) { face_of(Foundry.sfnt(Foundry.new.tables.merge("hhea" => Foundry.new.tables.fetch("hhea").byteslice(0, 8)), at: 0)).at(10).line_gap }

  private def face_of(bytes) = Fount::FontFile.new(cast(bytes)).faces.first
end
