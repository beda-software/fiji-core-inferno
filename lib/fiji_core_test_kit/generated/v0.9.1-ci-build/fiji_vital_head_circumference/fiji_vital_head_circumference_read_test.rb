require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class FijiVitalHeadCircumferenceReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Observation resource from Observation read interaction'
      description 'A server SHALL support the Observation read interaction.'

      
      input :observation_ids,
            title: 'Observation IDs',
            description: 'Comma separated list of observation IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiDiagnosticObservationChestXrayReport, FijiDiagnosticObservationPleuralEffusion, FijiDiagnosticObservationPulmonaryConsolidation, ExampleArterialPO2, ExampleHDLCholesterol, ExampleLDLCholesterol, ExampleLipidPanel, ExampleTotalCholesterol, ExampleTriglycerides, ExampleBloodPressure, Example-BMI, FijiBodyTemperatureExample, FijiHeadCircumferenceExample, HeartRateExample, Example-BodyHeight, OxygenSaturationExample, RespiratoryRateExample, Example-BodyWeight',
            optional: true
      

      id :fiji_core_v091_ci_build_fiji_vital_head_circumference_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Observation'
      end

      def scratch_resources
        scratch[:fiji_vital_head_circumference_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Observation'))
      end
    end
  end
end
