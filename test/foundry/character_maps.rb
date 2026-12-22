# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A character to glyph index mapping table, 'cmap', that maps each code of
# +codes+ to its glyph in each subtable that +cmaps+ lists, by its platform,
# its encoding, and its form:
#
# :deltas:: format 4, a segment for each code, mapped by its delta.
# :array:: format 4, one segment from the first code to the last, mapped
#          through the glyph ID array, with a delta of -1, and with the
#          missing glyph for each code between them that +codes+ lacks.
# :groups:: format 12, a group for each code.
# :trimmed:: format 6, the codes below 256 from the first.
class CharacterMaps < Data.define(:codes, :cmaps)
  def cast
    subtables = cmaps.map { |*, form| __send__(form) }
    start = 4 + (8 * cmaps.size)
    records = cmaps.zip(subtables).map { |(platform, encoding), subtable| [platform, encoding, start].pack("nnN").tap { start += subtable.bytesize } }
    [0, cmaps.size].pack("nn") + records.join + subtables.join
  end

  private def basic = codes.select { |code, _| code < 0xFFFF }.sort

  private def deltas = segments(basic.map { |code, glyph| [code, code, glyph - code, 0] }, [])

  # The range offset of the first of two segments reaches past both range
  # offsets to the start of the glyph ID array.
  private def array = ((basic.first.first)..(basic.last.first)).then { |range| segments([[range.first, range.last, -1, 4]], range.map { codes[it]&.succ || 0 }) }

  # Segments, each its start, end, delta, and range offset, and the last
  # segment, which maps 0xFFFF to the missing glyph.
  private def segments(each, glyph_ids)
    all = each + [[0xFFFF, 0xFFFF, 1, 0]]
    count = all.size
    body = [count * 2, 0, 0, 0, *all.map { it[1] }, 0, *all.map(&:first), *all.map { it[2] }, *all.map(&:last), *glyph_ids].pack("n4n#{count}nn#{count}s>#{count}n#{count}n*")
    [4, 6 + body.bytesize, 0].pack("nnn") + body
  end

  private def groups = codes.sort.map { |code, glyph| [code, code, glyph].pack("N3") }.join.then { [12, 0, 16 + it.bytesize, 0, codes.size].pack("nnNNN") + it }

  private def trimmed = codes.select { |code, _| code < 256 }.sort.then { |low| trim(low.first.first, low.to_h) }

  private def trim(first, low) = (first..(low.keys.max)).map { low.fetch(it, 0) }.then { [6, 10 + (2 * it.size), 0, first, it.size, *it].pack("n*") }
end
