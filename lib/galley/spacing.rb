# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Spacing < Data.define(:ruler, :text)
    def letters = PlacedLetter.spaced(placed)

    private def placed = marks.map { |before, string| letter(before, string) }

    private def marks = Matches.in(text, /\X/) + ending

    private def ending = [[text, ""]]

    private def letter(before, string) = PlacedLetter.new(string, ruler.start(before, string), 0.0)
  end
  private_constant :Spacing
end
