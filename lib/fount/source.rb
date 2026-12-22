# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Source < Data.define(:path)
    def read(offset, length) = open { it.read(offset, length) }

    def size = File.size(path)

    def open = File.open(path, "rb") { yield OpenSource.new(it, it.size) }
  end
  private_constant :Source
end
