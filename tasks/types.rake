# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "lib/gate/manifest"
require_relative "lib/gate/surface"

desc "Fail when Steep finds a type error in a package (Steepfile has a target for each)"
task :steep do
  sh "bundle", "exec", "steep", "check"
end

# The gem doesn't list Fount, so its own target of the Steepfile can't see the
# seam between them. tasks/seams/Steepfile loads the signatures of the gem and
# of Fount together and checks the seam.
desc "Fail when Fount's fonts stop meeting what the gem asks of them"
task :seams do
  sh "bundle", "exec", "steep", "check", "--steepfile=tasks/seams/Steepfile"
end

namespace :rbs do
  desc "Validate each package's signatures, with the libraries its manifest lists"
  task :validate do
    PACKAGES.each do |package|
      sh "bundle", "exec", "rbs", *Gate::Manifest.in(package.sig).libraries.flat_map { ["-r", it] }, "-I", package.sig, "validate"
    end
  end
end

# RBS has no visibility for a class, so the signatures of the gem's private
# classes are under sig/_internal/, which the documentation site leaves out too
# (.config/rdoculous/config.kdl).
desc "Fail when a signature isn't where its class's visibility puts it, or the public signatures don't validate alone"
task :surface do
  require_relative "../lib/galley"
  surface = Gate::Surface.new(namespace: Galley, signatures: Dir["sig/**/*.rbs"].to_h { [it, File.read(it)] })
  faults = surface.faults
  abort faults.join("\n") unless faults.empty?
  sh "bundle", "exec", "rbs", *surface.public_files.flat_map { ["-I", it] }, "validate"
end

namespace :docs do
  PACKAGES.each do |package|
    # RDoc reads the current folder when it is given no folder, so the task
    # skips RDoc for a package with nothing to document.
    desc "Fail when a public class, module, constant, or method of #{package.name} has no doc comment"
    task package.name do
      folders = package.documented
      next puts "#{package.name} has no lib/ or sig/ to document" if folders.empty?

      # The doc comments live in sig/, beside the signatures, so RDoc reads
      # both, and counts what sig/ documents. With --dry-run, RDoc only
      # reports, and writes nothing.
      sh "bundle", "exec", "rdoc", "--dry-run", "--quiet", "--coverage-report", *folders
    end
  end
end
