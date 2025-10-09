#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'uri'

BASE_URL = 'http://localhost:3000/api'

def make_request(method, path, body = nil, api_key = nil)
  uri = URI("#{BASE_URL}#{path}")
  http = Net::HTTP.new(uri.host, uri.port)
  
  request = case method.upcase
  when 'GET'
    Net::HTTP::Get.new(uri)
  when 'POST'
    Net::HTTP::Post.new(uri)
  when 'PUT'
    Net::HTTP::Put.new(uri)
  when 'DELETE'
    Net::HTTP::Delete.new(uri)
  end
  
  request['Content-Type'] = 'application/json'
  request['Authorization'] = "Bearer #{api_key}" if api_key
  request.body = body.to_json if body
  
  response = http.request(request)
  puts "#{method} #{path} - Status: #{response.code}"
  puts "Response: #{response.body}" if response.body && !response.body.empty?
  puts "---"
  
  JSON.parse(response.body) if response.body && !response.body.empty?
rescue => e
  puts "Error: #{e.message}"
  nil
end

puts "Testing MyVault API"
puts "=================="

# Test 1: Create a user
puts "1. Creating user..."
user_response = make_request('POST', '/users', { user: { email: 'test@example.com' } })
if user_response && user_response['user']
  api_key = user_response['user']['api_key']
  user_id = user_response['user']['id']
  puts "✓ User created with API key: #{api_key[0..10]}..."
else
  puts "✗ Failed to create user"
  exit 1
end

# Test 2: Create a vault
puts "2. Creating vault..."
vault_response = make_request('POST', '/vaults', 
  { vault: { name: 'Test Vault', description: 'A test vault' } }, api_key)
if vault_response && vault_response['vault']
  vault_id = vault_response['vault']['id']
  puts "✓ Vault created with ID: #{vault_id}"
else
  puts "✗ Failed to create vault"
  exit 1
end

# Test 3: Create a document
puts "3. Creating document..."
doc_response = make_request('POST', "/vaults/#{vault_id}/documents",
  { document: { title: 'Test Document', content: 'This is test content' } }, api_key)
if doc_response && doc_response['document']
  doc_id = doc_response['document']['id']
  puts "✓ Document created with ID: #{doc_id}"
else
  puts "✗ Failed to create document"
  exit 1
end

# Test 4: List documents
puts "4. Listing documents..."
docs_response = make_request('GET', "/vaults/#{vault_id}/documents", nil, api_key)
if docs_response && docs_response['documents']
  puts "✓ Found #{docs_response['documents'].length} document(s)"
else
  puts "✗ Failed to list documents"
end

# Test 5: Search documents
puts "5. Searching documents..."
search_response = make_request('GET', "/documents?search=test", nil, api_key)
if search_response && search_response['documents']
  puts "✓ Search returned #{search_response['documents'].length} document(s)"
else
  puts "✗ Failed to search documents"
end

puts "API test completed!"
