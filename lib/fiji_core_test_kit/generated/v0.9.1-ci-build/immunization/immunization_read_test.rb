require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class ImmunizationReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Immunization resource from Immunization read interaction'
      description 'A server SHALL support the Immunization read interaction.'

      
      input :immunization_ids,
            title: 'Immunization IDs',
            description: 'Comma separated list of immunization IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiImmunizationReactionExample, FijiTdapImmunizationExample',
            optional: true
      

      id :fiji_core_v091_ci_build_immunization_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Immunization'
      end

      def scratch_resources
        scratch[:immunization_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Immunization'))
      end
    end
  end
end
