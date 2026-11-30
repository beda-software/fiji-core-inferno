require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class ServiceRequestReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct ServiceRequest resource from ServiceRequest read interaction'
      description 'A server SHALL support the ServiceRequest read interaction.'

      
      input :service_request_ids,
            title: 'ServiceRequest IDs',
            description: 'Comma separated list of service request IDs that in sum contain all MUST SUPPORT elements',
            default: 'sr-ct-head-001',
            optional: true
      

      id :fiji_core_v091_ci_build_service_request_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'ServiceRequest'
      end

      def scratch_resources
        scratch[:service_request_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'ServiceRequest'))
      end
    end
  end
end
