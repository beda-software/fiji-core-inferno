# frozen_string_literal: true

require_relative 'lib/fiji_core_test_kit/version'

Gem::Specification.new do |spec|
  spec.name          = 'fiji_core_test_kit'
  spec.version       = FijiCoreTestKit::VERSION
  spec.authors       = ['Pavel Rozhkov', 'Ilya Beda']
  spec.email         = ['pavel.r@beda.software', 'ilya@beda.software']
  spec.summary       = 'Inferno test kit for the Fiji Core FHIR Implementation Guide'
  spec.description   = 'Inferno tests that check a FHIR server against the profiles of the ' \
                       'Fiji Core FHIR Implementation Guide (fj.gov.health.fhir.core)'
  spec.homepage      = 'https://github.com/beda-software/fiji-core-inferno'
  spec.license       = 'Apache-2.0'
  spec.add_dependency 'inferno_core', '>= 1.4.4'
  # Not on RubyGems; the Gemfile pulls it from GitHub. The generated suite requires it at runtime.
  spec.add_dependency 'inferno_suite_generator', '>= 0.1.0'
  spec.add_development_dependency 'database_cleaner-sequel', '~> 1.8'
  spec.add_development_dependency 'factory_bot', '~> 6.1'
  spec.add_development_dependency 'rspec', '~> 3.10'
  spec.add_development_dependency 'webmock', '~> 3.11'
  spec.required_ruby_version = Gem::Requirement.new('>= 3.3.12')
  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['bug_tracker_uri'] = "#{spec.homepage}/issues"
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.files = [
    Dir['lib/**/*.rb'],
    Dir['lib/**/*.json'],
    Dir['lib/**/*.tgz'],
    Dir['lib/**/*.yml'],
    'LICENSE'
  ].flatten

  spec.require_paths = ['lib']
end
