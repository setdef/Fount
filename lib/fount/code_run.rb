# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class CodeRun < Data.define(:program, :cursor)
    # What the run does at each operator that says what runs next, or what to
    # skip. hstem, 1, vstem, 3,
    # hstemhm, 18, and vstemhm, 23, declare stem hints. hintmask, 19, and
    # cntrmask, 20, have a mask of them in the bytes after them.
    CONTROLS = { 1 => :hint, 3 => :hint, 10 => :call_local, 11 => :leave, 14 => :finish, 18 => :hint, 19 => :skip_mask, 20 => :skip_mask, 23 => :hint, 29 => :call_global }.freeze

    def steps = CompactReader.new(cursor, FixedNumbers::FORMS).each_operator(drawing.stack) { step(it) }

    private def step(operator) = CONTROLS.key?(operator) ? __send__(CONTROLS.fetch(operator)) : program.perform(operator)

    private def drawing = program.drawing

    private def hints = drawing.hints

    private def hint = hints.declare(drawing.stack.take)

    private def skip_mask
      # The operator that declares the last stem hints may be left out before a
      # mask.
      hint
      cursor.take(hints.mask_width)
    end

    private def call_local = program.call(:local)

    private def call_global = program.call(:global)

    private def leave = cursor.finish

    private def finish = drawing.finish
  end
  private_constant :CodeRun
end
