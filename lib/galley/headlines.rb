# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Headlines
    def initialize(width, face, strings, most: Float::INFINITY)
      @width = width
      @face = face
      @strings = strings
      @most = most
    end

    def lines = @strings.empty? ? [] : filled.lines

    private def filled = Snug.new(size).set { fitted(set(@face.at(it))) }

    private def fitted(lines) = SetParagraph.new(lines, lines.all? { it.fits?(@width) })

    private def set(font) = @strings.map { Line.of(font, it) }

    private def size = (limits.min || @most).clamp(0.0, @most)

    private def limits = widths.select(&:positive?).map { @width.fdiv(it) }

    private def widths = set(@face.at(1.0)).map(&:width)
  end
  private_constant :Headlines
end
