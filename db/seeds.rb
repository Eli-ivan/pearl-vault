# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding MyVault database..."

# Create sample users
users = [
  { email: "alice@example.com" },
  { email: "bob@example.com" },
  { email: "charlie@example.com" },
  { email: "diana@example.com" }
]

created_users = []
users.each do |user_attrs|
  user = User.find_or_create_by!(email: user_attrs[:email])
  created_users << user
  puts "✅ Created user: #{user.email} (API Key: #{user.api_key[0..10]}...)"
end

# Create sample vaults
vaults = [
  { name: "Personal Notes", description: "Alice's personal knowledge base", user: created_users[0] },
  { name: "Work Projects", description: "Alice's work-related documents", user: created_users[0] },
  { name: "Research Papers", description: "Bob's academic research collection", user: created_users[1] },
  { name: "Team Knowledge", description: "Shared team documentation", user: created_users[1] },
  { name: "Code Snippets", description: "Charlie's programming reference", user: created_users[2] },
  { name: "Design Resources", description: "Diana's design inspiration and assets", user: created_users[3] }
]

created_vaults = []
vaults.each do |vault_attrs|
  vault = Vault.find_or_create_by!(name: vault_attrs[:name], user: vault_attrs[:user]) do |v|
    v.description = vault_attrs[:description]
  end
  created_vaults << vault
  puts "✅ Created vault: #{vault.name} (Owner: #{vault.user.email})"
end

# Create sample documents
documents = [
  # Alice's Personal Notes
  { title: "Meeting Notes - Q1 Planning", content: "Key decisions from Q1 planning meeting:\n- Focus on user experience improvements\n- Implement new search functionality\n- Launch mobile app beta", vault: created_vaults[0], user: created_users[0] },
  { title: "Book Summary - Atomic Habits", content: "Key takeaways from Atomic Habits by James Clear:\n- Small changes compound over time\n- Focus on systems, not goals\n- Environment design is crucial", vault: created_vaults[0], user: created_users[0] },

  # Alice's Work Projects
  { title: "Project Alpha Requirements", content: "Project Alpha technical requirements:\n- RESTful API with JSON responses\n- User authentication via API keys\n- Document search and filtering\n- Vault sharing capabilities", vault: created_vaults[1], user: created_users[0] },
  { title: "API Documentation", content: "API endpoints documentation:\n- POST /api/users - Create user\n- GET /api/vaults - List vaults\n- POST /api/documents - Create document", vault: created_vaults[1], user: created_users[0] },

  # Bob's Research Papers
  { title: "Machine Learning Trends 2024", content: "Research on current ML trends:\n- Large Language Models continue to evolve\n- Multimodal AI becoming mainstream\n- Edge computing for ML inference", vault: created_vaults[2], user: created_users[1] },
  { title: "Data Privacy Regulations", content: "Overview of data privacy laws:\n- GDPR compliance requirements\n- CCPA implementation guidelines\n- Industry best practices", vault: created_vaults[2], user: created_users[1] },

  # Team Knowledge Vault
  { title: "Development Workflow", content: "Team development process:\n- Use feature branches\n- Code review required\n- Automated testing pipeline\n- Deploy to staging first", vault: created_vaults[3], user: created_users[1] },
  { title: "Design System Guidelines", content: "Design system components:\n- Color palette and typography\n- Component library usage\n- Accessibility standards\n- Brand guidelines", vault: created_vaults[3], user: created_users[1] },

  # Charlie's Code Snippets
  { title: "Rails API Authentication", content: "Rails API key authentication:\n\nclass ApplicationController < ActionController::API\n  before_action :authenticate_user!\n  \n  private\n  \n  def authenticate_user!\n    api_key = request.headers['Authorization']&.gsub('Bearer ', '')\n    @current_user = User.find_by(api_key: api_key)\n  end\nend", vault: created_vaults[4], user: created_users[2] },
  { title: "PostgreSQL Queries", content: "Useful PostgreSQL queries:\n\n-- Find users with most documents\nSELECT u.email, COUNT(d.id) as doc_count\nFROM users u\nLEFT JOIN documents d ON u.id = d.user_id\nGROUP BY u.id, u.email\nORDER BY doc_count DESC;", vault: created_vaults[4], user: created_users[2] },

  # Diana's Design Resources
  { title: "Color Theory Basics", content: "Fundamentals of color theory:\n- Primary, secondary, and tertiary colors\n- Color harmony principles\n- Psychology of colors\n- Accessibility considerations", vault: created_vaults[5], user: created_users[3] },
  { title: "Typography Guidelines", content: "Typography best practices:\n- Font pairing principles\n- Readability considerations\n- Hierarchy and spacing\n- Web font optimization", vault: created_vaults[5], user: created_users[3] }
]

documents.each do |doc_attrs|
  document = Document.find_or_create_by!(title: doc_attrs[:title], vault: doc_attrs[:vault]) do |d|
    d.content = doc_attrs[:content]
    d.user = doc_attrs[:user]
  end
  puts "✅ Created document: #{document.title} in #{document.vault.name}"
end

# Create sample memberships for vault sharing
memberships = [
  # Alice shares her work vault with Bob
  { user: created_users[1], vault: created_vaults[1], role: "editor" },
  # Bob shares team knowledge vault with Alice and Charlie
  { user: created_users[0], vault: created_vaults[3], role: "viewer" },
  { user: created_users[2], vault: created_vaults[3], role: "editor" },
  # Charlie shares code snippets with Diana
  { user: created_users[3], vault: created_vaults[4], role: "viewer" },
  # Diana shares design resources with Alice
  { user: created_users[0], vault: created_vaults[5], role: "viewer" }
]

memberships.each do |membership_attrs|
  membership = Membership.find_or_create_by!(user: membership_attrs[:user], vault: membership_attrs[:vault]) do |m|
    m.role = membership_attrs[:role]
  end
  puts "✅ Created membership: #{membership.user.email} has #{membership.role} access to #{membership.vault.name}"
end

puts "\n🎉 Seeding completed!"
puts "📊 Summary:"
puts "   - #{User.count} users created"
puts "   - #{Vault.count} vaults created"
puts "   - #{Document.count} documents created"
puts "   - #{Membership.count} memberships created"
puts "\n🔑 Sample API Keys:"
created_users.each do |user|
  puts "   #{user.email}: #{user.api_key}"
end
