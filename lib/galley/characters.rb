# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Characters < Data.define(:letters)
    def letters_of(first, size) = Letters.new(each.drop(first).take(size).uniq(&:object_id))

    private def each = letters.flat_map { |letter| [letter] * letter.string.size }
  end
  private_constant :Characters
end
