require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class DeviceReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Device resource from Device read interaction'
      description 'A server SHALL support the Device read interaction.'

      
      input :device_ids,
            title: 'Device IDs',
            description: 'Comma separated list of device IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiDeviceExamplePulseOximeter, FijiDeviceExampleScale, FijiDeviceExampleStadiometer',
            optional: true
      

      id :fiji_core_v091_ci_build_device_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Device'
      end

      def scratch_resources
        scratch[:device_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Device'))
      end
    end
  end
end
