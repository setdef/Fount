# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A simple glyph's description in 'glyf', which draws +contours+, each a
# list of points as [x, y] on the curve or [x, y, :off] off it. +ends+ are
# the points its contours end at, +left+ the least x its bounds give, and
# +instructions+ its instructions. In its +form+, :words, each
# coordinate takes 2 bytes, and in :packed, each takes as few as its size
# allows, with a repeated flag written once.
class Drawing < Data.define(:contours, :ends, :left, :instructions, :form)
  def self.of(*contours, **) = new(contours:, **)

  def initialize(contours:, ends: contours.map(&:size).each_with_object([]) { |size, all| all << ((all.last || -1) + size) }, left: contours.flatten(1).map(&:first).min || 0, instructions: "", form: :words) = super

  def cast(_codes) = [contours.size, *bounds].pack("s>5") + ends.pack("n*") + [instructions.bytesize].pack("n") + instructions + flags + steps(0).map { number(it) }.join + steps(1).map { number(it) }.join

  private def points = contours.flatten(1)

  private def bounds = [left, *[points.map { it[1] }.min, points.map(&:first).max, points.map { it[1] }.max].map(&:to_i)]

  # How far each point is from the one before it along an axis, 0 for x and
  # 1 for y.
  private def steps(axis) = [0, *points.map { it[axis] }].each_cons(2).map { |before, after| after - before }

  private def packed? = form == :packed

  private def short?(step) = packed? && !step.zero? && step.abs < 256

  private def number(step) = short?(step) ? [step.abs].pack("C") : [step].pack("s>").then { (packed? && step.zero?) ? "" : it }

  private def flags = points.zip(steps(0), steps(1)).map { |point, x, y| (point[2] ? 0 : 1) | axis_flags(x, 0x02, 0x10) | axis_flags(y, 0x04, 0x20) }.then { packed? ? repeated(it) : it.pack("C*") }

  private def axis_flags(step, short, same)
    return 0 unless packed?

    (short?(step) ? short : 0) | ((step.zero? || (short?(step) && step.positive?)) ? same : 0)
  end

  private def repeated(flags) = flags.chunk_while { |before, after| before == after }.flat_map { it.each_slice(256).to_a }.map { it.one? ? it.pack("C") : [it.first | 0x08, it.size - 1].pack("CC") }.join
end

# One component of a Composite: the glyph of +char+, or the glyph whose
# index +char+ is, placed by +args+, its offset, or the numbers of two
# points when +match+. +matrix+ holds the 1, 2, or 4 numbers of its
# transform, and +flags+ are more flags of its record. Its arguments take 1
# byte each when +bytes+.
class Part < Data.define(:char, :args, :matrix, :match, :flags, :bytes)
  def self.of(char, *args, **) = new(char:, args:, **)

  def initialize(char:, args: [0, 0], matrix: [], match: false, flags: 0, bytes: false) = super(char:, args: args.empty? ? [0, 0] : args, matrix:, match:, flags:, bytes:)

  def cast(codes, more) = [all_flags | (more ? 0x20 : 0), char.is_a?(Integer) ? char : codes.fetch(char.ord)].pack("nn") + args.pack(bytes ? "c2" : "s>2") + matrix.map { (it * 16384).round }.pack("s>*")

  private def all_flags = flags | (bytes ? 0 : 0x01) | (match ? 0 : 0x02) | { 0 => 0, 1 => 0x08, 2 => 0x40, 4 => 0x80 }.fetch(matrix.size)
end

# A composite glyph's description in 'glyf', which composes the glyphs of
# +parts+. Its bounds give +left+ as its least x.
class Composite < Data.define(:parts, :left)
  def self.of(*parts, left: 0) = new(parts, left)

  def cast(codes) = [-1, left, 0, 0, 0].pack("s>5") + parts.each_with_index.map { |part, index| part.cast(codes, index < parts.size - 1) }.join
end
