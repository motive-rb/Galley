# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Leading < Data.define(:by, :gap, :leading)
    def self.of(by: :box, gap: nil, leading: nil)
      raise ArgumentError, "give a leading or a gap, not both" if gap && leading

      new(Choice::BY.take(by), gap, leading)
    end

    def blocks(lines) = lines.each_with_index.map { |line, index| line.block(index, by:, gap: above(line)) }

    def length(count, line) = height(line) + ((count - 1) * step(line))

    def height(line) = line.public_send(by).height

    private def step(line) = height(line) + above(line)

    private def above(line) = leading ? leading - height(line) : gap.to_f
  end
  private_constant :Leading
end
