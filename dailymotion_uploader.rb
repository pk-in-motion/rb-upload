#!/usr/bin/env ruby
# frozen_string_literal: true

require 'net/http'
require 'uri'
require 'json'
require 'yaml'

# Dailymotion Video Uploader
# This script uploads videos to Dailymotion using their API
class DailymotionUploader
  API_BASE_URL = 'https://api.dailymotion.com'
  AUTH_URL = 'https://api.dailymotion.com/oauth/token'

  def initialize(config_file = 'config.yml')
    @config = load_config(config_file)
    @access_token = nil
  end

  # Main method to upload a video
  def upload_video(video_file_path, title, description = '', tags = [], channel = nil, is_public = true)
    unless File.exist?(video_file_path)
      raise "Video file not found: #{video_file_path}"
    end

    puts "Starting upload process for: #{video_file_path}"
    
    # Step 1: Authenticate and get access token
    authenticate
    
    # Step 2: Get upload URL
    upload_url = get_upload_url
    
    # Step 3: Upload the video file
    file_url = upload_file(video_file_path, upload_url)
    
    # Step 4: Create the video object on Dailymotion
    video_id = create_video(file_url, title, description, tags, channel, is_public)
    
    puts "\n✅ Video uploaded successfully!"
    puts "Video ID: #{video_id}"
    puts "Video URL: https://www.dailymotion.com/video/#{video_id}"
    
    video_id
  end

  private

  def load_config(config_file)
    unless File.exist?(config_file)
      raise "Configuration file not found: #{config_file}. Please create it from config.yml.example"
    end
    
    config = YAML.load_file(config_file)
    
    required_keys = ['api_key', 'api_secret', 'username', 'password']
    missing_keys = required_keys - config.keys
    
    unless missing_keys.empty?
      raise "Missing required configuration keys: #{missing_keys.join(', ')}"
    end
    
    config
  end

  def authenticate
    puts "Authenticating with Dailymotion API..."
    
    uri = URI(AUTH_URL)
    params = {
      'grant_type' => 'password',
      'client_id' => @config['api_key'],
      'client_secret' => @config['api_secret'],
      'username' => @config['username'],
      'password' => @config['password'],
      'scope' => 'manage_videos'
    }
    
    response = Net::HTTP.post_form(uri, params)
    
    if response.code.to_i == 200
      data = JSON.parse(response.body)
      @access_token = data['access_token']
      puts "✓ Authentication successful"
    else
      raise "Authentication failed: #{response.code} - #{response.body}"
    end
  end

  def get_upload_url
    puts "Getting upload URL..."
    
    uri = URI("#{API_BASE_URL}/file/upload")
    uri.query = URI.encode_www_form('access_token' => @access_token)
    
    response = Net::HTTP.get_response(uri)
    
    if response.code.to_i == 200
      data = JSON.parse(response.body)
      upload_url = data['upload_url']
      puts "✓ Upload URL obtained"
      upload_url
    else
      raise "Failed to get upload URL: #{response.code} - #{response.body}"
    end
  end

  def upload_file(file_path, upload_url)
    puts "Uploading video file..."
    puts "File size: #{File.size(file_path) / 1024 / 1024} MB"
    
    uri = URI(upload_url)
    
    # Create multipart form data
    boundary = "----WebKitFormBoundary#{rand(10**16)}"
    file_content = File.binread(file_path)
    filename = File.basename(file_path)
    
    body = []
    body << "--#{boundary}\r\n"
    body << "Content-Disposition: form-data; name=\"file\"; filename=\"#{filename}\"\r\n"
    body << "Content-Type: application/octet-stream\r\n\r\n"
    body << file_content
    body << "\r\n--#{boundary}--\r\n"
    
    request = Net::HTTP::Post.new(uri)
    request['Content-Type'] = "multipart/form-data; boundary=#{boundary}"
    request.body = body.join
    
    # Increase timeout for large files
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.read_timeout = 600 # 10 minutes
    http.open_timeout = 60
    
    response = http.request(request)
    
    if response.code.to_i == 200
      data = JSON.parse(response.body)
      file_url = data['url']
      puts "✓ File uploaded successfully"
      file_url
    else
      raise "File upload failed: #{response.code} - #{response.body}"
    end
  end

  def create_video(file_url, title, description, tags, channel, is_public)
    puts "Creating video on Dailymotion..."
    
    uri = URI("#{API_BASE_URL}/me/videos")
    
    params = {
      'access_token' => @access_token,
      'url' => file_url,
      'title' => title,
      'published' => is_public,
      'description' => description
    }
    
    params['tags'] = tags.join(',') unless tags.empty?
    params['channel'] = channel if channel
    
    response = Net::HTTP.post_form(uri, params)
    
    if response.code.to_i == 200
      data = JSON.parse(response.body)
      video_id = data['id']
      puts "✓ Video created on Dailymotion"
      video_id
    else
      raise "Failed to create video: #{response.code} - #{response.body}"
    end
  end
end

# Command-line interface
if __FILE__ == $0
  if ARGV.length < 2
    puts "Usage: ruby dailymotion_uploader.rb <video_file> <title> [description] [tags] [channel] [public]"
    puts ""
    puts "Arguments:"
    puts "  video_file   - Path to the video file to upload"
    puts "  title        - Title of the video"
    puts "  description  - Description of the video (optional)"
    puts "  tags         - Comma-separated tags (optional)"
    puts "  channel      - Channel name (optional)"
    puts "  public       - true/false for public/private (default: true)"
    puts ""
    puts "Example:"
    puts "  ruby dailymotion_uploader.rb myvideo.mp4 \"My Video Title\" \"This is a description\" \"tag1,tag2\" news true"
    exit 1
  end

  video_file = ARGV[0]
  title = ARGV[1]
  description = ARGV[2] || ''
  tags = ARGV[3] ? ARGV[3].split(',').map(&:strip) : []
  channel = ARGV[4]
  is_public = ARGV[5] != 'false'

  begin
    uploader = DailymotionUploader.new('config.yml')
    uploader.upload_video(video_file, title, description, tags, channel, is_public)
  rescue => e
    puts "\n❌ Error: #{e.message}"
    puts e.backtrace if ENV['DEBUG']
    exit 1
  end
end
