# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Dropping < Data.define(:room, :blocks)
    def names = next_to_go.flat_map { |block| [block.name, *without(block).names] }

    private def next_to_go = [too_wide || lowest].compact

    private def too_wide = optional.find { !room.wide_enough?(it) }

    private def lowest = (optional.first unless room.deep_enough?(blocks))

    private def optional = blocks.select(&:drop).sort_by { it.drop.to_f }

    private def without(block) = with(blocks: blocks - [block])
  end
  private_constant :Dropping
end
