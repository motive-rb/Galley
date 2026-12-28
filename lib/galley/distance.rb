# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Distance < Data.define(:given)
    def at(size) = fixed? ? given : given.call(size)

    private def fixed? = given.is_a?(Numeric)
  end
  private_constant :Distance
end
