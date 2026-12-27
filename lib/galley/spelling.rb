# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Spelling < Data.define(:texts, :box)
    def words = Part.joined(parts).map { it.word(box) }

    private def parts = readings.flat_map(&:words)

    private def readings = texts.starts(box.x).map { |name, start| reading(name, start) }

    private def reading(name, start) = Reading.new(strings.fetch(name), before(name), start)

    private def before(name) = strings.take_while { |other, _| other != name }.sum { |_, text| text.string.size }

    private def strings = texts.by_name
  end
  private_constant :Spelling
end
