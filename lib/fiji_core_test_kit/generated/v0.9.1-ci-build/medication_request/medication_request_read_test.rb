require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class MedicationRequestReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct MedicationRequest resource from MedicationRequest read interaction'
      description 'A server SHALL support the MedicationRequest read interaction.'

      
      input :medication_request_ids,
            title: 'MedicationRequest IDs',
            description: 'Comma separated list of medication request IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiMedicationRequestExample',
            optional: true
      

      id :fiji_core_v091_ci_build_medication_request_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'MedicationRequest'
      end

      def scratch_resources
        scratch[:medication_request_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'MedicationRequest'))
      end
    end
  end
end
