# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A naming table, 'name', version 0, that holds +windows+, strings by name
# ID for Windows in American English, or by name ID and language, in
# UTF-16BE; +macintosh+, strings by name ID for the Macintosh in English, in
# Mac Roman; +unicode+, strings by name ID for the Unicode platform, in
# UTF-16BE; and +others+, strings by name ID in Windows' ShiftJIS encoding,
# which the gem doesn't read, though they are in UTF-16BE.
class Names < Data.define(:windows, :macintosh, :unicode, :others)
  def cast
    records = [*entries(0, 3, 0, unicode, "UTF-16BE"), *entries(1, 0, 0, macintosh, "MACROMAN"), *entries(3, 1, 0x409, windows, "UTF-16BE"), *entries(3, 2, 0x409, others, "UTF-16BE")].sort_by(&:first)
    start = 0
    headers = records.map { |key, data| [*key, data.bytesize, start].pack("n6").tap { start += data.bytesize } }
    [0, records.size, 6 + (12 * records.size)].pack("n3") + headers.join + records.map(&:last).join
  end

  private def entries(platform, encoding, language, strings, charset) = strings.map { |key, string| [[platform, encoding, *Array(key).then { |id, local| [local || language, id] }], string.encode(charset).b] }
end
