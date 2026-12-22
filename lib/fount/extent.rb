# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Extent < Data.define(:offset, :length)
    def finish = offset + length

    def read(file, size)
      file.seek(offset)
      whole(file.read(held(size)).to_s)
    end

    private def whole(data) = (data.bytesize == length) ? data : nil

    private def held(size) =
      # Ruby takes memory for every byte a read asks for before it reads, and a
      # length from a font file can be 4 GB, so a read asks for no more than the
      # file has from the offset on.
      (size - offset).clamp(0, length)
  end
  private_constant :Extent
end
