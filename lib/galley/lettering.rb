# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Lettering < Data.define(:text, :box)
    LACKING = "the font has no method letters(text), which says where each letter stands: Galley::LettersByWidth can work that out from its widths"
    private_constant :LACKING

    def letters = placed.map { Letter.new(it.string, box_from(it.x, it.advance)) }

    private def placed = placing.call(text.string)

    private def placing
      font.method(:letters)
    rescue NameError
      raise NoMethodError, LACKING
    end

    private def font = text.font

    private def box_from(start, width) = box.with(x: box.x + start, width:)
  end
  private_constant :Lettering
end
