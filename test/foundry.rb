# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "foundry/character_maps"
require_relative "foundry/compact_font"
require_relative "foundry/variable_compact_font"
require_relative "foundry/kerning_table"
require_relative "foundry/positioning"
require_relative "foundry/drawings"
require_relative "foundry/names"

# Casts the bytes of a font file from a description, table by table, as the
# OpenType specification lays each table out, so that the tests need no
# third-party font file. Each table holds what the tests read and zeros
# elsewhere.
#
# Glyph 0 is the missing glyph, .notdef, NOTDEF wide, and each character of
# +glyphs+ has the next glyph, as wide as +glyphs+ says. +cmaps+ lists the
# character maps, each by its platform, its encoding, and the form
# CharacterMaps casts it in. Only the first +long_metrics+ glyphs, or all of
# them, have an advance of their own in the horizontal metrics table. The
# face has a kerning table when +kern+ lists any subtables for KerningTable,
# laid out as +kern_layout+ says, and a glyph positioning table when +gpos+
# is a Positioning.
#
# The face's naming table holds +names+, strings for Windows by name ID,
# +mac_names+, strings for the Macintosh, +unicode_names+, strings for the
# Unicode platform, and +other_names+, strings for an encoding the gem doesn't
# read, and +language_tags+, the tags of its language-tag records. Its OS/2 table gives its +weight+, its
# +width+ class, and its +fs_selection+, its font header table its +mac_style+, and its PostScript
# table its +italic_angle+.
#
# When +tops+ gives the top of any character's outline, the face has
# TrueType outlines, 'glyf', whose glyphs are each their header alone,
# found through 'loca' in its short form, or in its long form when
# +long_offsets+. The missing glyph has an outline too when +notdef_top+
# gives its top.
#
# +drawings+ gives characters outlines too, each a Drawing or a Composite,
# or the bytes of a description, and the missing glyph one under nil. Each
# glyph's left side bearing is the one +bearings+ gives its character, or
# else its description's least x.
#
# When +compact+ is a CompactFont, the face has the CFF outlines that it draws,
# and when it is a VariableCompactFont, the CFF2 ones.
class Foundry < Data.define(:units_per_em, :ascender, :descender, :line_gap, :cap_height, :x_height, :os2_version, :glyphs, :cmaps, :long_metrics, :kern, :kern_layout, :gpos, :names, :mac_names, :unicode_names, :other_names, :language_tags, :weight, :width, :fs_selection, :mac_style, :italic_angle, :tops, :long_offsets, :notdef_top, :drawings, :bearings, :compact)
  def initialize(units_per_em: 1000, ascender: 800, descender: -200, line_gap: 0, cap_height: 700, x_height: 500, os2_version: 4, glyphs: {}, cmaps: [[3, 1, :deltas]], long_metrics: nil, kern: [], kern_layout: :open_type, gpos: nil, names: { 1 => "Proof Sans", 2 => "Regular" }, mac_names: {}, unicode_names: {}, other_names: {}, language_tags: [], weight: 400, width: 5, fs_selection: 0, mac_style: 0, italic_angle: 0, tops: {}, long_offsets: false, notdef_top: nil, drawings: {}, bearings: {}, compact: nil) = super

  # How wide the missing glyph is.
  NOTDEF = 500

  # The tables of the face, by tag.
  def tables = { "head" => head, "hhea" => hhea, "OS/2" => os2, "cmap" => CharacterMaps.new(codes, cmaps).cast, "hmtx" => hmtx, "name" => Names.new(names, mac_names, unicode_names, other_names, language_tags).cast, "post" => post, **kerning, **outlines, **compact_outlines }

  # The bytes of a font file that holds the face alone.
  def cast = Foundry.sfnt(tables, at: 0)

  # The glyph of each character code, from glyph 1 on.
  def codes = glyphs.keys.each_with_index.to_h { |char, index| [char.ord, index + 1] }

  # The bytes of a font file that holds one face's table directory at +at+,
  # starting with +version+, followed by its tables, with each table's
  # offset from the start of the file.
  def self.sfnt(tables, at:, version: 0x00010000)
    start = at + 12 + (16 * tables.size)
    records = tables.sort.map do |tag, data|
      [tag, 0, start, data.bytesize].pack("a4NNN").tap { start += padded(data).bytesize }
    end
    [version, tables.size, 0, 0, 0].pack("Nnnnn") + records.join + tables.sort.map { padded(it.last) }.join
  end

  # The bytes of a font collection that holds the faces of +foundries+, in
  # order, each with tables of its own.
  def self.collection(*foundries)
    start = 12 + (4 * foundries.size)
    faces = foundries.map { sfnt(it.tables, at: start).tap { |face| start += face.bytesize } }
    offsets = faces.each_with_object([12 + (4 * foundries.size)]) { |face, all| all << (all.last + face.bytesize) }.first(faces.size)
    ["ttcf", 1, 0, faces.size, *offsets].pack("a4nnNN*") + faces.join
  end

  def self.padded(data) = data + ("\0" * (-data.bytesize % 4))

  private def advances = [NOTDEF, *glyphs.values]

  private def kerning = { "kern" => (KerningTable.new(codes, kern, kern_layout).cast unless kern.empty?), "GPOS" => gpos&.cast(codes) }.compact

  private def metric_count = long_metrics || advances.size

  private def head = [1, 0, 0, 0, 0x5F0F3CF5, 0, units_per_em, 0, 0, 0, 0, 0, 0, mac_style, 0, 2, long_offsets ? 1 : 0, 0].pack("nnNNNnnq>q>s>s>s>s>nns>s>s>")

  private def outlines = (tops.empty? && drawings.empty?) ? {} : { "glyf" => descriptions.join, "loca" => loca }

  private def characters = [nil, *glyphs.keys]

  # Each description has an even length, as the short form of 'loca' needs.
  private def descriptions = characters.map { description(it) }.map { it + ("\0" * (it.bytesize % 2)) }

  private def description(char) = drawings.key?(char) ? drawn(drawings.fetch(char)) : { nil => notdef_top, **tops }[char].then { it ? [1, 0, 0, 500, it, 0].pack("s>6") : "" }

  private def drawn(drawing) = drawing.is_a?(String) ? drawing : drawing.cast(codes)

  private def side_bearings = characters.zip(descriptions).map { |char, bytes| bearings.fetch(char) { bytes.unpack1("s>", offset: [2, bytes.bytesize].min).to_i } }

  private def compact_outlines = compact ? { compact.tag => compact.cast(codes) } : {}

  private def loca = descriptions.each_with_object([0]) { |each, offsets| offsets << (offsets.last + each.bytesize) }.then { long_offsets ? it.pack("N*") : it.map { |offset| offset / 2 }.pack("n*") }

  private def post = [0x00030000, (italic_angle * 65536).round, 0, 0, 0, 0, 0, 0, 0].pack("Nl>s>s>N5")

  private def hhea = [1, 0, ascender, descender, line_gap, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, metric_count].pack("nns>s>s>ns>s>s>s>s>s>s>s>s>s>s>n")

  private def hmtx = advances.zip(side_bearings).each_with_index.map { |metric, glyph| (glyph < metric_count) ? metric.pack("ns>") : metric.drop(1).pack("s>") }.join

  private def os2 = (os2_head + os2_heights).byteslice(0, [78, 86, 96, 96, 96, 100].fetch(os2_version))

  private def os2_head = [os2_version, 0, weight, width, 0, *[0] * 11, *[0] * 10, *[0] * 4, "NONE", fs_selection, 32, 126, ascender, descender, line_gap, ascender, -descender, 0, 0].pack("ns>nnns>11C10N4a4nnns>s>s>nnNN")

  private def os2_heights = [x_height, cap_height, 0, 32, 0, 0, 0].pack("s>s>nnnnn")
end
