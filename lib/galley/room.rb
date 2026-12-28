# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Room < Data.define(:space)
    def holds?(blocks) = deep_enough?(blocks) && blocks.all? { wide_enough?(it) }

    def deep_enough?(blocks) = Run.of(blocks).length <= deepest

    def wide_enough?(block) = block.width <= widest

    def widest = space.width + Stack::SLACK

    def limit(width) = [space.width, 0.0].max.fdiv(width)

    def loosened(size) = size * limit(widest)

    private def deepest = space.height + Stack::SLACK
  end
  private_constant :Room
end
