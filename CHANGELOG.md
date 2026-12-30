# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.12.1] - 2026-12-30

### Added

- Galley is on RubyGems.org: run `gem install galley`, or `bundle add galley` in a project with a `Gemfile`.

## [0.12.0] - 2026-12-28

### Changed

- **Breaking:** `by:` takes only `:caps` or `:box`, and raises ArgumentError for anything else where you give it, naming the option, the value, and what it takes. A String such as `"caps"` worked, and another name raised NoMethodError, or nothing when there were no lines.
- **Breaking:** `wrap:` and `wide_words:` raise ArgumentError for anything but the Symbols they list, when the paragraph is made, naming the option, the value, and what it takes. They raised KeyError, and only when the paragraph was set.

## [0.11.0] - 2026-12-28

### Changed

- **Breaking:** `align:` and `stand:` take only the Symbols that they list, and raise ArgumentError for anything else where you give it, naming the option, the value, and what it takes. A String such as `"center"` worked for some methods, and a misspelled name raised NoMethodError, or nothing when there was no text.

## [0.10.0] - 2026-12-28

### Changed

- **Breaking:** `Galley::Word#with` takes only `box:`, for a word that moves. It raises ArgumentError for `string:`, which made a word whose letters were still those of the old string.

## [0.9.0] - 2026-12-28

### Added

- `Galley::Grid#cell`, `#columns`, and `#gap`: the grid's first cell, how many cells a row holds, and how far apart they are.

### Changed

- **Breaking:** A `Galley::Grid` is those three. It prints them, `to_h` and pattern matching give them, and `with` takes them, where all of these had `across`, `down`, and `columns`.

## [0.8.0] - 2026-12-28

### Changed

- **Breaking:** The block of a line is equal to another only when their lines are, they stand by the same box, and their measures are the same. Blocks of two different lines with the same measures were equal, so `uniq` dropped one of them.

## [0.7.2] - 2026-12-28

### Changed

- The reference has a page for no private class or module. It's made from the signatures, so it no longer shows the source of Galley's methods.

## [0.7.1] - 2026-12-28

### Changed

- When you type-check against Galley, you get the signatures of the classes you can use, and of no private class or module. Each of those classes declares what you can call on it, such as `inspect`. If your signatures name a private one, such as `Galley::_Gauge`, take it out.

## [0.7.0] - 2026-12-28

### Removed

- **Breaking:** `Galley::Block#placed` and `Galley::Block#lines`, which only `Galley::Stack` had a use for, and the `_Stacked` interface in the signatures, so `Galley::Stack#place` and `#fit` take blocks.

### Changed

- `Galley::Line#block` answers a `Galley::Block`, so it has `with`, pattern matching, and `to_h` as any block does, and it prints as one, where it printed its line and every text's font with it.

## [0.6.1] - 2026-12-28

### Changed

- A `Galley::Text`, a `Galley::Line`, a `Galley::Paragraph`, and a `Galley::SetParagraph` print on one line what tells a person which one they have, with each font as the font prints itself.

## [0.6.0] - 2026-12-28

### Changed

- **Breaking:** A `Galley::Word` is its `string` and its `box`: two words with the same ones are equal, whatever lines they're from, and `to_h` and pattern matching give those two, where they also gave `spelling` and `first`. `Galley::Word.new` is private, since `words` makes words.
- A `Galley::Word` prints on one line, such as `#<Galley::Word "Pay" x=0.0, y=-22.8, width=40.44, height=27.96>`, where it printed its line and every text's font with it.

## [0.5.7] - 2026-12-28

### Fixed

- `Galley::Paragraph.filling` sets the text at most twice where no size fits the space, such as with a `leading` too tall for it. It set the text 55 times there, which could take seconds.

## [0.5.6] - 2026-12-28

### Fixed

- `Galley::Line#words` works with text in an encoding other than UTF-8, such as ISO-8859-1. It raised `Encoding::CompatibilityError` when such text had a character outside ASCII, such as "é". A line's words and letters are in UTF-8, whatever encoding its texts are in.
- `Galley::Kinsoku.lines` breaks text in an encoding other than UTF-8, such as Shift_JIS, and gives your block strings in UTF-8. It raised `Encoding::CompatibilityError` for Japanese in such an encoding.
- `Galley::Wrap#hanging` answers lines in UTF-8, whatever encoding the line is in, as the other methods of `Galley::Wrap` do. It could answer some lines in UTF-8 and some in the line's encoding.

## [0.5.5] - 2026-12-28

### Fixed

- `Galley::Paragraph` and `Galley::Wrap` break text in an encoding other than UTF-8, such as ISO-8859-1, into lines, which are in UTF-8. Since 0.5.1, they raised Encoding::CompatibilityError when such text had a character outside ASCII, such as "é".

## [0.5.4] - 2026-12-28

### Added

- `Galley::Paragraph.filling(box, face, string)` answers a `Galley::SetParagraph` at the largest size at which the text fits the box both ways, with its lines broken for that size. It takes `most:`, and the options of `Paragraph.new` and `Paragraph#in`. You don't know the size beforehand, so `leading:` and `gap:` can also be anything that's called with a size and answers the distance for it, such as `->(size) { size * 1.2 }`.

## [0.5.3] - 2026-12-28

### Added

- `Galley::Line.filling(width, face, strings)` answers lines all at one size, the largest at which the widest of them fits the width. It works the size out, so it's exact, and you don't have to try one after another. `most:` is a size that they never go past. `face` is a typeface: any object that answers a font `at(size)`, such as a `Fount::Face`.

## [0.5.2] - 2026-12-28

### Fixed

- `Galley::Line#words` and `Galley::SetParagraph#words` answer what a no-break space joins as one word, with one box around all of it, as a line keeps it together. "10 km" and "Bonjour !", each with a no-break space in it, were two words each. The word's letters include the space.

## [0.5.1] - 2026-12-28

### Changed

- `Galley::Paragraph`, `Galley::Wrap`, and `Galley::Kinsoku.lines` break lines at a space of any width, such as an em space (U+2003) or the full-width space of Japanese (U+3000). They broke only at ordinary spaces, tabs, and line breaks. Such a space keeps its width where a line doesn't break at it.

### Fixed

- No line breaks beside a no-break space (U+00A0, U+2007, or U+202F). `Galley::Wrap#broken`, `Galley::Kinsoku.lines`, and a `Galley::Paragraph` with `wide_words: :broken` could break one there, inside a word too wide for its space, and so start a line with the "!" of "Bonjour !".
- `Galley::Wrap#broken` keeps a letter together with the marks that combine with it.

## [0.5.0] - 2026-12-28

### Added

- `Galley::Line#letters` answers a line's letters in order, spaces included, each a `Galley::Letter` with its `string` and the `box` it stands in, so you can drop them in one by one. `Galley::Word#letters` answers a word's. Any run of them has a box too, such as `line.letters[2..6].box`, around the third to the seventh.
- `Galley::Line#caret` answers where a caret stands, as a box with no width: before the first letter, between any two, or after the last.
- Letters and carets need a font with a `letters` method that says where each letter stands, such as a `Fount::Font`. With any other font, asking for them raises NoMethodError. Their boxes are false in a script whose letters join, trade places, or go from right to left, such as Arabic. Words are right there.
- `Galley::LettersByWidth.new(font)` places the letters of a font without that method, by its widths alone, and you can use it wherever you use a font. The places are wrong where the font moves the second letter of a pair, or joins letters.

### Changed

- **Breaking:** `Galley::Word.new` takes more than a string and a box: it needs the line that the word is in. `Galley::Line#words` makes words for you.

## [0.4.1] - 2026-12-27

### Added

- `Galley::Line#words` answers a line's words in reading order, each a `Galley::Word` with its `string` and the `box` it stands in, so you can highlight a word as a voice says it. It works with every font. A word that's set in several of the line's texts is one word, and words in Arabic, Hebrew, and other right-to-left scripts stand where their readers look for them.
- `Galley::SetParagraph#words` answers the words of a whole paragraph in reading order, whichever line each is on.

## [0.4.0] - 2026-12-27

### Changed

- **Breaking:** `Galley::Kinsoku.lines` breaks text where a `Galley::Paragraph` with `wide_words: :broken` and `wrap: :full` breaks it. Each line takes as much of the text as your block leaves on one line, so lines that your block evens out come out full: for even lines, use a `Paragraph`. A line break in the text stays. Characters that have to stay together, such as "剣」。", share a line even when your block has no room for them. They no longer come apart.

### Fixed

- `Galley::Kinsoku.lines` never starts a line with a character of `NOT_AT_START`, or ends one with a character of `NOT_AT_END`, however many come together. In a room for 3 characters, "です。」と" broke before "。」", and now breaks into "で", "す。」", and "と".
- `Galley::Kinsoku.lines` keeps the space between two words that share a line. It lost some, such as the one between ")" and "now" in "see (this) now".

## [0.3.3] - 2026-12-27

### Added

- `Galley::Paragraph` takes `wide_words: :broken` to break a word wider than its space between characters, as Japanese needs. No line then starts or ends with a character that `Galley::Kinsoku` keeps from there. Without it, such a word stands alone on its line, and the paragraph doesn't fit.

## [0.3.2] - 2026-12-27

### Added

- `Galley::Paragraph`: text broken into lines and stood in a space in one step. `Paragraph.new(font:, string:).in(box, align: :start, stand: :finish, leading: 58.0)` answers a `Galley::SetParagraph`, whose `lines` already stand where they go and whose `fits?` says whether they fit the space both ways. Lines come out as even as the words allow, or each as full as it goes with `wrap: :full`. They stand `leading:` apart, from one baseline to the next, or `gap:` apart, from one line box to the next or, with `by: :caps`, from one baseline to the next line's capitals.

## [0.3.1] - 2026-12-27

### Fixed

- `Galley::Stack#fit` leaves out only the blocks whose absence helps. At the smallest scale, it leaves out each block that has a `drop` rank and is too wide itself, and then, while the rest is too tall, the one with the lowest rank. A block that has to stay and is too wide no longer costs other blocks their place, and a block that's too wide no longer takes narrower ones of a lower rank with it.

## [0.3.0] - 2026-12-27

### Added

- `Galley::Stack` takes `align:` to place each thing across its space: `:start` at its left, `:center`, `:middle` (the default), or `:finish` at its right. `:center` starts a thing too wide for the space at its left, and `:middle` keeps it centered.

### Changed

- **Breaking:** `Galley::Block#placed` takes the span across and an alignment, `placed(top, across, align)`, not a middle.

## [0.2.0] - 2026-12-27

### Changed

- **Breaking:** `Galley::Stack` takes `stand:`, not `align:`, to place its things down its space: `Stack.new(space: box, stand: :start)` starts them at the top. It takes `:start`, `:center` (the default), `:middle`, and `:finish`.

## [0.1.2] - 2026-12-27

### Fixed

- `Galley::Stack#place` and `#fit` answer that things fit only when they fit across the stack's space as well as down it. A block or line wider than the space doesn't fit, so `#fit` answers a smaller scale for it, and leaves out blocks that have a `drop` rank when the smallest scale is still too large.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/Galley`, where you find the project's source and releases and report a vulnerability.

## [0.1.0] - 2026-12-22

### Added

- `Galley::Box` and `Galley::Span`: a rectangle that you can cut, inset, or wrap around others, and where it starts and how long it is along one axis.
- `Galley::Line` and `Galley::Text`: text set in the fonts you give it, on a baseline, with the box of the line, of its capitals, and of each of its columns. A font is any object with `ascent`, `descent`, `cap_height`, and `width(text)`.
- `Galley::Type`: a typeface at one size, measured by you or taken from a font.
- `Galley::Stack`: blocks and lines of type one under another. It shrinks them until they fit, and leaves out the least needed `Galley::Block` when nothing else fits.
- `Galley::Places`: where each thing in a stack goes, asked for by name.
- `Galley::Row`: things side by side, centered or from the left, squeezed when they're too wide.
- `Galley::Grid`: cells of one size in rows, centered on a point or filling a space.
- `Galley::Spread`: things a step apart about a middle, closer together when there are many.
- `Galley::Shrink` and `Galley::Grow`: the largest size of type that fits.
- `Galley::Wrap`: text broken into lines that fit a width, filled, balanced, or with an indent kept.
- `Galley::Kinsoku`: Japanese line breaks fixed by the kinsoku shori rules.

[Unreleased]: https://github.com/motive-rb/Galley/compare/v0.12.1...HEAD
[0.12.1]: https://github.com/motive-rb/Galley/releases/tag/v0.12.1
[0.12.0]: https://github.com/motive-rb/Galley/releases/tag/v0.12.0
[0.11.0]: https://github.com/motive-rb/Galley/releases/tag/v0.11.0
[0.10.0]: https://github.com/motive-rb/Galley/releases/tag/v0.10.0
[0.9.0]: https://github.com/motive-rb/Galley/releases/tag/v0.9.0
[0.8.0]: https://github.com/motive-rb/Galley/releases/tag/v0.8.0
[0.7.2]: https://github.com/motive-rb/Galley/releases/tag/v0.7.2
[0.7.1]: https://github.com/motive-rb/Galley/releases/tag/v0.7.1
[0.7.0]: https://github.com/motive-rb/Galley/releases/tag/v0.7.0
[0.6.1]: https://github.com/motive-rb/Galley/releases/tag/v0.6.1
[0.6.0]: https://github.com/motive-rb/Galley/releases/tag/v0.6.0
[0.5.7]: https://github.com/motive-rb/Galley/releases/tag/v0.5.7
[0.5.6]: https://github.com/motive-rb/Galley/releases/tag/v0.5.6
[0.5.5]: https://github.com/motive-rb/Galley/releases/tag/v0.5.5
[0.5.4]: https://github.com/motive-rb/Galley/releases/tag/v0.5.4
[0.5.3]: https://github.com/motive-rb/Galley/releases/tag/v0.5.3
[0.5.2]: https://github.com/motive-rb/Galley/releases/tag/v0.5.2
[0.5.1]: https://github.com/motive-rb/Galley/releases/tag/v0.5.1
[0.5.0]: https://github.com/motive-rb/Galley/releases/tag/v0.5.0
[0.4.1]: https://github.com/motive-rb/Galley/releases/tag/v0.4.1
[0.4.0]: https://github.com/motive-rb/Galley/releases/tag/v0.4.0
[0.3.3]: https://github.com/motive-rb/Galley/releases/tag/v0.3.3
[0.3.2]: https://github.com/motive-rb/Galley/releases/tag/v0.3.2
[0.3.1]: https://github.com/motive-rb/Galley/releases/tag/v0.3.1
[0.3.0]: https://github.com/motive-rb/Galley/releases/tag/v0.3.0
[0.2.0]: https://github.com/motive-rb/Galley/releases/tag/v0.2.0
[0.1.2]: https://github.com/motive-rb/Galley/releases/tag/v0.1.2
[0.1.1]: https://github.com/motive-rb/Galley/releases/tag/v0.1.1
[0.1.0]: https://github.com/motive-rb/Galley/releases/tag/v0.1.0
