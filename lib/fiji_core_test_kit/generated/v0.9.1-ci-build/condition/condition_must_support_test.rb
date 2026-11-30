require 'inferno_suite_generator/test_modules/must_support_test'
require 'inferno_suite_generator/core/group_metadata'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class ConditionMustSupportTest < Inferno::Test
      include InfernoSuiteGenerator::MustSupportTest

      title 'All must support elements are provided in the Condition resources returned'
      description %(
        Fiji Core Responders SHALL be capable of populating all data elements as
        part of the query results as specified by the Fiji Core Server Capability
        Statement. This test will look through the Condition resources
        found previously for the following must support elements:

        * Condition.abatement[x]
        * Condition.category
        * Condition.clinicalStatus
        * Condition.note
        * Condition.onset[x]:onsetDateTime
        * Condition.severity
        * Condition.verificationStatus
      )

      id :fiji_core_v091_ci_build_condition_must_support_test

      def resource_type
        'Condition'
      end

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'metadata.yml'), aliases: true))
      end

      def scratch_resources
        scratch[:condition_resources] ||= {}
      end

      run do
        perform_must_support_test(all_scratch_resources)
      end
    end
  end
end
