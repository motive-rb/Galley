# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Draft < Data.define(:breaks, :depth)
    def size = breaks.size

    def done? = size.zero? || fits?

    def following = hopeless? ? edge : shrunk

    private def fits? = !(breaks.wide? || tall?(size))

    private def hopeless? = breaks.wide? || tall?(edge)

    private def shrunk = depth.largest(breaks.count, edge..size)

    private def tall?(size) = depth.over?(breaks.count, size)

    private def edge = breaks.edge
  end
  private_constant :Draft
end
