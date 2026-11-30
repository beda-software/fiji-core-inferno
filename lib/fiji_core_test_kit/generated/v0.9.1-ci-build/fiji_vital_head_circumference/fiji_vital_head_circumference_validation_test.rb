require 'inferno_suite_generator/test_modules/validation_test'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class FijiVitalHeadCircumferenceValidationTest < Inferno::Test
      include InfernoSuiteGenerator::ValidationTest

      id :fiji_core_v091_ci_build_fiji_vital_head_circumference_validation_test
      title 'Observation resources returned during previous tests conform to the Head circumference Vitals - Fiji'
      description %(
This test verifies resources returned from the first search conform to
the [Head circumference Vitals - Fiji](https://core.fhir.health.gov.fj/StructureDefinition/fiji-vital-head-circumference).
If at least one resource from the first search is invalid, the test will fail.

It verifies the presence of mandatory elements and that elements with
required bindings contain appropriate values. CodeableConcept element
bindings will fail if none of their codings have a code/system belonging
to the bound ValueSet. Quantity, Coding, and code element bindings will
fail if their code/system are not found in the valueset.

      )
      output :dar_code_found, :dar_extension_found

      def resource_type
        'Observation'
      end

      def scratch_resources
        scratch[:fiji_vital_head_circumference_resources] ||= {}
      end

      def filter_set
        
        []
        
      end

      run do
        perform_validation_test(scratch_resources[:all] || [],
                                'https://core.fhir.health.gov.fj/StructureDefinition/fiji-vital-head-circumference',
                                '0.9.1',
                                skip_if_empty: true)
      end
    end
  end
end
