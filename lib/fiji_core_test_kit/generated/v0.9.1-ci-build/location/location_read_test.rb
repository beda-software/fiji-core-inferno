require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class LocationReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Location resource from Location read interaction'
      description 'A server SHALL support the Location read interaction.'

      
      input :location_ids,
            title: 'Location IDs',
            description: 'Comma separated list of location IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiLocationExample',
            optional: true
      

      id :fiji_core_v091_ci_build_location_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Location'
      end

      def scratch_resources
        scratch[:location_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Location'))
      end
    end
  end
end
