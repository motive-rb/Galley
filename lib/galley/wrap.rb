# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Wrap < Data.define(:room, :width)
    def self.within(room, &width) = new(room, width)

    def lines(text) = filled(Words.of(text, measure)).reject(&:empty?)

    def balanced(text) = lines(text).then { |lines| (lines.size < 2) ? lines : Balance.new(self, text, lines).lines }

    def broken(text) = lines(text).flat_map { measure.fits?(it) ? [it] : filled(characters(it)) }

    def hanging(line) = Hang.new(self, line).lines

    private def characters(line) = line.chars.map { Piece.new("", it) }

    private def filled(pieces) = Filling.lines(pieces, measure)

    private def measure = Measure.new(room, width)
  end
end
