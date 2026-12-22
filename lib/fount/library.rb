# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Library
    attr_reader :directories

    def initialize(directories = FontDirectories.standard.all)
      @directories = directories
      @listings = nil
      @faces = {}
    end

    def face(family, weight: 400, style: :normal) = kept(FaceRequest.new(family, weight, style).among(listings))

    private def kept(listing) = @faces.fetch(listing) { @faces[listing] = listing.face }

    private def listings = @listings ||= fonts.flat_map { Listing.all(it) }

    private def fonts = directories.flat_map { FontFolder.new(it).fonts }
  end
end
