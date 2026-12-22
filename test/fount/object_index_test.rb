# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The compact font format keeps its glyphs' programs, its subroutines, and
# its dictionaries in indexes, whose offsets take up 1 to 4 bytes each.
class ObjectIndexTest < Minitest::Test
  # The offsets of the objects "ab", "", and "c", and the objects.
  OFFSETS = [1, 3, 3, 4].freeze

  def test_an_index_gives_each_object_by_its_number = assert_equal ["ab", "", "c"], objects(index([3, 1, *OFFSETS].pack("nC*")))

  { 2 => "n4", 4 => "N4" }.each do |width, format|
    define_method(:"test_offsets_may_take_up_#{width}_bytes") { assert_equal ["ab", "", "c"], objects(index([3, width].pack("nC") + OFFSETS.pack(format))) }
  end

  def test_offsets_may_take_up_3_bytes = assert_equal ["ab", "", "c"], objects(index([3, 3].pack("nC") + OFFSETS.map { [0, 0, it].pack("C3") }.join))

  def test_a_count_may_take_up_4_bytes = assert_equal ["ab", "", "c"], objects(index([3, 1, *OFFSETS].pack("NC*"), 4))

  def test_another_index_may_follow = assert_equal "a", index([1, 1, 1, 3].pack("nC*") + "ab#{[1, 1, 1, 2].pack('nC*')}", 2).following[0]

  def test_an_index_without_objects_is_its_count_alone = assert_equal "a", index([0, 1, 1, 1, 2].pack("nnC*")).following[0]

  {
    "an object before the first" => [[3, 1, *OFFSETS], -1],
    "an object after the last" => [[3, 1, *OFFSETS], 3],
    "an object that ends before it starts" => [[1, 1, 3, 1], 0],
    "an object past the end of the font" => [[1, 1, 1, 9], 0],
    "offsets of no width" => [[1, 0, 1, 1], 0],
    "offsets of 5 bytes" => [[1, 5, *[0] * 20], 0],
  }.each do |name, (bytes, number)|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_raises(Fount::Malformed) { index(bytes.pack("nC*"))[number] } }
  end

  private def index(header, count_width = 2) = Fount.const_get(:ObjectIndex).new(Fount.const_get(:Bytes).of("#{header}abc"), count_width)

  private def objects(index) = Array.new(index.count) { index[it] }
end
