# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FontFolder < Data.define(:path)
    # The extensions of TrueType and OpenType font files and collections.
    EXTENSIONS = %w[.ttf .otf .ttc .otc].freeze

    def files = names.map { ListedFile.new(File.join(path, it)) }

    private def names =
      # Dir.glob ignores File::FNM_CASEFOLD on Linux, so the extensions are
      # matched apart from it.
      Dir.glob("**/*", base: path).select { EXTENSIONS.include?(File.extname(it).downcase) }
  end
  private_constant :FontFolder
end
