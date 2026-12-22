# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "charstring"

# A compact font format table, 'CFF ', whose glyphs +charstrings+ draws, by
# their characters, each as the tokens of a Charstring. The missing glyph and
# any other that +charstrings+ lacks are empty. +global_subrs+ lists the
# global subroutines, and +local_subrs+ the local ones, as tokens too. The
# table's header says its major version is +major+.
#
# When +selection+ is the bytes of a structure that selects a font dictionary for
# each glyph, the table is keyed by character identifiers (CID), and has a
# font dictionary, with a private dictionary, for each list of subroutines in
# +local_subrs+.
class CompactFont < Data.define(:charstrings, :global_subrs, :local_subrs, :selection, :major, :top_entries)
  # The operators of the dictionaries, each by the bytes that encode it.
  CHARSTRINGS = "\x11"
  PRIVATE = "\x12"
  SUBRS = "\x13"
  FONTS = "\x0C\x24"
  SELECTION = "\x0C\x25"

  # A font matrix of 0.001, in real numbers, which comes before the entries
  # that locate the rest of a font.
  MATRIX = "\x1E\xA0\x01\xFF\x8B\x8B\x1E\xA0\x01\xFF\x8B\x8B\x0C\x07".b

  def initialize(charstrings: {}, global_subrs: [], local_subrs: [], selection: nil, major: 1, top_entries: {}) = super

  def tag = "CFF "

  # The bytes of the table, for a face that maps each character code of
  # +codes+ to its glyph.
  def cast(codes)
    # An offset takes up 5 bytes whatever it is, so a table of offsets of 0 is
    # as long as the real one.
    start = head(Hash.new(0)).bytesize
    body(codes, start).then { |bytes, offsets| head(offsets) + bytes }
  end

  private def head(offsets) = [major, 0, 4, 4].pack("C4") + index(["Proof"]) + index([top(offsets)]) + index([]) + index(programs(global_subrs))

  private def top(offsets) = MATRIX + entries({ CHARSTRINGS => [offsets[:charstrings]], **keyed(offsets), **top_entries })

  private def keyed(offsets) = selection ? { FONTS => [offsets[:fonts]], SELECTION => [offsets[:selection]] } : { PRIVATE => [offsets[:private_size], offsets[:private]] }

  # The bytes after the global subroutines, which start at +start+, and
  # where each part of them is.
  private def body(codes, start)
    glyphs = index(programs(glyph_tokens(codes)))
    privates = private_dicts(start + glyphs.bytesize)
    selected = start + glyphs.bytesize + privates.sum { |bytes, _| bytes.bytesize }
    fonts = index(privates.map { |_, location| entries({ PRIVATE => location }) })
    offsets = { charstrings: start, private_size: privates.first.last.first, private: privates.first.last.last, selection: selected, fonts: selected + selection.to_s.bytesize }
    [glyphs + privates.map(&:first).join + selection.to_s + fonts, offsets]
  end

  # Each private dictionary with its subroutines after it, and its size and offset,
  # from +start+ on.
  private def private_dicts(start) = (selection ? local_subrs : [local_subrs]).map { |subrs| private_dict(subrs).then { |dict, bytes| [bytes, [dict.bytesize, start]].tap { start += bytes.bytesize } } }

  private def private_dict(subrs) = (subrs.empty? ? "" : entries({ SUBRS => [6] })).then { [it, subrs.empty? ? it : it + index(programs(subrs))] }

  private def glyph_tokens(codes) = [nil, *codes.keys].map { |code| charstrings.fetch([code].compact.pack("U*"), [:endchar]) }

  private def programs(each) = each.map { Charstring.new(it).cast }

  private def entries(each) = each.map { |operator, operands| operands.map { [29, it].pack("Cl>") }.join + operator.b }.join

  private def index(objects) = objects.empty? ? [0].pack("n") : [objects.size, 3].pack("nC") + offsets(objects) + objects.join

  private def offsets(objects) = objects.each_with_object([1]) { |object, all| all << (all.last + object.bytesize) }.map { [it].pack("N").byteslice(1, 3) }.join
end
