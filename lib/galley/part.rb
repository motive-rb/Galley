# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Part < Data.define(:first, :string, :start, :width)
    def self.joined(parts) = parts.chunk_while { |part, following| part.last == following.first }.map { it.reduce(:+) }

    def self.turned(parts, about = Span.around(parts.map(&:span))) = parts.map { it.turned(about) }

    def last = first + string.size

    def finish = start + width

    def span = Span.new(start, width)

    def +(other) = with(string: "#{string}#{other.string}", width: other.finish - start)

    def turned(about) = with(start: about.start + (about.finish - finish))

    def word(spelling) = Word.__send__(:new, string:, box: Box.of(span, spelling.box.down), spelling:, first:)
  end
  private_constant :Part
end
