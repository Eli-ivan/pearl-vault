require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should create user with api key" do
    user = User.new(email: "test@example.com")
    assert user.save
    assert_not_nil user.api_key
    assert_equal 64, user.api_key.length # 32 bytes = 64 hex chars
  end

  test "should have unique email" do
    User.create!(email: "test@example.com")
    user = User.new(email: "test@example.com")
    assert_not user.save
  end

  test "should have unique api key" do
    user1 = User.create!(email: "test1@example.com")
    user2 = User.new(email: "test2@example.com", api_key: user1.api_key)
    assert_not user2.save
  end
end
