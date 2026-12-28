# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Standing < Block
    def self.of(footing, name:, gap:) = new(name:, height: footing.height, width: footing.width, gap:, footing:)

    def initialize(name:, height:, footing:, **measures)
      @footing = footing
      super(name:, height:, **measures)
    end

    def with(**changes) = Standing.new(name:, height:, gap:, width:, drop:, footing: @footing, **changes)

    def ==(other) = super && footing == other.footing

    def eql?(other) = super && footing.eql?(other.footing)

    def hash = [super, footing].hash

    protected def footing = @footing

    private def lines(boxes) = { name => @footing.line_in(boxes.fetch(name)) }

    private def kind = self.class.superclass.to_s
  end
  private_constant :Standing
end
