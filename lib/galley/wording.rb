# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Wording < Data.define(:string, :wrap, :wide_words)
    WRAPS = { even: Leveling, full: Filling }.freeze
    WORDS = { whole: Words, broken: Breaking }.freeze
    private_constant :WRAPS, :WORDS

    def set(font, room) = lines(Measure.of(font, room)).map { Line.of(font, it) }

    def lines(measure) = string.lines.flat_map { WRAPS.fetch(wrap).lines(pieces(it, measure), measure) }

    private def pieces(written, measure) = WORDS.fetch(wide_words).of(written, measure)
  end
  private_constant :Wording
end
