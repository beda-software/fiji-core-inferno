require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class MedicationDispenseReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct MedicationDispense resource from MedicationDispense read interaction'
      description 'A server SHALL support the MedicationDispense read interaction.'

      
      input :medication_dispense_ids,
            title: 'MedicationDispense IDs',
            description: 'Comma separated list of medication dispense IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiMedicationDispenseExample',
            optional: true
      

      id :fiji_core_v091_ci_build_medication_dispense_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'MedicationDispense'
      end

      def scratch_resources
        scratch[:medication_dispense_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'MedicationDispense'))
      end
    end
  end
end
