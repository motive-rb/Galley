# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Stack < Data.define(:space, :align, :stand)
    SLACK = 1e-6

    def initialize(space:, align: :middle, stand: :center)
      Choice::ALIGN.take(align)
      Choice::STAND.take(stand)
      super
    end

    def place(blocks, scale: 1.0) = placing(blocks, boxes(blocks), scale)

    def fit(scales, &blocks) = Fitting.of(room, scales, blocks).places(self)

    def lines(lines, by:, gap: 0.0)
      Choice::BY.take(by)
      place(lines.map { |name, line| line.block(name, by:, gap:) }).lines
    end

    private def room = Room.new(space)

    private def placing(blocks, boxes, scale) = Places.new(boxes:, scale:, fits: room.holds?(blocks), lines: standing(blocks, boxes))

    private def standing(blocks, boxes) = blocks.map { it.__send__(:lines, boxes) }.reduce({}, :merge)

    private def boxes(blocks) = placed(blocks, tops(blocks))

    private def placed(blocks, tops) = blocks.each_with_index.to_h { |block, index| block.__send__(:placed, tops.fetch(index), across, align) }

    private def across = space.across

    private def tops(blocks) = Run.of(blocks).starts_in(space.down, stand)
  end
end
