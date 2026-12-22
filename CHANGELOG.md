# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-22

### Added

- `Fount::Library` finds a face by family, weight, and style, as CSS Fonts 4's font matching chooses one, in the directories you give it or in the standard font directories of macOS, Linux, and Windows.
- `Fount::FontFile` reads the faces in a TrueType or OpenType font file or a font collection, each a `Fount::Face` with its family, style, weight, and slant.
- `Fount::Face#at` gives a `Fount::Font`, a face at a size, with its em, ascent, descent, line gap, cap height, and x-height.
- `Fount::Font#width` measures a string from its characters' advances and the kerning between each pair, as Core Text kerns.
- `Fount::Face#metrics` gives a face's measures in its design units.
- `Fount::Malformed` is raised for a file that can't be read as a font.

[Unreleased]: https://github.com/setdef/Fount/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/Fount/releases/tag/v0.1.0
