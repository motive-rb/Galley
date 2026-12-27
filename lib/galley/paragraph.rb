# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Paragraph < Data.define(:font, :string, :wrap, :wide_words)
    WRAPS = { even: Leveling, full: Filling }.freeze
    WORDS = { whole: Words, broken: Breaking }.freeze
    private_constant :WRAPS, :WORDS

    def initialize(font:, string:, wrap: :even, wide_words: :whole) = super

    def in(space, **how) = Frame.of(space, **how).set(lines(measure(space)))

    private def lines(measure) = strings(measure).map { Line.of(font, it) }

    private def strings(measure) = string.lines.flat_map { broken(it, measure) }

    private def broken(written, measure) = WRAPS.fetch(wrap).lines(pieces(written, measure), measure)

    private def pieces(written, measure) = WORDS.fetch(wide_words).of(written, measure).then { it.empty? ? [""] : it }

    private def measure(space) = Measure.new(Room.new(space).widest, -> (text) { font.width(text) })
  end
end
