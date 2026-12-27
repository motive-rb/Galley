# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Paragraph < Data.define(:font, :string, :wrap)
    WRAPS = { even: Leveling, full: Filling }.freeze
    private_constant :WRAPS

    def initialize(font:, string:, wrap: :even) = super

    def in(space, **how) = Frame.of(space, **how).set(lines(measure(space)))

    private def lines(measure) = strings(measure).map { Line.of(font, it) }

    private def strings(measure) = string.lines.flat_map { broken(it, measure) }

    private def broken(written, measure) = WRAPS.fetch(wrap).lines(pieces(written), measure)

    private def pieces(written) = Words.of(written).then { it.empty? ? [""] : it }

    private def measure(space) = Measure.new(Room.new(space).widest, -> (text) { font.width(text) })
  end
end
