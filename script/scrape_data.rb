require 'httparty'
require 'nokogiri'
require 'uri'
require 'fileutils'

BASE_URL = 'https://www.tocode.co.il'
BLOG_LISTING_URL = "#{BASE_URL}/blog"
DATA_DIR = 'data'

# Create data directory if it doesn't exist
FileUtils.mkdir_p(DATA_DIR) unless Dir.exist?(DATA_DIR)

def fetch_html(url)
  puts "Fetching: #{url}"
  response = HTTParty.get(url)
  raise "Failed to fetch #{url}: #{response.code}" unless response.success?
  response.body
rescue => e
  puts "Error fetching #{url}: #{e.message}"
  nil
end

def extract_post_urls(html)
  doc = Nokogiri::HTML(html)
  post_urls = []
  
  # Find all links that point to blog posts
  # Blog post URLs typically follow pattern: /blog/YYYY-MM-slug
  doc.css('a').each do |link|
    href = link['href']
    next unless href
    
    # Convert relative URLs to absolute
    full_url = URI.join(BASE_URL, href).to_s
    
    # Check if it's a blog post URL
    # Must contain /blog/ with a slug (not just /blog)
    # Exclude the base /blog URL and pagination links to /blog?page=X
    uri = URI.parse(full_url)
    path = uri.path
    
    if path.start_with?('/blog/') && path != '/blog/' && path.split('/').length > 2
      # This is a blog post URL (has a slug after /blog/)
      post_urls << full_url
    end
  end
  
  post_urls.uniq
end

def transform_to_md_url(url)
  # Remove query parameters
  uri = URI.parse(url)
  uri.query = nil
  uri.fragment = nil
  
  # Add .md suffix
  base_url = uri.to_s
  base_url += '.md' unless base_url.end_with?('.md')
  base_url
end

def download_markdown(url, filename)
  puts "  Downloading: #{url}"
  response = HTTParty.get(url)
  
  unless response.success?
    puts "  Failed to download #{url}: HTTP #{response.code}"
    return false
  end
  
  filepath = File.join(DATA_DIR, filename)
  File.write(filepath, response.body)
  puts "  Saved: #{filepath}"
  true
rescue => e
  puts "  Error downloading #{url}: #{e.message}"
  false
end

def generate_filename(url)
  # Extract slug from URL: https://www.tocode.co.il/blog/2026-01-rails-scope-prefix-table-name.md
  # -> 2026-01-rails-scope-prefix-table-name.md
  uri = URI.parse(url)
  path = uri.path
  slug = path.split('/').last || 'unknown'
  slug = slug.gsub('.md', '') + '.md' # Ensure .md extension
  slug
end

# Main scraping logic
puts "Starting blog scraper..."
puts "=" * 50

all_post_urls = []

# Fetch post URLs from pages 1-5
(1..5).each do |page|
  puts "\nProcessing page #{page}..."
  listing_url = "#{BLOG_LISTING_URL}?page=#{page}"
  
  html = fetch_html(listing_url)
  next unless html
  
  post_urls = extract_post_urls(html)
  puts "  Found #{post_urls.size} post URLs"
  all_post_urls.concat(post_urls)
end

# Remove duplicates
all_post_urls.uniq!
puts "\nTotal unique posts found: #{all_post_urls.size}"
puts "=" * 50

# Download each post
downloaded = 0
failed = 0

all_post_urls.each_with_index do |post_url, index|
  puts "\n[#{index + 1}/#{all_post_urls.size}] Processing: #{post_url}"
  
  md_url = transform_to_md_url(post_url)
  filename = generate_filename(md_url)
  
  # Skip if file already exists
  filepath = File.join(DATA_DIR, filename)
  if File.exist?(filepath)
    puts "  Skipping (already exists): #{filepath}"
    next
  end
  
  if download_markdown(md_url, filename)
    downloaded += 1
  else
    failed += 1
  end
  
  # Small delay to be respectful to the server
  sleep(0.5)
end

puts "\n" + "=" * 50
puts "Scraping complete!"
puts "Downloaded: #{downloaded}"
puts "Failed: #{failed}"
puts "Total processed: #{all_post_urls.size}"

