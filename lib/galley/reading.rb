# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Reading < Data.define(:text, :first, :start)
    WORD = /(?:(?!#{Spaces::BREAKING}).)+/m
    private_constant :WORD

    def words = Bidi.new(parts, across).placed

    def letters(line) = Lettering.new(text, line.with(x: start)).letters

    private def across = Span.new(start, text.width)

    private def parts = Matches.in(text.string, WORD).map { |before, word| part(before, word) }

    private def part(before, word) = Part.new(first_of(before), word, ruler.start(before, word), ruler.width(word))

    private def first_of(before) = first + before.size

    private def ruler = Ruler.new(text.font, start)
  end
  private_constant :Reading
end
