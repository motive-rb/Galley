# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Frame < Data.define(:stack, :leading)
    PLACING = %i[align stand].freeze
    private_constant :PLACING

    def self.of(space, **how) = new(Stack.new(space:, **how.slice(*PLACING)), Leading.of(**how.except(*PLACING)))

    def set(wording, font) = stand(wording.set(font, widest))

    def over?(count, line) = leading.length(count, line) > height

    def alone(line) = height.fdiv(leading.height(line))

    private def stand(lines) = placed(lines).then { SetParagraph.new(it.lines.values, it.fits?) }

    private def placed(lines) = stack.place(leading.blocks(lines))

    private def height = stack.space.height

    private def widest = Room.new(stack.space).widest
  end
  private_constant :Frame
end
