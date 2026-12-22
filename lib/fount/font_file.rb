# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class FontFile < Data.define(:path)
    private :path

    def faces = Collection.of(Source.new(path)).faces
  end
end
