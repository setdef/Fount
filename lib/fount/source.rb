# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Source < Data.define(:path)
    def read(offset, length) = Bytes.of(whole(File.binread(path, length, offset).to_s, length, offset))

    private def whole(data, length, offset) = (data.bytesize == length) ? data : raise(Malformed, "#{path} ends before byte #{offset + length}")
  end
  private_constant :Source
end
