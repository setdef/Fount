# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Library
    attr_reader :directories

    def initialize(directories = FontDirectories.standard.all)
      @directories = directories
      @files = nil
      @faces = {}
    end

    def face(family, **traits) = kept(FaceRequest.new(family, FaceTraits.new(**traits)).among(listings(family)))

    private def kept(listing) = @faces.fetch(listing) { @faces[listing] = listing.face }

    private def listings(family) =
      # A system can have thousands of font files, and few hold faces of one
      # family, so only those are read for more than their family names.
      files.select { it.family?(family) }.flat_map(&:listings)

    private def files = @files ||= directories.flat_map { FontFolder.new(it).files }
  end
end
