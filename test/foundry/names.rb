# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A naming table, 'name', that holds +windows+, strings by name
# ID for Windows in American English, or by name ID and language, in
# UTF-16BE; +macintosh+, strings by name ID for the Macintosh in English, in
# Mac Roman; +unicode+, strings by name ID for the Unicode platform, in
# UTF-16BE; and +others+, strings by name ID in Windows' ShiftJIS encoding,
# which the gem doesn't read, though they are in UTF-16BE. The table is of
# version 1 when +tags+ lists any language tags, the first of which language
# ID 0x8000 stands for, and of version 0 otherwise.
class Names < Data.define(:windows, :macintosh, :unicode, :others, :tags)
  def cast
    records = [*entries(0, 3, 0, unicode, "UTF-16BE"), *entries(1, 0, 0, macintosh, "MACROMAN"), *entries(3, 1, 0x409, windows, "UTF-16BE"), *entries(3, 2, 0x409, others, "UTF-16BE")].sort_by(&:first)
    start = 0
    headers = records.map { |key, data| [*key, data.bytesize, start].pack("n6").tap { start += data.bytesize } }
    tagged = languages
    tag_records = tagged.map { |data| [data.bytesize, start].pack("n2").tap { start += data.bytesize } }
    counted = tags.empty? ? "" : [tags.size].pack("n") + tag_records.join
    [tags.empty? ? 0 : 1, records.size, 6 + (12 * records.size) + counted.bytesize].pack("n3") + headers.join + counted + records.map(&:last).join + tagged.join
  end

  private def languages = tags.map { it.encode("UTF-16BE").b }

  private def entries(platform, encoding, language, strings, charset) = strings.map { |key, string| [[platform, encoding, *Array(key).then { |id, local| [local || language, id] }], string.encode(charset).b] }
end
