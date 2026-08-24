require 'minitest/autorun'
require_relative '../lib/trace_validation'

class TraceValidationTest < Minitest::Test
  ROOT = File.expand_path('fixtures/trace-validation', __dir__)
  CORE = File.expand_path('../.harness/core', __dir__)
  EXPECTED = {
    'duplicate-artifact-id' => 'ARTIFACT_ID_DUPLICATE',
    'missing-target' => 'TRACE_TARGET_NOT_FOUND',
    'unknown-relation' => 'TRACE_RELATION_UNKNOWN',
    'invalid-source-type' => 'TRACE_SOURCE_TYPE_NOT_ALLOWED',
    'invalid-target-type' => 'TRACE_TARGET_TYPE_NOT_ALLOWED',
    'duplicate-edge' => 'TRACE_RELATION_DUPLICATE',
    'feature-missing-target' => 'TRACE_TARGET_NOT_FOUND'
  }

  %w[complete-chain multiple-children supersedes-business-rule feature-defined-by].each do |name|
    define_method("test_#{name}") { assert_empty validator.validate(File.join(ROOT, 'valid', name)) }
  end

  EXPECTED.each do |name, code|
    define_method("test_#{name}") { assert_includes validator.validate(File.join(ROOT, 'invalid', name)).map(&:code), code }
  end

  def validator
    TraceValidation::Validator.new(CORE)
  end
end
