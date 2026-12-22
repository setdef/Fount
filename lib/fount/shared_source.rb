# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class SharedSource
    # How many times a file's size its faces may read of it. The OpenType
    # specification advises against tables that overlap, and in the fonts that
    # macOS and Windows come with, all of the tables of all of a file's faces,
    # each counted once, are no longer than the file. Twice that leaves room
    # for a sound font that has some overlap.
    ROOM = 2

    def initialize(source)
      @source = source
      @left = ROOM * source.size
      @parts = {}
      @names = Hash.new.compare_by_identity
    end

    def path = @source.path

    def read(offset, length) = @parts.fetch([offset, length]) { |place| @parts[place] = @source.read(offset, length).tap { spend(length) } }

    def names(table) = @names.fetch(table) { @names[table] = FaceNames.new(NameTable.new(table)) }

    private def spend(length)
      @left -= length
      raise Malformed, "the tables in #{path} overlap" if @left.negative?
    end
  end
  private_constant :SharedSource
end
