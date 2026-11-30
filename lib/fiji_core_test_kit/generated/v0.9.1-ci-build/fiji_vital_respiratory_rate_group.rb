require 'inferno_suite_generator/core/ig_demodata'
require 'inferno_suite_generator/core/group_metadata'
require_relative 'fiji_vital_respiratory_rate/fiji_vital_respiratory_rate_read_test'
require_relative 'fiji_vital_respiratory_rate/fiji_vital_respiratory_rate_validation_test'
require_relative 'fiji_vital_respiratory_rate/fiji_vital_respiratory_rate_must_support_test'
require_relative 'fiji_vital_respiratory_rate/fiji_vital_respiratory_rate_reference_resolution_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class FijiVitalRespiratoryRateGroup < Inferno::TestGroup
      title 'Observation Respiratory Rate Vitals - Fiji Tests'
      short_description 'Verify support for the server capabilities required by the Respiratory Rate Vitals - Fiji.'
      description %(
  # Background

The Fiji Core Observation Respiratory Rate Vitals - Fiji sequence verifies that the system under test is
able to provide correct responses for Observation queries. These queries
must contain resources conforming to the Respiratory Rate Vitals - Fiji as
specified in the Fiji Core v0.9.1-ci-build Implementation Guide.

# Testing Methodology


## Must Support
Each profile contains elements marked as "must support". This test
sequence expects to see each of these elements at least once. If at
least one cannot be found, the test will fail. The test will look
through the Observation resources found in the first test for these
elements.

## Profile Validation
Each resource returned from the first search is expected to conform to
the [Respiratory Rate Vitals - Fiji](https://core.fhir.health.gov.fj/StructureDefinition/fiji-vital-respiratory-rate). Each element is checked against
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

      id :fiji_core_v091_ci_build_fiji_vital_respiratory_rate
      run_as_group

      def self.metadata
        @metadata ||= InfernoSuiteGenerator::Generator::GroupMetadata.new(YAML.load_file(File.join(__dir__, 'fiji_vital_respiratory_rate', 'metadata.yml'), aliases: true))
      end
  
      test from: :fiji_core_v091_ci_build_fiji_vital_respiratory_rate_read_test
      test from: :fiji_core_v091_ci_build_fiji_vital_respiratory_rate_validation_test
      test from: :fiji_core_v091_ci_build_fiji_vital_respiratory_rate_must_support_test
      test from: :fiji_core_v091_ci_build_fiji_vital_respiratory_rate_reference_resolution_test
    end
  end
end
