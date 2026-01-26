require "test_helper"

class PatientCreatorTest < ActiveSupport::TestCase
  test "creates patient with new company" do
    params = {
      name: "John Doe",
      email: "john@example.com",
      phone: "555-1234",
      company_name: "Acme Corp"
    }

    assert_difference("Patient.count", 1) do
      assert_difference("Company.count", 1) do
        result = PatientCreator.new(params).call
        assert result.success?
        assert_equal "John Doe", result.data[:name]
        assert_equal "acme corp", result.data[:company][:name]
      end
    end
  end

  test "creates patient with existing company" do
    company = Company.create!(name: "existing corp")
    params = {
      name: "Jane Smith",
      email: "jane@example.com",
      phone: "555-5678",
      company_name: "Existing Corp"
    }

    assert_difference("Patient.count", 1) do
      assert_no_difference("Company.count") do
        result = PatientCreator.new(params).call
        assert result.success?
        assert_equal company.id, result.data[:company][:id]
      end
    end
  end

  test "fails when company_name is blank" do
    params = {
      name: "John Doe",
      email: "john@example.com",
      company_name: ""
    }

    result = PatientCreator.new(params).call
    assert result.failure?
    assert_includes result.errors, "Company name can't be blank"
  end

  test "fails when company_name contains only whitespace" do
    params = {
      name: "John Doe",
      email: "john@example.com",
      phone: "555-1234",
      company_name: "   "
    }

    result = PatientCreator.new(params).call
    assert result.failure?
    assert_includes result.errors, "Company name can't be blank"
  end

  test "fails when name is blank" do
    params = {
      name: "",
      email: "john@example.com",
      company_name: "Test Corp"
    }

    result = PatientCreator.new(params).call
    assert result.failure?
    assert_includes result.errors, "Name can't be blank"
  end

  test "fails with invalid email" do
    params = {
      name: "John Doe",
      email: "invalid-email",
      company_name: "Test Corp"
    }

    result = PatientCreator.new(params).call
    assert result.failure?
    assert result.errors.any? { |e| e.include?("Email") }
  end

  test "does not create orphan company when patient validation fails" do
    params = {
      name: "",
      email: "john@example.com",
      company_name: "Orphan Test Corp"
    }

    initial_company_count = Company.count

    result = PatientCreator.new(params).call
    assert result.failure?
    assert_equal initial_company_count, Company.count
  end
end
