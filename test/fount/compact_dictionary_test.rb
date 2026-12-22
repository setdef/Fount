# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A dictionary of the compact font format says where the parts of a font are,
# in numbers whose first byte says how long each is.
class CompactDictionaryTest < Minitest::Test
  # The operator that says where a font's glyphs are.
  GLYPHS = "\x11"

  # Adobe Technical Note 5176, table 4, and the ends of each form's range.
  {
    "\x8B" => 0,
    "\xEF" => 100,
    "\xF6" => 107,
    "\xF7\x00" => 108,
    "\xFA\x7C" => 1000,
    "\xFA\xFF" => 1131,
    "\x1C\x27\x10" => 10_000,
    "\x1D\x00\x01\x86\xA0" => 100_000,
  }.each { |bytes, number| define_method(:"test_#{number}_is_read") { assert_equal number, read(bytes + GLYPHS).offset(17) } }

  { "\x20" => -107, "\x27" => -100, "\xFB\x00" => -108, "\xFE\x7C" => -1000, "\xFE\xFF" => -1131, "\x1C\xD8\xF0" => -10_000, "\x1D\xFF\xFE\x79\x60" => -100_000 }.each do |bytes, number|
    define_method(:"test_minus_#{number.abs}_is_read") { assert_equal({ 17 => [number] }, read(bytes + GLYPHS).entries) }
  end

  def test_an_entry_keeps_its_operands_in_order = assert_equal [3, 200], read("\x8E\xF7\x5C\x12").offsets(18, 2)

  def test_an_operator_may_take_up_two_bytes = assert_equal 1, read("\x8C\x0C\x24").offset(0x0C24)

  # -2.25, and 0.140541E-3, whose digits fill their last byte.
  def test_a_real_number_is_skipped = assert_equal 1, read("\x1E\xE2\xA2\x5F\x1E\x0A\x14\x05\x41\xC3\xFF\x0C\x07\x8C#{GLYPHS}").offset(17)

  def test_an_entry_a_dictionary_lacks_is_no_key = refute read("\x8C\x12").key?(17)

  { "an entry it lacks" => "\x8C\x12", "an entry without operands" => GLYPHS, "an offset before the start" => "\x27#{GLYPHS}", "a number cut off" => "\x1D\x00", "an operator cut off" => "\x0C", "a real number cut off" => "\x1E\x12", "514 operands" => ("\x8B" * 514) + GLYPHS }.each do |name, bytes|
    define_method(:"test_#{name.tr(' ', '_')}_is_malformed") { assert_raises(Fount::Malformed) { read(bytes).offset(17) } }
  end

  private def read(bytes) = Fount.const_get(:CompactDictionary).read(bytes.b)
end
