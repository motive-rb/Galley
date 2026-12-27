# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Words
    def self.of(text, _measure) = text.split.join(" ").split(/(?= )/)

    def self.start(piece) = piece.delete_prefix(" ")

    def self.characters(piece) = piece.each_grapheme_cluster.chunk_while { |before, _| before == " " }.map(&:join)
  end
  private_constant :Words
end
