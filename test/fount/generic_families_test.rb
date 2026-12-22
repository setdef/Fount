# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class GenericFamiliesTest < Minitest::Test
  MACOS = {
    serif: ["Times"],
    sans_serif: ["Helvetica"],
    monospace: ["Menlo"],
    cursive: ["Apple Chancery"],
    fantasy: ["Papyrus"],
    math: ["STIX Two Math"],
    system_ui: ["System Font"],
    ui_sans_serif: ["System Font"],
    ui_serif: [".New York"],
    ui_monospace: [".SF NS Mono"],
    ui_rounded: [".SF NS Rounded"],
  }.freeze

  WINDOWS = {
    serif: ["Times New Roman"],
    sans_serif: ["Arial"],
    monospace: ["Consolas", "Courier New"],
    cursive: ["Comic Sans MS"],
    fantasy: ["Impact"],
    math: ["Cambria Math"],
    system_ui: ["Segoe UI"],
  }.freeze

  SANS_SERIF = ["Noto Sans", "DejaVu Sans", "Arial", "Liberation Sans", "Nimbus Sans"].freeze

  LINUX = {
    serif: ["Noto Serif", "DejaVu Serif", "Times New Roman", "Liberation Serif", "Nimbus Roman"],
    sans_serif: SANS_SERIF,
    monospace: ["Noto Sans Mono", "DejaVu Sans Mono", "Courier New", "Liberation Mono", "Nimbus Mono PS"],
    cursive: ["Comic Sans MS", "Z003"],
    fantasy: ["Impact"],
    math: ["Latin Modern Math", "STIX Two Math", "DejaVu Math TeX Gyre"],
    system_ui: ["Adwaita Sans", "Ubuntu Sans", "Cantarell", *SANS_SERIF],
  }.freeze

  def on(host_os) = Fount.const_get(:GenericFamilies).on(Fount.const_get(:Platform).new(host_os))

  def assert_families(expected, host_os) = assert_equal(expected, MACOS.keys.to_h { [it, on(host_os).names(it)] }.reject { |_, names| names.empty? })

  def test_macos_has_a_family_for_every_generic_family = assert_families MACOS, "darwin25"

  def test_windows_has_families_for_those_it_has_a_usual_choice_for = assert_families WINDOWS, "mingw32"

  def test_linux_and_other_systems_try_the_common_families_in_order = ["linux-gnu", "freebsd15"].each { assert_families LINUX, it }

  def test_a_string_stands_for_the_family_of_that_name = assert_equal ["serif"], on("darwin25").names("serif")

  def test_a_symbol_that_is_no_generic_family_stands_for_none = assert_empty on("darwin25").names(:emoji)

  def test_the_standard_families_are_this_systems = assert_equal on(RbConfig::CONFIG["host_os"]), Fount.const_get(:GenericFamilies).standard
end
