# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `Fount::Face#outline` and `Fount::Font#outline` give the outline of a character's glyph, in design units or at the font's size, as a `Fount::Outline` of contours. `Fount::Contour#points` are the points the font file records, and `Fount::Contour#segments` are the lines and curves they make. They read TrueType outlines.
- `Fount::Unsupported` is raised for the outline of a face without TrueType outlines, such as one in CFF outlines.
- `Fount::Library#face` takes `width:`, one of CSS's keywords from `:ultra_condensed` to `:ultra_expanded`, and matches it before the style and the weight, as CSS Fonts 4's font matching does: `library.face("Papyrus", width: :condensed)` gives Papyrus Condensed on macOS.

### Fixed

- **Breaking:** `Fount::Library#face` narrows a family by width before style and weight, to normal width unless you pass `width:`, as CSS Fonts 4's font matching does, so it can return a different face than before: for Papyrus on macOS, Regular where it returned Condensed.
- **Breaking:** Of a family's faces alike in width, style, and weight, `Fount::Library#face` prefers one whose family name (name ID 1) is the family you ask for, and then one whose style name (name ID 2) is Regular, Italic, Oblique, Bold, Bold Italic, or Bold Oblique, instead of the first it reads: for Hoefler Text on macOS, Regular where it returned Ornaments.
- **Breaking:** `Fount::Face#family` and `Fount::Face#style` can return a different name for a face whose font file has several: they give the one for Windows in American English first, then one for the Unicode platform, the Macintosh's in English, Windows' in another language, and the Macintosh's in another language. For Thonburi Bold on macOS, the style is "Bold" where it was a name in another language.
- `Fount::Face` reads the names a font file has for the Unicode platform, so `Fount::Library#face` finds a face by them, and a face with no other family name has a family.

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
