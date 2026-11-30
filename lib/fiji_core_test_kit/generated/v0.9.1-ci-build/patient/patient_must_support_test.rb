require 'inferno_suite_generator/test_modules/must_support_test'
require 'inferno_suite_generator/core/group_metadata'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class PatientMustSupportTest < Inferno::Test
      include InfernoSuiteGenerator::MustSupportTest

      title 'All must support elements are provided in the Patient resources returned'
      description %(
        Fiji Core Responders SHALL be capable of populating all data elements as
        part of the query results as specified by the Fiji Core Server Capability
        Statement. This test will look through the Patient resources
        found previously for the following must support elements:

        * Patient.birthDate
        * Patient.birthDate.extension:birthDateVerified
        * Patient.gender
        * Patient.identifier.system
        * Patient.identifier.value
        * Patient.identifier:nationalHealthNumber
      )

      id :fiji_core_v091_ci_build_patient_must_support_test

      def resource_type
        'Patient'
      end

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'metadata.yml'), aliases: true))
      end

      def scratch_resources
        scratch[:patient_resources] ||= {}
      end

      run do
        perform_must_support_test(all_scratch_resources)
      end
    end
  end
end
