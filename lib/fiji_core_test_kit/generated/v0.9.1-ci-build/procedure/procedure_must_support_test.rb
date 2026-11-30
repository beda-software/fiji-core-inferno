require 'inferno_suite_generator/test_modules/must_support_test'
require 'inferno_suite_generator/core/group_metadata'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class ProcedureMustSupportTest < Inferno::Test
      include InfernoSuiteGenerator::MustSupportTest

      title 'All must support elements are provided in the Procedure resources returned'
      description %(
        Fiji Core Responders SHALL be capable of populating all data elements as
        part of the query results as specified by the Fiji Core Server Capability
        Statement. This test will look through the Procedure resources
        found previously for the following must support elements:

        * Procedure.basedOn
        * Procedure.bodySite
        * Procedure.category
        * Procedure.code
        * Procedure.complication
        * Procedure.note
        * Procedure.outcome
        * Procedure.performed[x]
        * Procedure.performer
        * Procedure.reasonCode
        * Procedure.status
        * Procedure.subject
      )

      id :fiji_core_v091_ci_build_procedure_must_support_test

      def resource_type
        'Procedure'
      end

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'metadata.yml'), aliases: true))
      end

      def scratch_resources
        scratch[:procedure_resources] ||= {}
      end

      run do
        perform_must_support_test(all_scratch_resources)
      end
    end
  end
end
