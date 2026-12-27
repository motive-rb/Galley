# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Spelling < Data.define(:texts, :box)
    def words = Part.joined(readings.flat_map(&:words)).map { it.word(self) }

    def letters = Letters.new(readings.flat_map { it.letters(box) })

    def letters_of(first, size) = Characters.new(letters).letters_of(first, size)

    def caret(index) = box.with(x: places.fetch(index), width: 0.0)

    private def places = [*letters.map { it.box.x }, box.right]

    private def readings = Readings.new(texts, box.x).all
  end
  private_constant :Spelling
end
