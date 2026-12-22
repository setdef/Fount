# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "fount"
require "foundry"

# A folder of font files for one test, removed after it.
module Casting
  def setup = @folder = Dir.mktmpdir("fount-")

  def teardown = FileUtils.remove_entry(@folder)

  # The path of a font file named +name+ that holds +bytes+.
  def cast(bytes, name: "proof.ttf") = File.join(@folder, name).tap { File.binwrite(it, bytes) }

  # The first face of a font file cast from +foundry+.
  def face(foundry = Foundry.new) = Fount::FontFile.new(cast(foundry.cast)).faces.first
end
