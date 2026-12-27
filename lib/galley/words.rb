# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Words
    def self.of(text, _measure) = Piece.new("", text.split.join(" ")).words
  end
  private_constant :Words
end
