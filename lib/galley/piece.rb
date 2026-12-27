# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Piece < Data.define(:space, :string)
    CLINGING = /\A#{Regexp.union(Kinsoku::NOT_AT_START.chars)}/
    HOLDING = /#{Regexp.union(Kinsoku::NOT_AT_END.chars)}\z/
    private_constant :CLINGING, :HOLDING

    def self.kept(pieces) = pieces.chunk_while { |piece, following| piece.holds?(following) }.map { it.reduce(:+) }

    def self.after(text) = new(text[/\A\s*/].to_s, text.sub(/\A\s*/, ""))

    def words = cut(*string.split(/(?<=\S)(?=\s)/))

    def characters = cut(*clusters.map(&:join))

    def within(measure) = measure.fits?(string) ? [self] : characters

    def holds?(following) = string.match?(HOLDING) || following.string.match?(CLINGING)

    def +(other) = with(string: "#{string}#{other}")

    def to_s = "#{space}#{string}"

    private def clusters = string.grapheme_clusters.chunk_while { |before, _| before.match?(/\A\s\z/) }

    private def cut(first = "", *rest) = [with(string: first), *rest.map { Piece.after(it) }]
  end
  private_constant :Piece
end
