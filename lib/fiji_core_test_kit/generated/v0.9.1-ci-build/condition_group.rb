require 'inferno_suite_generator/core/ig_demodata'
require 'inferno_suite_generator/core/group_metadata'
require_relative 'condition/condition_read_test'
require_relative 'condition/condition_validation_test'
require_relative 'condition/condition_must_support_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class ConditionGroup < Inferno::TestGroup
      title 'Fiji Condition Tests'
      short_description 'Verify support for the server capabilities required by the Fiji Condition.'
      description %(
  # Background

The Fiji Core Fiji Condition sequence verifies that the system under test is
able to provide correct responses for Condition queries. These queries
must contain resources conforming to the Fiji Condition as
specified in the Fiji Core v0.9.1-ci-build Implementation Guide.

# Testing Methodology


## Must Support
Each profile contains elements marked as "must support". This test
sequence expects to see each of these elements at least once. If at
least one cannot be found, the test will fail. The test will look
through the Condition resources found in the first test for these
elements.

## Profile Validation
Each resource returned from the first search is expected to conform to
the [Fiji Condition](https://core.fhir.health.gov.fj/StructureDefinition/fiji-condition). Each element is checked against
teminology binding and cardinality requirements.

Elements with a required binding are validated against their bound
ValueSet. If the code/system in the element is not part of the ValueSet,
then the test will fail.

## Reference Validation
At least one instance of each external reference in elements marked as
"must support" within the resources provided by the system must resolve.
The test will attempt to read each reference found and will fail if no
read succeeds.

      )

      id :fiji_core_v091_ci_build_condition
      run_as_group

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'condition', 'metadata.yml'), aliases: true))
      end
  
      test from: :fiji_core_v091_ci_build_condition_read_test
      test from: :fiji_core_v091_ci_build_condition_validation_test
      test from: :fiji_core_v091_ci_build_condition_must_support_test
    end
  end
end
