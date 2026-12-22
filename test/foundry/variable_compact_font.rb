# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "charstring"

# A compact font format table of version 2, 'CFF2', whose glyphs
# +charstrings+ draws, by their characters, each as the tokens of a
# Charstring. Any other glyph is empty. +global_subrs+ lists the global
# subroutines. The table has a font dictionary for each of +fonts+, a Hash
# that may give its +subrs+ and its +vsindex+, and +selection+ is the bytes
# that select one for each glyph. +regions+ lists how many variation regions
# each item variation data subtable has, or is nil for a table without a
# variation store.
class VariableCompactFont < Data.define(:charstrings, :global_subrs, :fonts, :selection, :regions)
  # An axis of the variation space, whose one region peaks at its end.
  REGION = [0, 0x4000, 0x4000].pack("s>3")

  def initialize(charstrings: {}, global_subrs: [], fonts: [{}], selection: nil, regions: nil) = super

  def tag = "CFF2"

  # The bytes of the table, for a face that maps each character code of
  # +codes+ to its glyph.
  def cast(codes)
    # An offset takes up 5 bytes whatever it is, so a table of offsets of 0 is
    # as long as the real one.
    start = head(Hash.new(0)).bytesize
    body(codes, start).then { |bytes, offsets| head(offsets) + bytes }
  end

  private def head(offsets) = top(offsets).then { [2, 0, 5, it.bytesize].pack("C3n") + it } + index(programs(global_subrs))

  private def top(offsets) = entry("\x11", offsets[:charstrings]) + entry("\x0C\x24", offsets[:fonts]) + (selection ? entry("\x0C\x25", offsets[:selection]) : "") + (regions ? entry("\x18", offsets[:store]) : "")

  private def body(codes, start)
    glyphs = index(programs([nil, *codes.keys].map { |code| charstrings.fetch([code].compact.pack("U*"), []) }))
    privates = private_dicts(start + glyphs.bytesize)
    parts = { charstrings: glyphs, privates: privates.map(&:first).join, fonts: index(privates.map { |_, location| entry("\x12", *location) }), selection: selection.to_s, store: regions ? store : "" }
    [parts.values.join, parts.transform_values { |bytes| start.tap { start += bytes.bytesize } }]
  end

  # Each private dictionary with its subroutines after it, and its size and
  # offset, from +start+ on.
  private def private_dicts(start) = fonts.map { |font| private_dict(**font).then { |dict, bytes| [bytes, [dict.bytesize, start]].tap { start += bytes.bytesize } } }

  private def private_dict(subrs: nil, vsindex: nil) = ((vsindex ? entry("\x16", vsindex) : "") + (subrs ? entry("\x13", vsindex ? 12 : 6) : "")).then { [it, it + (subrs ? index(programs(subrs)) : "")] }

  # An item variation store, after its length. Its one region has one axis.
  private def store
    data = regions.map { |count| [0, 0, count, *[0] * count].pack("n*") }
    list = [1, 1].pack("nn") + REGION
    at = 8 + (4 * data.size)
    offsets = data.map { |bytes| (at + list.bytesize).tap { at += bytes.bytesize } }
    ([1, 8 + (4 * data.size), data.size, *offsets].pack("nNnN*") + list + data.join).then { [it.bytesize].pack("n") + it }
  end

  private def programs(each) = each.map { Charstring.new(it).cast }

  private def entry(operator, *operands) = operands.map { [29, it].pack("Cl>") }.join + operator.b

  private def index(objects) = objects.empty? ? [0].pack("N") : [objects.size, 4, *offsets(objects)].pack("NCN*") + objects.join

  private def offsets(objects) = objects.each_with_object([1]) { |object, all| all << (all.last + object.bytesize) }
end
