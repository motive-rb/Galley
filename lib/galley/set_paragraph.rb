# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class SetParagraph < Data.define(:lines, :fits)
    include Printed

    def fits? = fits

    def words = lines.flat_map(&:words)
  end
end
