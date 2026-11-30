require 'base64'
require 'inferno/dsl/oauth_credentials'
require 'inferno_suite_generator/core/group_metadata'
require 'inferno_suite_generator/utils/helpers'
require 'inferno_suite_generator/utils/fhirpath_lab_message_linker'
require 'inferno_suite_generator/utils/session_resource_endpoint'
require 'inferno_suite_generator/utils/validation_message_overrides'
require_relative '../../version'



require_relative 'patient_group'
require_relative 'fiji_facility_group'
require_relative 'fiji_administrative_zone_group'
require_relative 'practitioner_group'
require_relative 'practitioner_role_group'
require_relative 'location_group'
require_relative 'related_person_group'
require_relative 'allergy_intolerance_group'
require_relative 'condition_group'
require_relative 'encounter_group'
require_relative 'immunization_group'
require_relative 'procedure_group'
require_relative 'fiji_diagnostic_observation_group'
require_relative 'fiji_pathology_observation_group'
require_relative 'fiji_vital_blood_pressure_group'
require_relative 'fiji_vital_bmi_group'
require_relative 'fiji_vital_body_temperature_group'
require_relative 'fiji_vital_head_circumference_group'
require_relative 'fiji_vital_heart_rate_group'
require_relative 'fiji_vital_height_group'
require_relative 'fiji_vital_oxygen_saturation_group'
require_relative 'fiji_vital_respiratory_rate_group'
require_relative 'fiji_vital_weight_group'
require_relative 'service_request_group'
require_relative 'specimen_group'
require_relative 'medication_request_group'
require_relative 'medication_dispense_group'
require_relative 'device_group'

module FijiCoreTestKit
  module FijiCoreV091_CI_BUILD
    class FijiCoreTestSuite < Inferno::TestSuite
      title 'Fiji Core v0.9.1-ci-build'
      description %(
        The Fiji Core Test Kit tests systems for their conformance to the [Fiji Core](https://core.fhir.health.gov.fj/index.html).

        HL7® FHIR® resources are validated with the Java validator using
        https://tx.fhir.org/r4 as the terminology server.

        The test suite is generated using the [InfernoSuiteGenerator](https://github.com/hl7au/inferno_suite_generator) gem version 0.1.0.
      )
      version VERSION

      # `id` MUST be declared before `fhir_resource_validator`. The validator captures the
      # suite id eagerly as its `test_suite_id`, and Inferno keys validator sessions on it.
      # If `id` comes after, the capture falls back to the base-class name
      # "Inferno::Entities::TestSuite", which every affected suite then shares as a single
      # validator session, collapsing separate IG versions onto one validator engine and
      # causing intermittent "Unable to resolve profile ...|<version>" errors.
      id :fiji_core_v091_ci_build

      VERSION_SPECIFIC_MESSAGE_FILTERS = [].freeze

      VALIDATION_MESSAGE_OVERRIDES = [].freeze

      
      FHIRPATHLAB_URL = 'https://fhirpath-lab.com/FhirPath'

      session_resource_handler = InfernoSuiteGenerator::FhirpathLabCors.new(
        InfernoSuiteGenerator::FetchResourceEndpoint, lab_url: FHIRPATHLAB_URL
      )
      suite_endpoint :get, '/resources/:session_id/:resource_type/:resource_id', session_resource_handler
      suite_endpoint :options, '/resources/:session_id/:resource_type/:resource_id', session_resource_handler
      

      def self.metadata
        @metadata ||= YAML.load_file(File.join(__dir__, 'metadata.yml'), aliases: true)[:groups].map do |raw_metadata|
            InfernoSuiteGenerator::Generator::GroupMetadata.new(raw_metadata)
          end
      end

      fhir_resource_validator do
        extend InfernoSuiteGenerator::ValidationMessageOverrides
        message_overrides VALIDATION_MESSAGE_OVERRIDES

        igs '/home/igs/fiji_core_test_kit/igs/0.9.1-ci-build.tgz'
        message_filters = [
                            "The value provided ('xml') was not found in the value set 'MimeType'",
                            "The value provided ('json') was not found in the value set 'MimeType'",
                            "The value provided ('ttl') was not found in the value set 'MimeType'"
                          ] + VERSION_SPECIFIC_MESSAGE_FILTERS

        cli_context do
          txServer ENV.fetch('TX_SERVER_URL', 'https://tx.fhir.org/r4')
          snomedCT ENV.fetch('SNOMED_EDITION', 'au')
          disableDefaultResourceFetcher false
        end

        exclude_message do |message|
          Helpers.is_message_exist_in_list(message_filters, message.message)
        end

        perform_additional_validation do |resource, profile_url|
          ProvenanceValidator.validate(resource) if resource.instance_of?(FHIR::Provenance)
        end
      end

      links [
        {
          label: 'Report Issue',
          url: 'https://github.com/beda-software/fiji-core-inferno/issues'
        },
        {
          label: 'Source Code',
          url: 'https://github.com/beda-software/fiji-core-inferno'
        },
        {
          label: 'Implementation Guide',
          url: 'https://core.fhir.health.gov.fj/index.html'
        }
      ]

      input :url,
        title: 'FHIR Endpoint',
        description: 'URL of the FHIR endpoint',
        default: ''
      input :smart_credentials,
        title: 'OAuth Credentials',
        type: :oauth_credentials,
        optional: true
      input :header_name,
            title: 'Header name',
            optional: true
      input :header_value,
            title: 'Header value',
            optional: true
      

      fhir_client do
        url :url
        oauth_credentials :smart_credentials
        headers Helpers.get_http_header(header_name, header_value)
      end

      group do
        title 'Fiji Core FHIR API'
        id :fiji_core_v091_ci_build_fhir_api
      
      
        group from: :fiji_core_v091_ci_build_patient
      
        group from: :fiji_core_v091_ci_build_fiji_facility
      
        group from: :fiji_core_v091_ci_build_fiji_administrative_zone
      
        group from: :fiji_core_v091_ci_build_practitioner
      
        group from: :fiji_core_v091_ci_build_practitioner_role
      
        group from: :fiji_core_v091_ci_build_location
      
        group from: :fiji_core_v091_ci_build_related_person
      
        group from: :fiji_core_v091_ci_build_allergy_intolerance
      
        group from: :fiji_core_v091_ci_build_condition
      
        group from: :fiji_core_v091_ci_build_encounter
      
        group from: :fiji_core_v091_ci_build_immunization
      
        group from: :fiji_core_v091_ci_build_procedure
      
        group from: :fiji_core_v091_ci_build_fiji_diagnostic_observation
      
        group from: :fiji_core_v091_ci_build_fiji_pathology_observation
      
        group from: :fiji_core_v091_ci_build_fiji_vital_blood_pressure
      
        group from: :fiji_core_v091_ci_build_fiji_vital_bmi
      
        group from: :fiji_core_v091_ci_build_fiji_vital_body_temperature
      
        group from: :fiji_core_v091_ci_build_fiji_vital_head_circumference
      
        group from: :fiji_core_v091_ci_build_fiji_vital_heart_rate
      
        group from: :fiji_core_v091_ci_build_fiji_vital_height
      
        group from: :fiji_core_v091_ci_build_fiji_vital_oxygen_saturation
      
        group from: :fiji_core_v091_ci_build_fiji_vital_respiratory_rate
      
        group from: :fiji_core_v091_ci_build_fiji_vital_weight
      
        group from: :fiji_core_v091_ci_build_service_request
      
        group from: :fiji_core_v091_ci_build_specimen
      
        group from: :fiji_core_v091_ci_build_medication_request
      
        group from: :fiji_core_v091_ci_build_medication_dispense
      
        group from: :fiji_core_v091_ci_build_device
      
      
      end
    end
  end
end
