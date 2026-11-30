require 'inferno_suite_generator/test_modules/read_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class RelatedPersonReadTest < Inferno::Test
      include InfernoSuiteGenerator::ReadTest

      title '(SHALL) Server returns correct RelatedPerson resource from RelatedPerson read interaction'
      description 'A server SHALL support the RelatedPerson read interaction.'

      
      input :related_person_ids,
            title: 'RelatedPerson IDs',
            description: 'Comma separated list of related person IDs that in sum contain all MUST SUPPORT elements',
            default: 'FijiRelatedPersonExample',
            optional: true
      

      id :fiji_core_v091_ci_build_related_person_read_test

      def self.demodata
        @demodata ||= InfernoSuiteGenerator::Generator::IGDemodata.new(
          YAML.load_file(File.join(File.dirname(__dir__), 'demodata.yml'), aliases: true)
        )
      end

      def resource_type
        'RelatedPerson'
      end

      def scratch_resources
        scratch[:related_person_resources] ||= {}
      end

      run do
        perform_read_test(scratch.dig(:references, 'RelatedPerson'))
      end
    end
  end
end
