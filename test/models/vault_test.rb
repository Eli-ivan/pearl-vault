require "test_helper"

class VaultTest < ActiveSupport::TestCase
  def setup
    @user = User.create!(email: "test@example.com")
  end

  test "should create vault" do
    vault = @user.vaults.build(name: "Test Vault", description: "Test Description")
    assert vault.save
    assert_equal @user, vault.user
  end

  test "should have many documents" do
    vault = @user.vaults.create!(name: "Test Vault")
    document = vault.documents.create!(title: "Test Doc", content: "Test Content", user: @user)
    assert_includes vault.documents, document
  end
end
