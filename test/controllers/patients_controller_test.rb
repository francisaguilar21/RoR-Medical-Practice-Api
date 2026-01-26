require "test_helper"

class PatientsControllerTest < ActionDispatch::IntegrationTest
  test "should create patient with new company" do
    assert_difference("Patient.count", 1) do
      assert_difference("Company.count", 1) do
        post patients_url, params: {
          patient: {
            name: "John Doe",
            email: "john@example.com",
            phone: "555-1234",
            company_name: "Acme Corp"
          }
        }, as: :json
      end
    end

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal "John Doe", json["name"]
    assert_equal "john@example.com", json["email"]
    assert_equal "acme corp", json["company"]["name"]
  end

  test "should create patient with existing company" do
    company = Company.create!(name: "existing corp")

    assert_difference("Patient.count", 1) do
      assert_no_difference("Company.count") do
        post patients_url, params: {
          patient: {
            name: "Jane Smith",
            email: "jane@example.com",
            phone: "555-5678",
            company_name: "Existing Corp"
          }
        }, as: :json
      end
    end

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal company.id, json["company"]["id"]
  end

  test "should handle validation errors" do
    post patients_url, params: {
      patient: {
        name: "",
        company_name: "Test Corp"
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert_includes json["errors"], "Name can't be blank"
  end

  test "should handle invalid email format" do
    post patients_url, params: {
      patient: {
        name: "John Doe",
        email: "invalid-email",
        company_name: "Test Corp"
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert json["errors"].any? { |e| e.include?("Email") }
  end

  test "should handle missing company_name" do
    post patients_url, params: {
      patient: {
        name: "John Doe",
        email: "john@example.com"
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert_includes json["errors"], "Company name can't be blank"
  end

  test "should not create orphan company when patient validation fails" do
    initial_company_count = Company.count

    post patients_url, params: {
      patient: {
        name: "",
        email: "john@example.com",
        company_name: "Orphan Test Corp"
      }
    }, as: :json

    assert_response :unprocessable_entity
    assert_equal initial_company_count, Company.count, "Company should not be created when patient validation fails"
  end
end
