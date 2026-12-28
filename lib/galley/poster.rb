# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Poster
    BREAKING = %i[wrap wide_words].freeze
    private_constant :BREAKING

    def initialize(space, face, string, most: Float::INFINITY, **how)
      @face = face
      @most = most
      @paragraph = Paragraph.new(font: face.at(1.0), string:, **how.slice(*BREAKING))
      @framing = Framing.new(space, how.except(*BREAKING))
    end

    def set = Snug.new(size).set { @framing.at(it).set(wording, @face.at(it)) }

    private def size = Sizing.new(wording, breadth, Depth.new(@framing, @face)).size(@most)

    private def wording = Wording.of(@paragraph)

    private def breadth = Breadth.of(Room.new(@framing.space), @paragraph.font)
  end
  private_constant :Poster
end
