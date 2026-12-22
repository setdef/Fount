# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# Records may share a string, and each takes up 12 bytes and can say that its
# string is 65,535 bytes long, so a small table can stand for gigabytes.
class NameTableTest < Minitest::Test
  # "Proof Sans" in UTF-16BE, 20 bytes long.
  STORED = "Proof Sans".encode("UTF-16BE").b

  LANGUAGES = (0x401..0x440)

  def test_a_string_that_records_share_is_read_once = assert_equal ["Proof Sans"], families(LANGUAGES.map { [3, 1, it, 1, 20, 0] })

  def test_a_string_that_records_of_two_ids_share_is_each_ones = assert_equal({ 1 => ["Proof Sans"], 16 => ["Proof Sans"] }, strings([[3, 1, 0x409, 1, 20, 0], [3, 1, 0x409, 16, 20, 0]], 16, 1))

  # A Unicode string is read the same for Windows as for Unicode's platform,
  # but not for the Macintosh.
  def test_bytes_that_records_share_are_read_in_each_character_set = assert_equal ["\u5072" * 16, "Pr" * 16], families([[0, 3, 0, 1, 32, 0], [1, 0, 0, 1, 32, 0], [3, 1, 0x409, 1, 32, 0]], "Pr" * 16)

  # As a compiler may, which stores a family's name inside its styles'.
  def test_strings_may_overlap = assert_equal ["Proof Sans", "Proof"], families([[3, 1, 0x409, 1, 20, 0], [3, 1, 0x40C, 1, 10, 0]])

  def test_strings_longer_than_their_table_together_are_malformed = assert_raises(Fount::Malformed) { families(LANGUAGES.map { [3, 1, it, 1, 20, it - 0x401] }, STORED * 5) }

  # A name of the Unicode platform in the language of the first tag, and
  # one of the Macintosh in English, which comes first unless that tag is.
  TAGGED = [[0, 3, 0x8000, 1, 20, 0], [1, 0, 0, 1, 5, 20]].freeze

  MACINTOSH = ["Proof", "Proof Sans"].freeze

  # A count of tags, and a tag's length and offset, are whatever the font file
  # holds, and a tag the table doesn't have is another language.
  def test_a_tag_that_isnt_in_the_table_is_another_language = [[1, 0xFFFF, 25], [1, 4, 0xFFFF], [1, 4, 27], [0, 4, 25]].each { assert_equal MACINTOSH, tagged(it), it.inspect }

  # The count is of 65,535 tags, and the name's language ID stands for the
  # 32,768th, whose record is far past the end of the table.
  def test_a_tag_record_past_the_end_of_the_table_is_none
    records = [[0, 3, 0xFFFF, 1, 20, 0], TAGGED.last]

    assert_equal MACINTOSH, families(records, "#{STORED}Proof", version: 1, after: [0xFFFF, 4, 25])
  end

  # A table of version 1 that ends after its name records, whose strings are
  # its first bytes.
  def test_a_table_that_ends_before_its_count_of_tags_has_none
    bytes = [1, 2, 0, 0, 3, 0x8000, 1, 4, 0, 1, 0, 0, 1, 2, 0].pack("n*")

    assert_equal ["\0\u0001", "\u0001\u0002"], Fount.const_get(:NameTable).new(Fount.const_get(:Bytes).of(bytes)).strings(1).fetch(1)
  end

  # The families of a version 1 table whose one tag record holds +record+,
  # its count of tags, its length, and its offset, and whose strings end in
  # the tag en, at byte 25.
  private def tagged(record) = families(TAGGED, "#{STORED}Proof\0e\0n".b, version: 1, after: record)

  private def families(records, storage = STORED, **header) = strings(records, 1, storage:, **header).fetch(1)

  private def strings(records, *ids, storage: STORED, **header) = Fount.const_get(:NameTable).new(Fount.const_get(:Bytes).of(table(records, **header) + storage)).strings(*ids)

  # The table up to its strings, with +after+ following its name records.
  private def table(records, version: 0, after: []) = [version, records.size, 6 + (12 * records.size) + (2 * after.size), *records.flatten, *after].pack("n*")
end
