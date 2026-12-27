# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"
require "tmpdir"
require "yaml"

# The weekly run of Poka-Yoke Mutation writes the defects that the tests miss
# into a GitHub issue (.github/workflows/mutation.yml), with a jq program, which
# these tests run over reports of their own. GitHub refuses a text of more than
# 65,536 characters.
class MutationIssueTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_lists_each_defect_that_the_tests_miss
    text = issue(defect("Survived"), defect("NoCoverage"), defect("Killed"))

    assert_includes text, "2 in all"
    assert_equal 2, listed(text)
  end

  def test_shows_a_defect_as_a_diff_of_its_lines = assert_includes issue(defect("Survived")), "```diff\n-total = 1\n+total = 0\n```\n"

  def test_writes_nothing_when_the_tests_miss_none = assert_empty issue(defect("Killed"))

  def test_stays_short_enough_for_github = assert_operator long_issue.length, :<=, 65_536

  def test_lists_only_whole_defects
    text = long_issue

    assert_operator listed(text), :<, 100
    assert_equal listed(text), text.scan(/^```diff\n.*?^```$/m).size
    assert text.end_with?("```\n\n")
  end

  def test_says_how_many_of_the_defects_it_lists
    text = long_issue

    assert_includes text, "The tests pass with 100 defects"
    assert_includes text, "only #{listed(text)} of them are listed here"
  end

  def test_a_defect_too_long_to_list_leaves_room_for_the_others
    text = issue(defect("Survived", "0" * 70_000), defect("Survived"))

    assert_includes text, "only 1 of them are listed here"
    assert_equal 1, listed(text)
  end

  private def long_issue = issue(*Array.new(100) { defect("Survived", "0" * 1000) })

  private def listed(text) = text.scan(%r{^\[lib/invoice\.rb, line 1\]}).size

  private def defect(status, replacement = "0") = { status:, replacement:, location: { start: { line: 1, column: 9 }, end: { line: 1, column: 10 } } }

  # The text that the workflow's jq program writes for a report of +defects+.
  private def issue(*defects)
    Dir.mktmpdir("gate-mutation-issue-") do |folder|
      program, report = %w[program.jq mutation.json].map { File.join(folder, it) }
      File.write(program, step.fetch("run")[/jq --raw-output '(.*?)' mutation\.json/m, 1])
      File.write(report, JSON.generate(files: { "lib/invoice.rb" => { source: "total = 1\n", mutants: defects } }))
      text, status = Open3.capture2({ "MARKER" => step.dig("env", "MARKER"), "RUN" => "run", "FILES" => "files" }, "jq", "--raw-output", "--from-file", program, report)
      assert_predicate status, :success?
      text
    end
  end

  private def step
    steps = YAML.safe_load_file(File.join(ROOT, ".github/workflows/mutation.yml")).dig("jobs", "report", "steps")
    steps.find { it["name"] == "Open, update, or close the issue" }
  end
end
