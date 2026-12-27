# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Filling < Data.define(:measure, :lines)
    def self.lines(pieces, measure) = pieces.reduce(new(measure, [])) { |filling, piece| filling.add(piece) }.lines

    def add(piece) = with(lines: joins?(piece) ? [*before, joined(piece)] : [*lines, piece.delete_prefix(" ")])

    private def joins?(piece) = lines.any? && measure.fits?(joined(piece))

    private def joined(piece) = "#{lines.last}#{piece}"

    private def before = lines.take(lines.size - 1)
  end
  private_constant :Filling
end
