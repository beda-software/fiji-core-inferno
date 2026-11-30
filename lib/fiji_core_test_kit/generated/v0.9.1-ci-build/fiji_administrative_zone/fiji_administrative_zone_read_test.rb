require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class FijiAdministrativeZoneReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct Organization resource from Organization read interaction'
      description 'A server SHALL support the Organization read interaction.'

      
      input :organization_ids,
            title: 'Organization IDs',
            description: 'Comma separated list of organization IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiClinicExample, FijiHospitalExample, FijiDivisionExample, FijiDivisionExampleCentral, FijiSubdivisionExample, FijiSubdivisionExampleNamosi, FijiMedicalAreaExample, FijiNursingZoneExample',
            optional: true
      

      id :fiji_core_v091_ci_build_fiji_administrative_zone_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'Organization'
      end

      def scratch_resources
        scratch[:fiji_administrative_zone_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'Organization'))
      end
    end
  end
end
