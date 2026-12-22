# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class ScriptRuns < Data.define(:scripts)
    def self.of(text) = new(Script.each(text))

    def each = runs.map { |run| [scripts.fetch(run.begin), run] }

    private def runs = (0...(boundaries.size - 1)).map { run(it) }

    private def run(index) = (boundaries.fetch(index))...(boundaries.fetch(index + 1))

    private def boundaries = [0, *changes, scripts.size].uniq

    private def changes = (1...(scripts.size)).reject { same?(it) }

    private def same?(index) = script_at(index) == script_at(index - 1)

    private def script_at(index) = scripts.fetch(index)
  end
  private_constant :ScriptRuns
end
