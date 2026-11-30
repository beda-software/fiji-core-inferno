require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class SpecimenReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Specimen resource from Specimen read interaction'
      description 'A server SHALL support the Specimen read interaction.'

      
      input :specimen_ids,
            title: 'Specimen IDs',
            description: 'Comma separated list of specimen IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiSpecimenExample',
            optional: true
      

      id :fiji_core_v091_ci_build_specimen_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Specimen'
      end

      def scratch_resources
        scratch[:specimen_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Specimen'))
      end
    end
  end
end
