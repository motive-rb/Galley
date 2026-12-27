# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Opening < Data.define(:string, :size, :width)
    def self.all(pieces, measure) = growing(pieces, measure).take_while { it.stands?(measure.room) }

    private_class_method def self.growing(pieces, measure) = (1..(pieces.size)).lazy.map { of(pieces.take(it), measure) }

    private_class_method def self.of(pieces, measure) = text(pieces).then { new(it, pieces.size, measure.width.call(it)) }

    private_class_method def self.text(pieces) = pieces.join.delete_prefix(" ")

    def stands?(room) = size == 1 || width <= room

    def alone = (size == 1) ? 1 : 0

    def square = width * width
  end
  private_constant :Opening
end
