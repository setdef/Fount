---
status: accepted
date: 2026-12-19
deciders: The maintainer, who decided that Fount reads font files itself instead of through a font library, and set the requirements the decision drivers come from.
---

<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# Fount reads font files itself, in pure Ruby

## Context and Problem Statement

Fount measures type from the typeface itself: a face's ascent, descent, line gap, cap height, and x-height, and the width of a string with the kerning between each pair of its characters, kerned as Core Text kerns. Each measure comes from a table in a TrueType or OpenType font file. Core Text kerns a face by the pairs its glyph positioning table (`GPOS`) adjusts, and by its kerning table (`kern`) when `GPOS` lacks kerning for the text's script. CONTRIBUTING.md requires a contributor to look for a maintained library before writing a format reader, and requires the same written reason for code written in place of a library as for a new dependency.

Should Fount read font files itself, or through a font library?

## Decision Drivers

* Fount is a gem in pure Ruby, with no runtime dependencies outside Ruby's default gems.
* It reads TrueType and OpenType font files, and font collections, which hold several faces in one file.
* It finds a face by family, weight, and style, among the font files of the directories a caller gives, or by default of the platform's standard font directories on macOS, Linux, and Windows.
* For a face at a size, it gives the size per em, ascent, descent, line gap, cap height, and x-height.
* It gives the width of a string as each character's advance plus the kerning between each pair, as Core Text kerns, for a string whose characters the face doesn't substitute. Chrome measures the same, except for a space at the start or the end of a string.
* It doesn't shape text, draw, or rasterize.

## Considered Options

1. Fount reads font files itself, in pure Ruby.
2. Fount reads font files through ttfunk, the font reader of the Prawn PDF library.
3. Through fontisan.
4. Through HexaPDF.
5. Through alhena.
6. Through skrift.
7. Through tipo.
8. Through harfbuzz-ruby.
9. Through freetype.

## Decision Outcome

Chosen: option 1, because no library meets the drivers. Each of the others fails at least one of them (see [Pros and Cons of the Options](#pros-and-cons-of-the-options)):

* ttfunk doesn't read `GPOS`, depends on a gem outside Ruby's default gems, and can't find a face by family, weight, or style.
* fontisan doesn't read `kern` tables, has no lookup of a face by family or weight, and depends on gems with native code.
* HexaPDF doesn't read `GPOS`, raised an error on a font collection, and depends on gems outside Ruby's default gems.
* alhena doesn't kern, and doesn't give the cap height or x-height.
* skrift reads neither collections nor `GPOS`, and reads `kern` tables in OpenType's layout only.
* tipo depends on activesupport, and by its code reads only the `name` and `GSUB` tables.
* harfbuzz-ruby and freetype bind C libraries through ffi, so neither is pure Ruby with no dependencies outside Ruby's default gems.

Each library that reads pair kerning reads it from one of `GPOS` and `kern`, not both, and skrift, the one of them without runtime dependencies, also reads neither collections nor Apple's layout of `kern`. What Fount reads from each table is in the doc comments of its signatures, under [sig/fount/](../../sig/fount/).

Confidence: Fount's tests read font files that its test foundry casts table by table ([test/foundry.rb](../../test/foundry.rb)). Compared with Core Text's, its ascent and descent were equal or within 1 part in 90,000, and its widths within 5 parts in 10<sup>16</sup>. The choice rests on which drivers each library misses, which the checks below show, and not on a comparison of quality: no recorded comparison shows reading font files in Fount to be better than reading them through a library that meets the drivers, and none such was found. Nobody has measured Fount's speed against a library's, or fuzzed its reader with malformed font files.

### Consequences

* Good, because a program that measures type adds one gem and nothing else: Fount's gemspec doesn't list a runtime dependency.
* Good, because Fount reads a face's tables one at a time, as it needs them, so measuring one face of a collection reads only the collection's header, that face's table directory, and the tables its measures come from. ttfunk reads the whole file to open one face of it.
* Bad, because the project carries about 1,800 lines of Ruby, most of which read font tables, and each table, format, or kerning rule that Fount doesn't read yet is code its maintainers write and keep: contextual kerning, Apple's `kerx` table, font variations, and WOFF files, among others.
* Bad, because Fount parses font files its callers don't control, such as every font in a platform's font directories, and no other project's users run that code, so every fault in reading a malformed file is the project's to find and fix.

### Confirmation

Nothing automated checks that Fount's gemspec stays free of runtime dependencies, or that the gem keeps reading font files itself; only review would catch a change to either. The tests in [test/](../../test/) check each table Fount reads, in files that its test foundry casts.

## Pros and Cons of the Options

The facts below were checked on 2026-12-19, after the decision, by reading each gem's code, and by running each gem except tipo, harfbuzz-ruby, and freetype on Ruby 4.1.0-preview2 against four font files that Fount's test foundry cast, each with a `maxp` table added: one face that kerns A and V by -80 in `GPOS` alone, one that kerns them by -50 in a `kern` table in OpenType's layout, one by -40 in Apple's layout, and a collection of a regular and a bold face.

### ttfunk

ttfunk 1.8.0, released 2024-03-05, the latest of 18 releases since 2011, under Ruby's license, GPL-2.0-only, or GPL-3.0-only.

* Good, because it reads font files and collections, and the tables that give the measures: `head`, `hhea`, `hmtx`, `cmap`, `OS/2`, `name`, `post`, `glyf`, `loca`, and `maxp`.
* Good, because it reads pair kerning from `kern` tables in format 0, in OpenType's layout and Apple's: -50 and -40, as Fount reads them.
* Bad, because it doesn't read `GPOS`: it didn't find the -80 that one face's `GPOS` gives A and V, and its code mentions `GPOS` only in a comment.
* Bad, because it depends on bigdecimal (`~> 3.1`), which its code for `CFF ` dictionaries loads. bigdecimal isn't a default gem of Ruby 4.0.10 or 4.1.0-preview2.
* Bad, because it has no lookup of a face by family, weight, or style.

### fontisan

fontisan 0.4.61, released 2026-12-16, the latest of 83 releases since 2025-11-08, under BSD-2-Clause by its gemspec and BSD 3-Clause by its LICENSE file.

* Good, because it reads font files and collections, and pair kerning from `GPOS` lookups of pair adjustments, formats 1 and 2, for one script's default language system: -80 for A and V.
* Bad, because it doesn't read `kern` tables: it gave `nil` for the `kern` table of each face that has one.
* Bad, because it has no lookup of a face by family or weight.
* Bad, because it depends on nine gems, and on 28 counting theirs, several of them with native code: fontisan's extension in Rust, compiled into its platform gems or built when installed; brotli's C extension; the compiled extensions and libraries that leptris and yeptris ship; and parsanol's extension in Rust. Its platform gems are for Rubies before 4.1, and on Ruby 4.1.0-preview2 installing it failed when parsanol's extension failed to compile, so it was checked on Ruby 4.0.10 instead.

### HexaPDF

HexaPDF 1.13.0, released 2026-12-15, the latest of 120 releases since 2016, under AGPL-3.0-only or a commercial license.

* Good, because its TrueType reader reads `kern` tables in format 0, in both layouts.
* Bad, because it doesn't read `GPOS`.
* Bad, because it raised `NoMethodError` on the collection.
* Bad, because it depends on cmdparse and geom2d, which aren't default gems.

### alhena

alhena 0.3.0, released 2026-09-23, under MIT, with no runtime dependencies.

* Good, because it reads font files and collections, and `hhea`'s measures.
* Bad, because it doesn't kern: it measured A and V together as wide as apart in all three kerned faces, and raised `UnsupportedFont` when asked for the `kern` feature. Its README says it doesn't kern or find system fonts.
* Bad, because its `OS/2` reader doesn't give the cap height or x-height.

### skrift

skrift 0.4.0, released 2026-06-22, under ISC, with no runtime dependencies.

* Good, because it reads `kern` tables in OpenType's layout: -50.
* Bad, because it doesn't read Apple's layout of `kern`, `GPOS`, or `OS/2`.
* Bad, because it raised "Unsupported format" on the collection.

### tipo

tipo 0.0.2, its one release, 2013-03-27. It wasn't run.

* Bad, because it depends on activesupport.
* Bad, because by its code it reads only the `name` and `GSUB` tables, so it gives none of the measures.

### harfbuzz-ruby

harfbuzz-ruby 1.1.0. It wasn't installed.

* Bad, because by its rubygems.org metadata it binds a C library through ffi, which isn't a default gem.

### freetype

freetype 0.0.6. It wasn't installed.

* Bad, because by its rubygems.org metadata it binds a C library through ffi, which isn't a default gem.

## More Information

Revisit the decision when a library in pure Ruby, with no runtime dependencies outside Ruby's default gems, reads font collections and pair kerning from both `GPOS` and `kern`, or when Fount's requirements allow runtime dependencies.
