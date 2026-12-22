# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A collection's faces may share their tables, and a table directory takes up
# as little as 28 bytes, so a file of a few kilobytes can have hundreds of
# faces that each have the whole file.
class SharedSourceTest < Minitest::Test
  include Casting

  # The naming table has a long copyright notice too.
  PLAIN = Foundry.new(names: { 0 => "Proof" * 400, 1 => "Proof Sans", 2 => "Bold Italic" }).tables

  def test_faces_with_one_table_directory_share_what_they_read = assert_shared(faces([12 + (4 * 3)] * 3, Foundry.sfnt(PLAIN, at: 12 + (4 * 3))))

  def test_faces_with_the_same_tables_share_them = assert_shared(faces(*directories(3) { |offset, length, _| [offset, length] }))

  def test_faces_that_share_their_names_each_have_them = assert_equal [["Proof Sans", "Bold Italic", 700, true]] * 3, faces(*directories(3) { |offset, length, _| [offset, length] }).map { [it.family, it.style, it.weight, it.italic?] }

  def test_a_caller_may_change_a_name_that_faces_share
    faces = faces(*directories(2) { |offset, length, _| [offset, length] })
    [faces.first.family, faces.first.style, *faces.first.families].each { it << " Pro" }

    assert_equal [["Proof Sans", "Bold Italic", ["Proof Sans"]]] * 2, faces.map { [it.family, it.style, it.families] }
  end

  def test_tables_may_overlap_a_little = assert_equal ["Proof Sans"] * 2, faces(*directories(2) { |offset, length, face| [offset, length - face] }).map(&:family)

  def test_tables_that_overlap_so_that_they_are_longer_than_their_file_are_malformed = assert_raises(Fount::Malformed) { faces(*directories(20) { |offset, length, face| [offset, length - face] }).each(&:family) }

  private def assert_shared(faces) = %w[head name].each { |tag| assert_equal 1, faces.map { it.__send__(:tables)[tag].data.object_id }.uniq.size }

  private def faces(offsets, rest) = Fount::FontFile.new(cast(["ttcf", 1, 0, offsets.size, *offsets].pack("a4nnNN*") + rest, name: "proof.ttc")).faces

  # The offsets of +count+ table directories in a collection, and the
  # directories, followed by the tables of one face. The block gives the
  # offset and the length that a face's directory has for a table, from the
  # table's and the number of the face.
  private def directories(count, &)
    size = 12 + (16 * PLAIN.size)
    first = 12 + (4 * count)
    face = Foundry.sfnt(PLAIN, at: first + (size * (count - 1)))
    [Array.new(count) { first + (size * it) }, Array.new(count) { |number| face.byteslice(0, 12) + records(face, number, &) }.join + face.byteslice(size..)]
  end

  private def records(face, number) = Array.new(PLAIN.size) { |index| face.byteslice(12 + (16 * index), 16).unpack("a4NNN").then { |tag, sum, *place| [tag, sum, *yield(*place, number)].pack("a4NNN") } }.join
end
