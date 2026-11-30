#!/usr/bin/env ruby
# frozen_string_literal: true

# Backports the configs/<slug>/ layout (see MULTI_IG_IMPLEMENTATION_PLAN.md) onto a repo whose
# IG config file(s) still live at the root — e.g. au-fhir-core-inferno's
# config.basic.json + config.200.json. Run from the target repo's own root.
#
# Usage:
#   ruby migrate_to_configs_dir.rb --slug au_core --base config.basic.json \
#     --override config.200.json
#
# What it does:
#   - Asserts --slug matches the base config's own suite.title (title.downcase.tr(' ', '_'))
#     before touching anything, since that's what the generator will independently compute
#     module_directory from later — a mismatch here would silently break generation.
#   - git mv's --base to configs/<slug>/config.json (renamed, not just moved — the ig:generate/
#     ig:download tasks expect the base file to be named exactly that).
#   - git mv's each --override to configs/<slug>/<original-basename> (filename preserved).
#   - Never touches lib/ — module_directory was always derived from suite.title, not from the
#     config file's path, so lib/<slug>_test_kit/ stays exactly where it was.
#   - Greps Rakefile, Makefile, and .github/workflows/*.yml for the old paths afterward and
#     prints every remaining hit — it does not try to rewrite those itself, since adopting this
#     template's ig:generate[slug]/ig:download[slug] tasks vs. just repointing old hard-coded
#     paths is a judgment call for a human, not something safe to automate.

require 'optparse'
require 'json'
require 'fileutils'

def parse_options(argv)
  options = { overrides: [] }

  OptionParser.new do |opts|
    opts.banner = 'Usage: migrate_to_configs_dir.rb --slug SLUG --base FILE [--override FILE ...]'
    opts.on('--slug SLUG', 'Target configs/<slug>/ directory name') { |v| options[:slug] = v }
    opts.on('--base FILE', 'Base config file (merged first)') { |v| options[:base] = v }
    opts.on('--override FILE', 'Version-override config file (repeatable)') { |v| options[:overrides] << v }
    opts.on('-h', '--help', 'Show this help') do
      puts opts
      exit
    end
  end.parse!(argv)

  abort 'Error: --slug is required' if options[:slug].to_s.empty?
  abort 'Error: --base is required' if options[:base].to_s.empty?
  options
end

def validate_files_exist(options)
  [options[:base], *options[:overrides]].each do |path|
    abort "Error: #{path} not found" unless File.exist?(path)
  end
end

# The generator derives module_directory from suite.title alone, never from the config file's
# path — so --slug must already match what suite.title will independently produce, or
# generation will silently look in the wrong lib/ directory later.
def validate_slug_matches_title(options)
  base_config = JSON.parse(File.read(options[:base]))
  title = base_config.dig('suite', 'title')
  abort "Error: #{options[:base]}: suite.title is not set" if title.to_s.empty?

  expected_slug = title.downcase.tr(' ', '_')
  return if expected_slug == options[:slug]

  abort <<~MESSAGE
    Error: --slug #{options[:slug]} does not match #{options[:base]}'s suite.title #{title.inspect}
    (expected --slug #{expected_slug}). The generator derives lib/<slug>_test_kit/ from
    suite.title, not from --slug, so a mismatch here would silently break generation.
  MESSAGE
end

def git_mv(src, dst)
  system('git', 'mv', src, dst, exception: true)
  puts "  ✓ git mv #{src} → #{dst}"
end

def move_configs(options)
  target_dir = "configs/#{options[:slug]}"
  abort "Error: #{target_dir} already exists. Resolve manually before running this script." if Dir.exist?(target_dir)

  FileUtils.mkdir_p(target_dir)
  git_mv(options[:base], "#{target_dir}/config.json")
  options[:overrides].each { |override| git_mv(override, "#{target_dir}/#{File.basename(override)}") }

  puts "\nMoved. lib/ was not touched — lib/#{options[:slug]}_test_kit/ stays exactly where it was."
end

def report_stale_references(options)
  old_paths = [options[:base], *options[:overrides]]
  files_to_check = ['Rakefile', 'Makefile', *Dir.glob('.github/workflows/*.yml')].select { |f| File.exist?(f) }

  stale_hits = files_to_check.each_with_object([]) do |file, hits|
    content = File.read(file)
    old_paths.each { |old_path| hits << "#{file}: still references #{old_path}" if content.include?(old_path) }
  end

  if stale_hits.empty?
    puts "\nNo remaining references to the old path(s) found in Rakefile/Makefile/.github/workflows/*.yml."
    return
  end

  puts "\nThese files still reference the old path(s) — update them by hand (adopt this " \
       "template's ig:generate[slug]/ig:download[slug] tasks, or just repoint the old " \
       'hard-coded paths):'
  stale_hits.each { |hit| puts "  - #{hit}" }
end

options = parse_options(ARGV)
validate_files_exist(options)
validate_slug_matches_title(options)
move_configs(options)
report_stale_references(options)
