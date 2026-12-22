# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class SourceTest < Minitest::Test
  include Casting

  # No computer can give a program this much memory, so Ruby raises
  # NoMemoryError for a read that asks for all of it.
  BEYOND_MEMORY = 2 ** 62

  def test_a_read_past_the_end_takes_no_memory_for_the_bytes_the_file_lacks = assert_raises(Fount::Malformed) { source.read(0, BEYOND_MEMORY) }

  def test_a_read_that_starts_past_the_end_takes_no_memory_either = assert_raises(Fount::Malformed) { source.read(10, BEYOND_MEMORY) }

  private def source = Fount.const_get(:Source).new(cast("font"))
end
