# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class PackedStep < Data.define(:size, :format, :sign)
    def distance(bytes, start) = sign * number(bytes.slice(start, size))

    private def number(packed) = packed.unpack1(format).to_i
  end
  private_constant :PackedStep
end
