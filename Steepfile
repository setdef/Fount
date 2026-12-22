# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "tasks/lib/gate/manifest"
require_relative "tasks/lib/gate/package"

# One target for each package, so that each package's code is checked against
# the signatures in its sig/ and the libraries its manifest lists, and neither
# package leans on the other's signatures by accident.
Gate::Package.all(__dir__).each do |package|
  target package.name.to_sym do
    libraries = Gate::Manifest.in(File.join(package.root, package.sig)).libraries
    signature package.sig
    check package.lib
    library(*libraries) unless libraries.empty?

    # Steep reports a crash inside a file (UnexpectedError) as a hint, a file
    # it can't parse (SyntaxError) as information, and syntax it doesn't type
    # (UnsupportedSyntax), such as case/in or an anonymous * passed on, as a
    # hint: all below warning, the lowest severity that steep check fails on.
    # It checks nothing more of code it crashed on or couldn't parse, and
    # nothing inside a case/in. steep check fails on all three as errors, so
    # that no such code passes unchecked.
    configure_code_diagnostics(Steep::Diagnostic::Ruby::UnexpectedError => :error, Steep::Diagnostic::Ruby::SyntaxError => :error, Steep::Diagnostic::Ruby::UnsupportedSyntax => :error)

    # Steep reports a constant or a variable that holds a value of another type
    # than its signature declares (IncompatibleAssignment) as a hint, so such a
    # constant passed. steep check fails on it as an error.
    configure_code_diagnostics(Steep::Diagnostic::Ruby::IncompatibleAssignment => :error)
  end
end
