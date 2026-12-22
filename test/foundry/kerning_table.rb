# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A kerning table, 'kern', laid out as OpenType lays it out (:open_type) or
# as Apple does (:apple), whose format 0 subtables each kern the pairs of
# characters that +subtables+ gives, by their glyphs in +codes+. A subtable
# is its pairs, or its coverage and its pairs; the coverage is the
# horizontal one of the layout unless it says otherwise. A subtable of
# :format2 is in format 2, and holds what a format 0 subtable that kerns A
# and V by -50 holds, and 4 bytes more. A subtable of [coverage, pairs, 0,
# length] says it is +length+ bytes long, whatever its length is.
class KerningTable < Data.define(:codes, :subtables, :layout)
  def cast = (layout == :apple) ? apple : open_type

  private def open_type = [0, subtables.size].pack("nn") + subtables.map { |each| open_type_subtable(*covered(each, 0x01)) }.join

  private def apple = [0x00010000, subtables.size].pack("NN") + subtables.map { |each| apple_subtable(*covered(each, 0x00)) }.join

  private def covered(subtable, horizontal) = { Hash => [horizontal, subtable], Symbol => [horizontal, { "AV" => -50 }, 2] }.fetch(subtable.class, subtable)

  private def open_type_subtable(coverage, pairs, format = 0, length = nil) = body(pairs, format).then { [0, length || (6 + it.bytesize), format, coverage].pack("nnCC") + it }

  private def apple_subtable(coverage, pairs, format = 0, length = nil) = body(pairs, format).then { [length || (8 + it.bytesize), coverage, format, 0].pack("NCCn") + it }

  private def body(pairs, format) = pairs_body(pairs) + ("\0" * 4 * format.clamp(0, 1))

  private def pairs_body(pairs) = glyph_pairs(pairs).then { [it.size, 0, 0, 0].pack("n4") + it.map { |left, right, value| [left, right, value].pack("nns>") }.join }

  private def glyph_pairs(pairs) = pairs.map { |pair, value| [*pair.chars.map { codes.fetch(it.ord) }, value] }.sort
end
