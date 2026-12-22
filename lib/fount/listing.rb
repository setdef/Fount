# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Listing < Data.define(:path, :index, :names, :weight, :width, :italic)
    def self.of(identity, path, index) = new(path, index, identity.names.listed, identity.weight, identity.width, identity.italic?)

    def face = FontFile.new(path).faces.fetch(index)
  end
  private_constant :Listing
end
