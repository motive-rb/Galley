# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Sizing < Data.define(:wording, :breadth, :depth)
    def size(most)
      draft = draft(start(most))
      draft = draft(draft.following) until draft.done?
      draft.size
    end

    private def start(most) = depth.alone.clamp(0.0, most)

    private def draft(size) = Draft.new(Breaks.of(wording, Noting.at(size, breadth)), depth)
  end
  private_constant :Sizing
end
