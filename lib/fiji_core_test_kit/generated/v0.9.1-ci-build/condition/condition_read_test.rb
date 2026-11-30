require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class ConditionReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Condition resource from Condition read interaction'
      description 'A server SHALL support the Condition read interaction.'

      
      input :condition_ids,
            title: 'Condition IDs',
            description: 'Comma separated list of condition IDs that in sum contain all MUST SUPPORT elements',
            default: 'condition-example-diabetes2',
            optional: true
      

      id :fiji_core_v091_ci_build_condition_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Condition'
      end

      def scratch_resources
        scratch[:condition_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Condition'))
      end
    end
  end
end
