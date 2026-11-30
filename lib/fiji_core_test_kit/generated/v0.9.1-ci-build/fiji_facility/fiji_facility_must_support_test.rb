require 'inferno_suite_generator/test_modules/must_support_test'
require 'inferno_suite_generator/core/group_metadata'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class FijiFacilityMustSupportTest < Inferno::Test
      include InfernoSuiteGenerator::MustSupportTest

      title 'All must support elements are provided in the Organization resources returned'
      description %(
        Fiji Core Responders SHALL be capable of populating all data elements as
        part of the query results as specified by the Fiji Core Server Capability
        Statement. This test will look through the Organization resources
        found previously for the following must support elements:

        * Organization.active
        * Organization.address
        * Organization.identifier
        * Organization.identifier:nationalOrganizationId
        * Organization.name
        * Organization.partOf
        * Organization.telecom
        * Organization.type
      )

      id :fiji_core_v091_ci_build_fiji_facility_must_support_test

      def resource_type
        'Organization'
      end

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'metadata.yml'), aliases: true))
      end

      def scratch_resources
        scratch[:fiji_facility_resources] ||= {}
      end

      run do
        perform_must_support_test(all_scratch_resources)
      end
    end
  end
end
