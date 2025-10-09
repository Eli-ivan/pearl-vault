# MyVault API

A knowledge management system API built with Ruby on Rails.

## Features

- User management with automatic API key generation
- Vault creation and management
- Document storage with search functionality
- Vault sharing through memberships
- API key-based authentication

## Setup

### Prerequisites
- Ruby 3.0+ 
- PostgreSQL 12+
- Rails 8.0+

### Installation

1. **Clone and install dependencies:**
   ```bash
   git clone <repository-url>
   cd myvault
   bundle install
   ```

2. **Configure environment variables:**
   Create a `.env` file in the root directory:
   ```env
   # Database Configuration
   DATABASE_NAME=myvault_development
   DATABASE_USERNAME=your_postgres_username
   DATABASE_PASSWORD=your_postgres_password
   DATABASE_HOST=localhost
   DATABASE_PORT=5432

   # Test Database (optional)
   TEST_DATABASE_NAME=myvault_test

   # Rails Configuration
   RAILS_ENV=development
   RAILS_MAX_THREADS=5
   PORT=3000

   # AWS S3 Configuration (optional - for file storage)
   AWS_ACCESS_KEY_ID=your_aws_access_key
   AWS_SECRET_ACCESS_KEY=your_aws_secret_key
   AWS_REGION=us-east-1
   S3_BUCKET_NAME=myvault-storage
   ```

3. **Setup PostgreSQL:**
   ```bash
   # Create PostgreSQL user (if needed)
   createuser -s your_username
   
   # Or connect as postgres superuser
   psql -U postgres -c "CREATE USER your_username WITH SUPERUSER;"
   ```

4. **Setup database:**
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

5. **Start the server:**
   ```bash
   rails server
   ```

The API will be available at `http://localhost:3000`

## S3 File Storage Setup (Optional)

For production deployments or when you need to store file attachments with documents, you can configure AWS S3 storage.

### 1. Install AWS SDK
Add to your `Gemfile`:
```ruby
gem 'aws-sdk-s3', '~> 1.0'
```

Then run:
```bash
bundle install
```

### 2. Configure Active Storage for S3
Create `config/storage.yml`:
```yaml
amazon:
  service: S3
  access_key_id: <%= ENV.fetch("AWS_ACCESS_KEY_ID") %>
  secret_access_key: <%= ENV.fetch("AWS_SECRET_ACCESS_KEY") %>
  region: <%= ENV.fetch("AWS_REGION") %>
  bucket: <%= ENV.fetch("S3_BUCKET_NAME") %>
```

### 3. Update Environment Configuration
Add to your `.env` file:
```env
# AWS S3 Configuration
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_secret_key
AWS_REGION=us-east-1
S3_BUCKET_NAME=myvault-storage

# Active Storage Configuration
RAILS_STORAGE_SERVICE=amazon
```

### 4. Configure Active Storage
Update `config/environments/production.rb`:
```ruby
config.active_storage.service = :amazon
```

### 5. Create S3 Bucket
```bash
# Using AWS CLI
aws s3 mb s3://myvault-storage --region us-east-1

# Set bucket policy for public read (if needed)
aws s3api put-bucket-policy --bucket myvault-storage --policy '{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::myvault-storage/*"
    }
  ]
}'
```

### 6. Add File Attachments to Documents
To enable file attachments, add to your Document model:
```ruby
class Document < ApplicationRecord
  belongs_to :vault
  belongs_to :user
  has_many_attached :files
end
```

### 7. Update Document Controller
Add file handling to your documents controller:
```ruby
def document_params
  params.require(:document).permit(:title, :content, files: [])
end
```

### 8. S3 Bucket Configuration
For production, ensure your S3 bucket has:
- **Versioning enabled** (for file history)
- **Lifecycle policies** (for cost optimization)
- **CORS configuration** (for web uploads)
- **Encryption at rest** (for security)

Example CORS configuration:
```json
[
  {
    "AllowedHeaders": ["*"],
    "AllowedMethods": ["GET", "PUT", "POST", "DELETE"],
    "AllowedOrigins": ["https://yourdomain.com"],
    "ExposeHeaders": ["ETag"]
  }
]
```

## API Endpoints

### Authentication
All API requests require an API key in the Authorization header:
```
Authorization: Bearer YOUR_API_KEY
```

### Users

- `POST /api/users` - Create a new user (returns API key)
- `GET /api/users` - Get current user info
- `PUT /api/users` - Update current user
- `DELETE /api/users` - Delete current user

### Vaults

- `GET /api/vaults` - List user's vaults
- `POST /api/vaults` - Create a new vault
- `GET /api/vaults/:id` - Get vault details
- `PUT /api/vaults/:id` - Update vault (owner only)
- `DELETE /api/vaults/:id` - Delete vault (owner only)

### Documents

- `GET /api/documents` - List all accessible documents
- `GET /api/documents?search=term` - Search documents
- `GET /api/vaults/:vault_id/documents` - List documents in vault
- `POST /api/vaults/:vault_id/documents` - Create document in vault
- `GET /api/documents/:id` - Get document details
- `PUT /api/documents/:id` - Update document
- `DELETE /api/documents/:id` - Delete document

### Memberships

- `GET /api/memberships` - List user's memberships
- `POST /api/vaults/:vault_id/memberships` - Add user to vault
- `GET /api/memberships/:id` - Get membership details
- `PUT /api/memberships/:id` - Update membership role
- `DELETE /api/memberships/:id` - Remove membership

## Testing

### Automated Tests
Run the test suite:
```bash
rails test
```

### Manual API Testing
Test the API manually with the provided script:
```bash
./test_api.rb
```

### Sample Data
The application comes with seed data that creates:
- 4 sample users with API keys
- 6 vaults with different purposes
- 12 sample documents
- 5 membership relationships for vault sharing

To reset and reseed the database:
```bash
rails db:reset
rails db:seed
```

### API Testing with curl
After seeding, you can test with the provided API keys:
```bash
# Get API keys from seed output or database
rails runner "User.all.each { |u| puts \"#{u.email}: #{u.api_key}\" }"

# Test creating a vault
curl -X POST http://localhost:3000/api/vaults \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{"vault":{"name":"Test Vault","description":"A test vault"}}'
```

## Example Usage

### 1. Create a user:
```bash
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"user":{"email":"test@example.com"}}'
```

### 2. Create a vault:
```bash
curl -X POST http://localhost:3000/api/vaults \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{"vault":{"name":"My Vault","description":"A test vault"}}'
```

### 3. Add a document:
```bash
curl -X POST http://localhost:3000/api/vaults/1/documents \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{"document":{"title":"Test Doc","content":"This is test content"}}'
```

### 4. Search documents:
```bash
curl -X GET "http://localhost:3000/api/documents?search=test" \
  -H "Authorization: Bearer YOUR_API_KEY"
```

### 5. Share a vault:
```bash
curl -X POST http://localhost:3000/api/vaults/1/memberships \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{"user_email":"other@example.com","membership":{"role":"viewer"}}'
```

## Development

### Database Management
```bash
# Create databases
rails db:create

# Run migrations
rails db:migrate

# Reset database (drops, creates, migrates, seeds)
rails db:reset

# Seed with sample data
rails db:seed

# Open Rails console
rails console
```

### Code Quality
```bash
# Run RuboCop (code style)
bundle exec rubocop

# Run Brakeman (security)
bundle exec brakeman

# Run tests
rails test
```

## Architecture

### Models
- **User**: Users with API key authentication
- **Vault**: Knowledge containers owned by users
- **Document**: Content stored within vaults
- **Membership**: Vault sharing relationships

### Key Features
- **API Key Authentication**: Secure access control
- **Vault Ownership**: Users own their vaults
- **Document Search**: Full-text search across accessible documents
- **Vault Sharing**: Collaborative access through memberships
- **Environment Configuration**: Flexible database configuration via .env
- **File Storage**: Optional S3 integration for document attachments
- **Scalable Architecture**: Ready for production deployment

## Deployment Considerations

### Production Environment Variables
For production deployment, ensure these environment variables are set:

```env
# Database
PRODUCTION_DATABASE_NAME=myvault_production
PRODUCTION_DATABASE_USERNAME=myvault_user
PRODUCTION_DATABASE_PASSWORD=secure_password
PRODUCTION_DATABASE_HOST=your-db-host
PRODUCTION_DATABASE_PORT=5432

# AWS S3
AWS_ACCESS_KEY_ID=your_production_access_key
AWS_SECRET_ACCESS_KEY=your_production_secret_key
AWS_REGION=us-east-1
S3_BUCKET_NAME=myvault-production-storage

# Rails
RAILS_ENV=production
RAILS_MASTER_KEY=your_master_key
SECRET_KEY_BASE=your_secret_key_base
```

### AWS Infrastructure Recommendations

#### S3 Bucket Setup
- **Bucket Name**: Use environment-specific naming (e.g., `myvault-prod-storage`)
- **Region**: Choose based on your user base location
- **Versioning**: Enable for file history and recovery
- **Lifecycle Policies**: Set up for cost optimization
- **Encryption**: Enable server-side encryption (SSE-S3 or SSE-KMS)

#### Security Best Practices
- **IAM Roles**: Use IAM roles instead of access keys when possible
- **Bucket Policies**: Restrict access to specific IP ranges if needed
- **CORS**: Configure CORS for web uploads
- **CloudFront**: Use CloudFront CDN for faster file delivery

#### Monitoring and Logging
- **CloudWatch**: Monitor S3 metrics and costs
- **Access Logging**: Enable S3 access logging
- **Alarms**: Set up billing alerts for unexpected usage

### Database Scaling
- **Read Replicas**: For read-heavy workloads
- **Connection Pooling**: Configure appropriate pool sizes
- **Backup Strategy**: Automated daily backups with point-in-time recovery

### Performance Optimization
- **CDN**: Use CloudFront for static assets
- **Caching**: Implement Redis for session and query caching
- **Database Indexing**: Optimize queries with proper indexes
- **Background Jobs**: Use Sidekiq or similar for file processing

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request
