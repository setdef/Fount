# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A glyph positioning table, 'GPOS', version 1.0. +scripts+ gives each
# script's default language system by its script tag, as the indices of its
# features, or as nil for a script without one; a language system whose
# first index is :required has the feature at its second index as its
# required feature. +features+ lists each feature as its tag and the indices
# of its lookups, and +lookups+ lists each lookup's subtables, each an
# object that casts itself and says its lookup type.
class Positioning < Data.define(:scripts, :features, :lookups)
  def initialize(scripts: { "latn" => [0] }, features: [["kern", [0]]], lookups: []) = super

  # The bytes of the table, with each character of a subtable's pairs mapped
  # to its glyph in +codes+.
  def cast(codes)
    script_list = list(scripts.sort.map { |tag, indices| [tag, script(indices)] })
    feature_list = list(features.map { |tag, indices| [tag, [0, indices.size, *indices].pack("n*")] })
    lookup_list = offsets(lookups.map { lookup(it, codes) })
    [1, 0, 10, 10 + script_list.bytesize, 10 + script_list.bytesize + feature_list.bytesize].pack("n5") + script_list + feature_list + lookup_list
  end

  private def script(indices) = indices ? [4, 0].pack("nn") + language_system(indices) : [0, 0].pack("nn")

  private def language_system(indices) = (indices.first == :required) ? [0, indices[1], 0].pack("n3") : [0, 0xFFFF, indices.size, *indices].pack("n*")

  private def lookup(subtables, codes) = offsets(subtables.map { it.cast(codes) }, header: [subtables.first.type, 0])

  # A list of records, each a tag and an offset from the list's start to its
  # table, followed by the tables.
  private def list(tagged)
    start = 2 + (6 * tagged.size)
    records = tagged.map { |tag, table| [tag, start].pack("a4n").tap { start += table.bytesize } }
    [tagged.size].pack("n") + records.join + tagged.map(&:last).join
  end

  # +header+, a count of +tables+, and the offset of each from the start,
  # followed by the tables.
  private def offsets(tables, header: [])
    start = (2 * (header.size + 1)) + (2 * tables.size)
    records = tables.map { |table| [start].pack("n").tap { start += table.bytesize } }
    [*header, tables.size].pack("n*") + records.join + tables.join
  end
end

# Shared by the subtables: values in the order of a ValueRecord's fields,
# and a coverage table of glyphs, in format 1 as a list or in format 2 as
# ranges, or the header of one in any other format.
module Subtables
  def record(values, format) = Array(values).pack("s>*").then { (it.bytesize == 2 * format.digits(2).sum) ? it : raise("#{values} don't fill format #{format}") }

  def coverage(glyphs, form) = { 1 => [1, glyphs.size, *glyphs.sort].pack("n*"), 2 => ranges(glyphs.sort) }.fetch(form) { [form, 0].pack("nn") }

  def ranges(glyphs) = glyphs.each_with_index.map { |glyph, index| [glyph, glyph, index] }.then { [2, it.size, *it.flatten].pack("n*") }
end

# A pair adjustment subtable in format 1, which kerns +pairs+ of
# characters, each by the values of its first glyph's record, or by the
# values of both records, in the value formats +formats+.
class GlyphPairs < Data.define(:pairs, :formats, :coverage_form)
  include Subtables

  def initialize(pairs:, formats: [4, 0], coverage_form: 1) = super

  def type = 2

  def cast(codes)
    by_first = pairs.map { |pair, values| [*pair.chars.map { codes.fetch(it.ord) }, values] }.group_by(&:first).sort
    sets = by_first.map { |_, each| pair_set(each.sort_by { it[1] }) }
    head = 10 + (2 * sets.size)
    starts = sets.each_with_object([head]) { |set, all| all << (all.last + set.bytesize) }
    covered = coverage(by_first.map(&:first), coverage_form)
    [1, starts.last, *formats, sets.size, *starts.first(sets.size)].pack("n*") + sets.join + covered
  end

  private def pair_set(each) = [each.size].pack("n") + each.map { |_, second, values| [second].pack("n") + values_of(values) }.join

  private def values_of(values) = values.is_a?(Array) ? record(values.first, formats.first) + record(values.last, formats.last) : record(values, formats.first)
end

# A pair adjustment subtable in format 2, which kerns pairs of classes of
# characters: +firsts+ and +seconds+ give each character its class, and
# +values+ the first glyph's values for each pair of classes. Its class
# definitions are in +class_forms+, 1 or 2.
class ClassPairs < Data.define(:firsts, :seconds, :values, :class_forms)
  include Subtables

  def initialize(firsts:, seconds:, values:, class_forms: [2, 1]) = super

  def type = 2

  def cast(codes)
    counts = [firsts.values.max + 1, seconds.values.max + 1]
    grid = (0...(counts.first)).flat_map { |first| (0...(counts.last)).map { |second| values.fetch([first, second], 0) } }.pack("s>*")
    first_classes = classes(firsts, codes, class_forms.first)
    second_classes = classes(seconds, codes, class_forms.last)
    covered = coverage(firsts.keys.map { codes.fetch(it.ord) }, 1)
    start = 16 + grid.bytesize
    [2, start, 4, 0, start + covered.bytesize, start + covered.bytesize + first_classes.bytesize, *counts].pack("n*") + grid + covered + first_classes + second_classes
  end

  private def classes(each, codes, form) = each.map { |char, number| [codes.fetch(char.ord), number] }.sort.then { (form == 1) ? array(it) : ranges_of(it) }

  private def array(sorted) = ((sorted.first.first)..(sorted.last.first)).map { |glyph| sorted.to_h.fetch(glyph, 0) }.then { [1, sorted.first.first, it.size, *it].pack("n*") }

  private def ranges_of(sorted) = [2, sorted.size, *sorted.flat_map { |glyph, number| [glyph, glyph, number] }].pack("n*")
end

# A positioning extension subtable, which holds +subtable+ at a 32-bit
# offset.
class Extension < Data.define(:subtable)
  def type = 9

  def cast(codes) = [1, subtable.type, 8].pack("nnN") + subtable.cast(codes)
end

# A subtable of a lookup of type 1, single adjustment, whose bytes are
# +subtable+'s, so that it would adjust pairs if read as a pair adjustment.
class SingleAdjustment < Data.define(:subtable)
  def type = 1

  def cast(codes) = subtable.cast(codes)
end

# A glyph positioning table whose features, and whose lookups, can be in the
# same place or overlap. Latin's default language system has a kerning feature
# at each of the offsets +features+ from the feature list's start, +feature_list+
# is what follows the list's records, and so for the +lookups+ and the
# +lookup_list+.
class SharedPositioning < Data.define(:features, :feature_list, :lookups, :lookup_list)
  def cast(_codes)
    scripts = [1, "latn", 8, 4, 0, 0, 0xFFFF, features.size, *(0...(features.size))].pack("na4n*")
    listed = [features.size, *features.flat_map { ["kern", it] }].pack("n#{'a4n' * features.size}") + feature_list
    [1, 0, 10, 10 + scripts.bytesize, 10 + scripts.bytesize + listed.bytesize].pack("n5") + scripts + listed + [lookups.size, *lookups].pack("n*") + lookup_list
  end
end
