# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class LettersByWidth < Data.define(:font)
    def ascent = font.ascent

    def descent = font.descent

    def cap_height = font.cap_height

    def width(text) = font.width(text)

    def letters(text) = Spacing.new(Ruler.new(font, 0.0), text).letters
  end
end
