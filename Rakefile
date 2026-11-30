# frozen_string_literal: true

# Optional dev-only debugging aids — only present via transitive deps, so don't hard-fail
# rake (db:migrate, ig:generate, …) in CI/production if they're missing.
begin
  require 'pry'
  require 'pry-byebug'
rescue LoadError # rubocop:disable Lint/SuppressedException
end

begin
  require 'rspec/core/rake_task'
  RSpec::Core::RakeTask.new(:spec)
  task default: :spec
rescue LoadError # rubocop:disable Lint/SuppressedException
end

namespace :db do
  desc 'Apply changes to the database'
  task :migrate do
    require 'inferno/config/application'
    require 'inferno/utils/migration'
    Inferno::Utils::Migration.new.run
  end
end

DEFAULT_IG_REGISTRIES = [
  'https://packages.fhir.org',
  'https://packages.simplifier.net'
].freeze

def ig_dirs(slug)
  pattern = slug.to_s.empty? ? 'configs/*' : "configs/#{slug}"
  dirs = Dir.glob(pattern).select { |path| File.directory?(path) }.sort

  return dirs unless dirs.empty?

  puts(if slug.to_s.empty?
         'No IGs configured yet — add one under configs/<slug>/config.json.'
       else
         "No configs/#{slug}/ directory found."
       end)
  []
end

def ig_config_files(dir)
  base = File.join(dir, 'config.json')
  abort "#{dir} has no config.json (base config)" unless File.exist?(base)

  overrides = Dir.glob(File.join(dir, 'config*.json')).reject { |path| path == base }.sort
  [base, overrides]
end

def ig_module_directory(config)
  title = config.dig('suite', 'title')
  abort 'suite.title is not set' if title.to_s.empty?

  "#{title.downcase.tr(' ', '_')}_test_kit"
end

def ensure_suite_main_file(module_directory)
  path = "lib/#{module_directory}.rb"
  return if File.exist?(path)

  File.write(path, "# frozen_string_literal: true\n")
  puts "Created #{path}"
end

def ensure_trailing_newline(module_directory)
  path = "lib/#{module_directory}.rb"
  content = File.read(path)
  File.write(path, "#{content}\n") unless content.end_with?("\n")
end

namespace :ig do
  desc 'Generate one IG (rake ig:generate[au_core]) or all configured IGs (no arg)'
  task :generate, [:slug] do |_, args|
    require 'inferno_suite_generator'

    ig_dirs(args[:slug]).each do |dir|
      base, overrides = ig_config_files(dir)
      module_directory = ig_module_directory(JSON.parse(File.read(base)))
      ensure_suite_main_file(module_directory)

      config_sets = overrides.empty? ? [[base]] : overrides.map { |override| [base, override] }
      config_sets.each { |config_paths| InfernoSuiteGenerator::Generator.generate(config_paths) }
      ensure_trailing_newline(module_directory)
    end
  end

  desc 'Download the latest non-ignored version for one IG (rake ig:download[au_ps]) or all configured IGs (no arg)'
  task :download, [:slug] do |_, args|
    require 'fhir_packages_manager'
    require 'json'
    require 'fileutils'

    ig_dirs(args[:slug]).each { |dir| download_ig(File.join(dir, 'config.json')) }
  end
end

# A registry's own "latest" dist-tag already favors real releases over ballots/previews/drafts,
# so it's used as-is unless it's specifically on the ignore list, in which case the highest
# non-ignored stable (non-prerelease) version is used instead.
def resolve_ig_target_version(manager, package_name, ignore_list)
  _registry, dist_tag_version = manager.find_registry(package_name)
  return unless dist_tag_version
  return dist_tag_version unless ignore_list&.ignored?(package_name, dist_tag_version)

  versions = manager.list_versions(package_name).values.flatten.uniq
  stable = versions.reject { |version| version.include?('-') }
  (stable.empty? ? versions : stable).max_by { |version| Gem::Version.new(version) }
end

def build_ig_manager(config, module_directory)
  registries = config.dig('ig', 'registries') || DEFAULT_IG_REGISTRIES
  ignore_file = 'fhir_packages_ignore.yml'
  ignore_list = FhirPackagesManager::IgnoreList.load(ignore_file) if File.exist?(ignore_file)
  igs_dir = File.dirname(config.dig('ig', 'package_archive_path') || "lib/#{module_directory}/igs/placeholder.tgz")

  manager = FhirPackagesManager::Manager.new(registries:, destination: igs_dir, ignore_list:)
  [manager, registries, ignore_file]
end

def report_ig_fetch_result(result, ctx)
  package_name, target_version, ignore_file = ctx.values_at(:package_name, :target_version, :ignore_file)

  case result.status
  when :downloaded
    update_ig_config(ctx[:config_path], ctx[:config], ctx[:module_directory], target_version, result.path)
  when :ignored then abort "#{package_name}@#{target_version} is on the ignore list (#{ignore_file})"
  when :not_found then abort "#{package_name}@#{target_version} not found in any registry"
  when :error then abort "Error downloading #{package_name}@#{target_version}: #{result.error}"
  end
end

def download_ig(config_path)
  config = JSON.parse(File.read(config_path))
  package_name = config.dig('ig', 'id')
  abort "#{config_path}: ig.id is not set" if package_name.to_s.empty?

  module_directory = ig_module_directory(config)
  manager, registries, ignore_file = build_ig_manager(config, module_directory)
  target_version = resolve_ig_target_version(manager, package_name, manager.ignore_list)
  abort "No non-ignored versions of #{package_name} found on #{registries.join(', ')}" unless target_version

  result = manager.fetch("#{package_name}@#{target_version}")
  ctx = { config_path:, config:, module_directory:, package_name:, target_version:, ignore_file: }
  report_ig_fetch_result(result, ctx)
end

def update_ig_config(config_path, config, module_directory, target_version, downloaded_path)
  final_path = File.join(File.dirname(downloaded_path), "#{target_version}.tgz")
  FileUtils.mv(downloaded_path, final_path, force: true) unless downloaded_path == final_path
  puts "Downloaded #{config.dig('ig', 'id')}@#{target_version} -> #{final_path}"

  config['ig']['version'] = target_version
  config['ig']['package_archive_path'] = final_path
  config['suite']['rewrite_igs'] = "/home/igs/#{module_directory}/igs/#{target_version}.tgz" if config['suite']
  File.write(config_path, "#{JSON.pretty_generate(config)}\n")
  puts "Updated #{config_path} (ig.version, ig.package_archive_path, suite.rewrite_igs)"
end
