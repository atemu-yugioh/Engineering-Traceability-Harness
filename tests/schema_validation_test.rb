require 'minitest/autorun'
require_relative '../lib/schema_validation'

class SchemaValidationTest < Minitest::Test
  def test_resolves_relative_yaml_base_schema_reference
    core = File.expand_path('../.harness/core', __dir__)
    artifact = { 'id' => 'UC-AUTH-001', 'type' => 'use-case', 'title' => 'Sign in', 'status' => 'draft', 'actor' => 'user', 'goal' => 'Sign in', 'trigger' => 'Submit', 'main_flow' => [{ 'id' => 'S1', 'actor' => 'user', 'action' => 'Submit' }], '__path' => 'fixture.md#1' }
    assert_empty SchemaValidation::Adapter.new(core).validate(artifact)
  end
end
