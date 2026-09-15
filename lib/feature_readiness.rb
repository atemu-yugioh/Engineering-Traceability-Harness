require_relative 'trace_validation'

module FeatureReadiness
  Result = Struct.new(:feature, :state, :diagnostics)

  class Evaluator
    def evaluate(feature_id, artifacts:, diagnostics:)
      feature = artifacts.find { |artifact| artifact['id'] == feature_id && artifact['type'] == 'feature' }
      return Result.new(nil, 'NOT_READY', [diagnostic('FEATURE_READINESS_FEATURE_NOT_FOUND', feature_id, "Feature #{feature_id} was not found")]) unless feature

      referenced_rules = feature['business_rules'].is_a?(Array) ? feature['business_rules'] : []
      result_diagnostics = relevant_validation_diagnostics(feature, referenced_rules, artifacts, diagnostics)
      result_diagnostics << diagnostic('FEATURE_READINESS_BUSINESS_RULES_MISSING', feature['__path'], "Feature #{feature_id} must reference at least one BusinessRule") if feature_schema_valid?(feature, diagnostics) && referenced_rules.empty?

      referenced_rules.each do |rule_id|
        business_rule = artifacts.find { |artifact| artifact['id'] == rule_id && artifact['type'] == 'business-rule' }
        next unless business_rule

        if schema_invalid?(business_rule, diagnostics)
          next
        end

        result_diagnostics << diagnostic('FEATURE_READINESS_BUSINESS_RULE_NOT_APPROVED', business_rule['__path'], "BusinessRule #{rule_id} must have status approved") unless business_rule['status'] == 'approved'
        provenance = business_rule['provenance'].is_a?(Hash) ? business_rule['provenance'] : {}
        confirmed_by = provenance['confirmed_by']
        result_diagnostics << diagnostic('FEATURE_READINESS_BUSINESS_RULE_CONFIRMED_BY_MISSING', business_rule['__path'], "BusinessRule #{rule_id} must have a non-empty provenance.confirmed_by") unless confirmed_by.is_a?(Array) && !confirmed_by.empty?
        result_diagnostics << diagnostic('FEATURE_READINESS_BUSINESS_RULE_CONFIRMED_AT_MISSING', business_rule['__path'], "BusinessRule #{rule_id} must have provenance.confirmed_at") unless provenance.key?('confirmed_at')
      end

      Result.new(feature, result_diagnostics.empty? ? 'READY' : 'NOT_READY', result_diagnostics)
    end

    private

    def relevant_validation_diagnostics(feature, referenced_rules, artifacts, diagnostics)
      rule_paths = artifacts.select { |artifact| referenced_rules.include?(artifact['id']) && artifact['type'] == 'business-rule' }.map { |artifact| artifact['__path'] }
      diagnostics.select do |item|
        (item.code == 'SCHEMA_VALIDATION_FAILED' && ([feature['__path']] + rule_paths).include?(item.path)) ||
          (item.code.start_with?('TRACE_') && item.path == feature['__path'])
      end
    end

    def feature_schema_valid?(feature, diagnostics)
      !schema_invalid?(feature, diagnostics)
    end

    def schema_invalid?(artifact, diagnostics)
      diagnostics.any? { |item| item.code == 'SCHEMA_VALIDATION_FAILED' && item.path == artifact['__path'] }
    end

    def diagnostic(code, path, message)
      TraceValidation::Diagnostic.new(code, path, message)
    end
  end
end
