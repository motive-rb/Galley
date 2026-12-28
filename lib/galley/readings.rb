# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Readings < Data.define(:texts, :left)
    def all = texts.starts(left).map { |name, start| reading(name, start) }

    private def reading(name, start) = Reading.new(by_name.fetch(name), before(name), start)

    private def before(name) = by_name.take_while { |other, _| other != name }.sum { |_, text| text.string.size }

    private def by_name = texts.by_name.transform_values { it.with(string: it.string.encode(Encoding::UTF_8)) }
  end
  private_constant :Readings
end
