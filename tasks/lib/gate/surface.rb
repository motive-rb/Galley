# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "signature"

module Gate
  class Surface < Data.define(:namespace, :signatures)
    def public_files = shown.map(&:path)

    def faults = exposed + unshown

    private def exposed = shown.flat_map { it.exposures(callable) }

    private def unshown = (callable - declared).map { "#{namespace}::#{it} is public, and no signature outside #{Signature::INTERNAL} declares it" }

    private def declared = shown.flat_map(&:constants)

    private def shown = files.reject(&:internal?)

    private def files = signatures.map { |path, source| file(path, source) }

    private def file(path, source) = Signature.new(namespace: namespace.name.to_s, path:, source:)

    private def callable = namespace.constants.map(&:to_s)
  end
end
