require "test_helper"

class CareerCenterControllerTest < ActionDispatch::IntegrationTest
  test "should get roadmap with interview questions" do
    get "/career/roadmap"

    assert_response :success
    assert_includes response.body, "面接の想定質問集"
    assert_includes response.body, "自己紹介をしてください"
  end
end