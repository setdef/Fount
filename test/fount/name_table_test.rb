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

  private def families(records, storage = STORED) = strings(records, 1, storage:).fetch(1)

  private def strings(records, *ids, storage: STORED) = Fount.const_get(:NameTable).new(Fount.const_get(:Bytes).of(table(records) + storage)).strings(*ids)

  private def table(records) = [0, records.size, 6 + (12 * records.size), *records.flatten].pack("n*")
end
