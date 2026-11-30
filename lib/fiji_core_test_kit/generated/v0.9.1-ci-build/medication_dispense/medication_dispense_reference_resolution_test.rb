require 'inferno_suite_generator/test_modules/reference_resolution_test'
require 'inferno_suite_generator/core/group_metadata'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class MedicationDispenseReferenceResolutionTest < Inferno::Test
      include InfernoSuiteGenerator::ReferenceResolutionTest

      title 'MustSupport references within MedicationDispense resources are valid'
      description %(
        This test will attempt to read external references provided within elements
        marked as 'MustSupport', if any are available.

        It verifies that at least one external reference for each MustSupport Reference element
        can be accessed by the test client, and conforms to corresponding Fiji Core profile.

        Elements which may provide external references include:

        * MedicationDispense.authorizingPrescription
        * MedicationDispense.context
        * MedicationDispense.medication[x]
        * MedicationDispense.performer.actor
        * MedicationDispense.subject
      )

      id :fiji_core_v091_ci_build_medication_dispense_reference_resolution_test

      def resource_type
        'MedicationDispense'
      end

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'metadata.yml'), aliases: true))
      end

      def scratch_resources
        scratch[:medication_dispense_resources] ||= {}
      end

      run do
        perform_reference_resolution_test(
          scratch_resources[:all],
          {},
          ['AllergyIntolerance', 'Condition', 'Device', 'Encounter', 'Immunization', 'Location', 'MedicationDispense', 'MedicationRequest', 'Observation', 'Organization', 'Patient', 'Practitioner', 'PractitionerRole', 'Procedure', 'RelatedPerson', 'ServiceRequest', 'Specimen']
        )
      end
    end
  end
end
