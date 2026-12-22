# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class Trace
    def initialize(axis, bytes)
      @axis = axis
      @bytes = bytes
      @start = 0
      @coordinate = 0
    end

    def take(flag)
      step = @axis.step(flag)
      @coordinate += step.distance(@bytes, @start)
      @start += step.size
      @coordinate
    end
  end
  private_constant :Trace
end
