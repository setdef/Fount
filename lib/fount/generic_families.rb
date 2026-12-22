# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Fount
  class GenericFamilies < Data.define(:families)
    # On macOS and Windows, the families from serif to math are those Chrome
    # or Firefox uses by default. The ui families of macOS are its system font
    # and that font's serif, monospaced, and rounded designs, which WebKit
    # uses for them.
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

    # Segoe UI is the menu font Windows has by default. A person's choice of
    # another is in the registry, which would be a second way of reading the
    # system for one generic family on one platform.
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

    # Fount doesn't read fontconfig's configuration, which chooses a family by
    # matching patterns over many files: a reader of part of that language
    # would often choose otherwise than fontconfig, in ways nobody could
    # predict. These are common families that its stock configuration
    # prefers, those for serif, sans-serif, and monospace in its order, with
    # the Liberation families that stand in for Times New Roman, Arial, and
    # Courier New, Z003, which stands in for ITC Zapf Chancery, and the
    # interface fonts of GNOME and Ubuntu. The math families are instead some
    # of those Firefox tries, in its order.
    OTHERS = {
      serif: ["Noto Serif", "DejaVu Serif", "Times New Roman", "Liberation Serif", "Nimbus Roman"],
      sans_serif: SANS_SERIF,
      monospace: ["Noto Sans Mono", "DejaVu Sans Mono", "Courier New", "Liberation Mono", "Nimbus Mono PS"],
      cursive: ["Comic Sans MS", "Z003"],
      fantasy: ["Impact"],
      math: ["Latin Modern Math", "STIX Two Math", "DejaVu Math TeX Gyre"],
      system_ui: ["Adwaita Sans", "Ubuntu Sans", "Cantarell", *SANS_SERIF].freeze,
    }.freeze

    def self.on(platform) = new(platform.pick(macos: MACOS, windows: WINDOWS, others: OTHERS))

    def self.standard = on(Platform.standard)

    def names(family) = family.is_a?(Symbol) ? families.fetch(family, []) : [family]
  end
  private_constant :GenericFamilies
end
