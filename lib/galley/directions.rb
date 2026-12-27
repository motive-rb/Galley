# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Directions < Data.define(:codes)
    RIGHT_TO_LEFT = /[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF\u{10800}-\u{10FFF}\u{1E800}-\u{1EFFF}&&\p{L}]/
    CODES = { /\A\P{L}*#{RIGHT_TO_LEFT}/ => "R", /\p{L}/ => "L", /\p{Nd}/ => "D", // => "N" }.freeze
    GROUPS = { "L" => /R(?:[^L]*[RD])?|./, "R" => /L(?:[^R]*[LD])?|./ }.freeze
    private_constant :RIGHT_TO_LEFT, :CODES, :GROUPS

    def self.of(words) = new(words.map { code(it) }.join)

    private_class_method def self.code(word) = CODES.filter_map { |pattern, code| code if word.match?(pattern) }.first

    def leftward? = base == "R"

    def groups(words) = matches.map { |before, group| words.drop(before.size).take(group.size) }

    private def matches = Matches.in(codes, GROUPS.fetch(base))

    private def base = codes[/[LR]/] || "L"
  end
  private_constant :Directions
end
