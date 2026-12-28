# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Spaces
    NO_BREAK = "\u00A0\u2007\u202F"
    BREAKING = /[[:space:]&&[^#{NO_BREAK}]]/

    def self.tidied(text) = text.encode(Encoding::UTF_8).split.join(" ").sub(/#{BREAKING}+\z/, "")
  end
  private_constant :Spaces
end
