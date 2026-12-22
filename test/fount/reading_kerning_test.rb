# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Counts the reads of one table's bytes, so that a test can say how often a
# face goes back to a table it has already read.
module CountedReads
  class << self
    attr_accessor :watched, :reads
  end

  private def read(*) = super.tap { CountedReads.reads += 1 if data.equal?(CountedReads.watched) }
end
# Bytes is private to the gem; the test reaches it to count the reads that
# no public method shows.
Fount.const_get(:Bytes).prepend(CountedReads)

class ReadingKerningTest < Minitest::Test
  include Casting

  LETTERS = Foundry.new(glyphs: { "A" => 600, "V" => 580, "T" => 560, "o" => 520 })

  POSITIONED = LETTERS.with(gpos: Positioning.new(lookups: [[GlyphPairs.new(pairs: { "AV" => -30, "To" => -96 })]]))

  KERNED = LETTERS.with(kern: [{ "AV" => -30, "To" => -96 }])

  def watch(table, face)
    CountedReads.watched = face.__send__(:tables)[table].data
    CountedReads.reads = 0
  end

  def test_a_face_reads_a_pair_of_its_glyph_positioning_table_once = assert_no_rereads("GPOS", POSITIONED)

  def test_a_face_reads_a_pair_of_its_kerning_table_once = assert_no_rereads("kern", KERNED)

  def test_a_face_reads_the_kerning_of_a_pair_it_has_not_set_before
    face = face(POSITIONED)
    face.at(10).width("AV")
    watch("GPOS", face)
    face.at(10).width("To")

    assert_predicate CountedReads.reads, :positive?
  end

  # Each of 100 features has the same 100 lookups, and each lookup has the
  # same 100 subtables, so reading each apart takes tens of thousands of reads.
  def test_a_face_reads_the_features_and_lookups_that_share_a_place_once
    pairs = GlyphPairs.new(pairs: { "AV" => -30 }).cast(LETTERS.codes)
    shared = SharedPositioning.new(features: [602] * 100, feature_list: [0, 100, *0...100].pack("n*"), lookups: [202] * 100, lookup_list: [2, 0, 100, *[206] * 100].pack("n*") + pairs)
    face = face(LETTERS.with(gpos: shared))
    watch("GPOS", face)

    assert_in_delta(-1820.0, face.at(1000).width("AV"))
    assert_operator CountedReads.reads, :<, 3000
  end

  private def assert_no_rereads(table, foundry)
    face = face(foundry)
    watch(table, face)
    face.at(10).width("AVTo")
    assert_predicate CountedReads.reads, :positive?, "the first width reads the #{table} table"

    CountedReads.reads = 0
    widths = [10, 12.5, 100].map { face.at(it).width("AVTo") }
    assert_equal 0, CountedReads.reads, "the next widths read the #{table} table again"
    assert_in_delta 213.4, widths.last
  end
end
