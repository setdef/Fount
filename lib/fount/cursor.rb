# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Cursor
    def initialize(code)
      @code = code
      @at = 0
    end

    def more? = @at < @code.bytesize

    def byte = take(1).ord

    def short = take(2).unpack1("s>").to_i

    def long = take(4).unpack1("l>").to_i

    def take(count)
      taken = @code.byteslice(@at, count).to_s
      raise Malformed, "a program ends inside a number or an operator" if taken.bytesize < count

      @at += count
      taken
    end

    def finish = @at = @code.bytesize
  end
  private_constant :Cursor
end
