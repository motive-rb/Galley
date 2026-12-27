# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Matches
    def self.in(string, pattern) = string.to_enum(:scan, pattern).filter_map { Regexp.last_match }.map { [it.pre_match, it.to_s] }
  end
  private_constant :Matches
end
