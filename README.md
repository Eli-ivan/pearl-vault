# MyVault API

A knowledge management system API built with Ruby on Rails.

## Features

- User management with automatic API key generation
- Vault creation and management
- Document storage with search functionality
- Vault sharing through memberships
- API key-based authentication

## Setup

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Setup database:
   ```bash
   rails db:create
   rails db:migrate
   ```

3. Start the server:
   ```bash
   rails server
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

Run the test suite:
```bash
rails test
```

Test the API manually:
```bash
./test_api.rb
```

## Example Usage

1. Create a user:
   ```bash
   curl -X POST http://localhost:3000/api/users \
     -H "Content-Type: application/json" \
     -d '{"user":{"email":"test@example.com"}}'
   ```

2. Create a vault:
   ```bash
   curl -X POST http://localhost:3000/api/vaults \
     -H "Content-Type: application/json" \
     -H "Authorization: Bearer YOUR_API_KEY" \
     -d '{"vault":{"name":"My Vault","description":"A test vault"}}'
   ```

3. Add a document:
   ```bash
   curl -X POST http://localhost:3000/api/vaults/1/documents \
     -H "Content-Type: application/json" \
     -H "Authorization: Bearer YOUR_API_KEY" \
     -d '{"document":{"title":"Test Doc","content":"This is test content"}}'
   ```
