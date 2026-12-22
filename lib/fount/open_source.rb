# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class OpenSource < Data.define(:file, :size)
    def path = file.path

    def read(offset, length) = Bytes.of(whole(Extent.new(offset, length)))

    private def whole(extent) = extent.read(file, size) || raise(Malformed, "#{path} ends before byte #{extent.finish}")
  end
  private_constant :OpenSource
end
