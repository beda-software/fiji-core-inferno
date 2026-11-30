#!/usr/bin/env ruby
# frozen_string_literal: true

before_path, after_path = ARGV
abort 'Usage: build_ig_update_pr_body.rb BEFORE_VERSIONS_FILE AFTER_VERSIONS_FILE' unless after_path

def read_versions(path)
  File.readlines(path, chomp: true).to_h { |line| line.split(' ', 2) }
end

def changed_versions(before, after)
  (before.keys | after.keys).sort.filter_map do |slug|
    b = before[slug]
    a = after[slug]
    [slug, b, a] if b != a
  end
end

def run_url
  server = ENV.fetch('GITHUB_SERVER_URL', nil)
  repo = ENV.fetch('GITHUB_REPOSITORY', nil)
  run_id = ENV.fetch('GITHUB_RUN_ID', nil)
  "#{server}/#{repo}/actions/runs/#{run_id}"
end

def print_pr_body(versions)
  puts '## Automated IG update'
  puts
  actor = ENV.fetch('GITHUB_ACTOR', nil)
  puts "This PR was opened automatically by the [Update IG Suites](#{run_url}) workflow" \
       "#{actor ? ", triggered by @#{actor}" : ''}."
  puts
  puts 'It ran `make ig_download` to fetch the latest non-ignored version of each configured IG, ' \
       'then `make generate` to regenerate its Inferno test suite.'
  puts
  print_version_table(versions)
  puts
  puts "Review the generated diff carefully before merging — check the [workflow log](#{run_url}) " \
       'for any `StructureDefinition resource not found` warnings from the generator.'
end

def print_version_table(versions)
  if versions.empty?
    puts 'No configured IG had a new version available — this regenerates the suite(s) from the ' \
         'currently-pinned IG package(s) anyway (e.g. because the generator itself changed).'
    return
  end

  puts '| IG | Before | After |'
  puts '|---|---|---|'
  versions.each { |slug, b, a| puts "| #{slug} | #{b || '(new)'} | #{a || b} |" }
end

exit 1 if `git status --porcelain`.strip.empty?

before = read_versions(before_path)
after = read_versions(after_path)
print_pr_body(changed_versions(before, after))
