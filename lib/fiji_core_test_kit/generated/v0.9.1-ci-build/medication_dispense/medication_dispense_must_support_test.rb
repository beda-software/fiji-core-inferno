require 'inferno_suite_generator/test_modules/must_support_test'
require 'inferno_suite_generator/core/group_metadata'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class MedicationDispenseMustSupportTest < Inferno::Test
      include InfernoSuiteGenerator::MustSupportTest

      title 'All must support elements are provided in the MedicationDispense resources returned'
      description %(
        Fiji Core Responders SHALL be capable of populating all data elements as
        part of the query results as specified by the Fiji Core Server Capability
        Statement. This test will look through the MedicationDispense resources
        found previously for the following must support elements:

        * MedicationDispense.authorizingPrescription
        * MedicationDispense.context
        * MedicationDispense.daysSupply
        * MedicationDispense.dosageInstruction
        * MedicationDispense.dosageInstruction.text
        * MedicationDispense.identifier
        * MedicationDispense.identifier.system
        * MedicationDispense.identifier.use
        * MedicationDispense.identifier.value
        * MedicationDispense.identifier:mSupplyDispenseId
        * MedicationDispense.medication[x]
        * MedicationDispense.medication[x]:medicationCodeableConcept
        * MedicationDispense.medication[x]:medicationReference
        * MedicationDispense.performer
        * MedicationDispense.performer.actor
        * MedicationDispense.quantity
        * MedicationDispense.status
        * MedicationDispense.subject
        * MedicationDispense.whenHandedOver
        * MedicationDispense.whenPrepared
      )

      id :fiji_core_v091_ci_build_medication_dispense_must_support_test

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
        perform_must_support_test(all_scratch_resources)
      end
    end
  end
end
