# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Reading < Data.define(:text, :first, :start)
    WORD = /[^[:space:]]+/
    private_constant :WORD

    def words = Bidi.new(parts, across).placed

    private def across = Span.new(start, text.width)

    private def parts = Matches.in(text.string, WORD).map { |before, word| part(before, word) }

    private def part(before, word) = Part.new(first + before.size, word, start_of(before, word), width(word))

    private def start_of(before, word) = start + (width(before + word) - width(word))

    private def width(string) = text.font.width(string)
  end
  private_constant :Reading
end
