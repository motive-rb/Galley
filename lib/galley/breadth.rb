# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Breadth < Data.define(:room, :font, :limits)
    def self.of(room, font) = new(room, font, {})

    def limit(text) = limits[text] ||= room.limit(font.width(text))

    def over?(text, size) = limit(text) < room.loosened(size)
  end
  private_constant :Breadth
end
