# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Noting < Data.define(:breadth, :size, :noted)
    def self.at(size, breadth) = new(breadth, size, [])

    def fits?(text) = !breadth.over?(noted_down(text), size)

    def limits(texts) = texts.map { breadth.limit(it) }

    private def noted_down(text) = text.tap { noted << it }
  end
  private_constant :Noting
end
