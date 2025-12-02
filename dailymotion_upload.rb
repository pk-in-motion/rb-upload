#!/usr/bin/env ruby
# frozen_string_literal: true

require 'net/http'
require 'uri'
require 'json'
require 'fileutils'

# Dailymotion Video Upload Script
# Based on: https://developers.dailymotion.com/docs/upload-videos#/
class DailymotionUploader
  API_BASE_URL = 'https://api.dailymotion.com'
  
  def initialize(client_id:, client_secret:, username:, password:)
    @client_id = client_id
    @client_secret = client_secret
    @username = username
    @password = password
    @access_token = nil
  end

  # Step 1: Get OAuth access token
  def get_access_token
    uri = URI("#{API_BASE_URL}/oauth/token")
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    request = Net::HTTP::Post.new(uri)
    request.set_form_data(
      'grant_type' => 'password',
      'client_id' => @client_id,
      'client_secret' => @client_secret,
      'username' => @username,
      'password' => @password,
      'scope' => 'manage_videos'
    )
    
    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      @access_token = data['access_token']
      puts "✓ Successfully obtained access token"
      @access_token
    else
      raise "Failed to get access token: #{response.code} - #{response.body}"
    end
  end

  # Step 2: Create upload URL
  def create_upload_url
    uri = URI("#{API_BASE_URL}/file/upload")
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    request = Net::HTTP::Get.new(uri)
    request['Authorization'] = "Bearer #{@access_token}"
    
    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      upload_url = data['upload_url']
      puts "✓ Upload URL created: #{upload_url}"
      upload_url
    else
      raise "Failed to create upload URL: #{response.code} - #{response.body}"
    end
  end

  # Step 3: Upload video file
  def upload_video(upload_url, video_path)
    puts "Uploading video: #{video_path}..."
    
    # Read video file
    video_data = File.binread(video_path)
    video_filename = File.basename(video_path)
    
    # Parse upload URL
    uri = URI(upload_url)
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.read_timeout = 300 # 5 minutes timeout for large files
    
    # Create multipart form data
    boundary = "----RubyFormBoundary#{rand(1000000)}"
    
    body = ""
    body << "--#{boundary}\r\n"
    body << "Content-Disposition: form-data; name=\"file\"; filename=\"#{video_filename}\"\r\n"
    body << "Content-Type: video/mp4\r\n"
    body << "\r\n"
    body << video_data
    body << "\r\n--#{boundary}--\r\n"
    
    request = Net::HTTP::Post.new(uri.path)
    request['Content-Type'] = "multipart/form-data; boundary=#{boundary}"
    request['Content-Length'] = body.bytesize.to_s
    request.body = body
    
    response = http.request(request)
    
    if response.code == '200' || response.code == '201'
      data = JSON.parse(response.body)
      video_id = data['id'] || data['video_id']
      puts "✓ Video uploaded successfully! Video ID: #{video_id}"
      video_id
    else
      raise "Failed to upload video: #{response.code} - #{response.body}"
    end
  end

  # Step 4: Update video metadata
  def update_video_metadata(video_id, metadata = {})
    uri = URI("#{API_BASE_URL}/video/#{video_id}")
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    request = Net::HTTP::Post.new(uri)
    request['Authorization'] = "Bearer #{@access_token}"
    request['Content-Type'] = 'application/x-www-form-urlencoded'
    
    # Build form data
    form_data = {}
    form_data['title'] = metadata[:title] if metadata[:title]
    form_data['description'] = metadata[:description] if metadata[:description]
    form_data['tags'] = metadata[:tags] if metadata[:tags]
    form_data['channel'] = metadata[:channel] if metadata[:channel]
    form_data['published'] = metadata[:published] ? 'true' : 'false' if metadata.key?(:published)
    form_data['private'] = metadata[:private] ? 'true' : 'false' if metadata.key?(:private)
    
    request.set_form_data(form_data)
    
    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      puts "✓ Video metadata updated successfully!"
      puts "  Video URL: https://www.dailymotion.com/video/#{data['id']}"
      data
    else
      raise "Failed to update video metadata: #{response.code} - #{response.body}"
    end
  end

  # Complete upload process
  def upload(video_path, metadata = {})
    # Step 1: Authenticate
    get_access_token
    
    # Step 2: Create upload URL
    upload_url = create_upload_url
    
    # Step 3: Upload video
    video_id = upload_video(upload_url, video_path)
    
    # Step 4: Update metadata (if provided)
    if metadata.any?
      update_video_metadata(video_id, metadata)
    else
      puts "✓ Upload complete! Video ID: #{video_id}"
      puts "  Video URL: https://www.dailymotion.com/video/#{video_id}"
    end
    
    { video_id: video_id, url: "https://www.dailymotion.com/video/#{video_id}" }
  end
end

# Main execution
if __FILE__ == $0
  # Parse command line arguments
  if ARGV.length < 5
    puts <<~USAGE
      Usage: ruby dailymotion_upload.rb <client_id> <client_secret> <username> <password> <video_path> [title] [description] [tags] [channel]
      
      Required:
        client_id      - Your Dailymotion API client ID
        client_secret  - Your Dailymotion API client secret
        username       - Your Dailymotion username
        password       - Your Dailymotion password
        video_path     - Path to the video file to upload
      
      Optional:
        title          - Video title
        description    - Video description
        tags           - Comma-separated tags
        channel        - Video channel (e.g., 'tech', 'music', 'sport')
      
      Example:
        ruby dailymotion_upload.rb YOUR_CLIENT_ID YOUR_SECRET myuser mypass video.mp4 "My Video" "Video description" "tag1,tag2" "tech"
    USAGE
    exit 1
  end

  client_id = ARGV[0]
  client_secret = ARGV[1]
  username = ARGV[2]
  password = ARGV[3]
  video_path = ARGV[4]
  
  # Check if video file exists
  unless File.exist?(video_path)
    puts "Error: Video file not found: #{video_path}"
    exit 1
  end

  # Build metadata hash
  metadata = {}
  metadata[:title] = ARGV[5] if ARGV[5]
  metadata[:description] = ARGV[6] if ARGV[6]
  metadata[:tags] = ARGV[7] if ARGV[7]
  metadata[:channel] = ARGV[8] if ARGV[8]

  begin
    uploader = DailymotionUploader.new(
      client_id: client_id,
      client_secret: client_secret,
      username: username,
      password: password
    )
    
    result = uploader.upload(video_path, metadata)
    puts "\n🎉 Success! Video uploaded to: #{result[:url]}"
  rescue => e
    puts "\n❌ Error: #{e.message}"
    exit 1
  end
end
