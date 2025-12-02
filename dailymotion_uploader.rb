#!/usr/bin/env ruby
# frozen_string_literal: true

#
# Dailymotion Video Uploader
# 
# A Ruby script to upload videos to Dailymotion using their REST API.
# Based on the official documentation: https://developers.dailymotion.com/docs/upload-videos
#
# Usage:
#   ruby dailymotion_uploader.rb --file path/to/video.mp4 --title "My Video" [options]
#
# Environment Variables Required:
#   DAILYMOTION_API_KEY      - Your Dailymotion API Key
#   DAILYMOTION_API_SECRET   - Your Dailymotion API Secret
#   DAILYMOTION_USERNAME     - Your Dailymotion username (for password grant)
#   DAILYMOTION_PASSWORD     - Your Dailymotion password (for password grant)
#

require 'net/http'
require 'uri'
require 'json'
require 'optparse'
require 'fileutils'
require 'logger'

class DailymotionUploader
  # API Endpoints
  OAUTH_TOKEN_URL = 'https://api.dailymotion.com/oauth/token'
  API_BASE_URL = 'https://api.dailymotion.com'
  UPLOAD_URL_ENDPOINT = '/file/upload'
  VIDEOS_ENDPOINT = '/me/videos'

  # Supported video formats
  SUPPORTED_FORMATS = %w[.mp4 .avi .mkv .mov .wmv .flv .webm .mpeg .mpg .3gp .ogv].freeze

  # Video visibility options
  VISIBILITY_OPTIONS = %w[public private].freeze

  attr_reader :access_token, :logger

  def initialize(options = {})
    @api_key = options[:api_key] || ENV['DAILYMOTION_API_KEY']
    @api_secret = options[:api_secret] || ENV['DAILYMOTION_API_SECRET']
    @username = options[:username] || ENV['DAILYMOTION_USERNAME']
    @password = options[:password] || ENV['DAILYMOTION_PASSWORD']
    @logger = options[:logger] || create_default_logger
    @access_token = nil

    validate_credentials!
  end

  # Main upload method that orchestrates the entire upload process
  def upload(file_path:, title:, description: nil, tags: [], channel: nil, private_video: false)
    validate_file!(file_path)

    @logger.info "Starting upload process for: #{file_path}"

    # Step 1: Authenticate and get access token
    authenticate!

    # Step 2: Get upload URL
    upload_url = get_upload_url
    @logger.info "Got upload URL: #{upload_url}"

    # Step 3: Upload the video file
    video_url = upload_file(file_path, upload_url)
    @logger.info "File uploaded successfully. Video URL: #{video_url}"

    # Step 4: Create/publish the video
    video = create_video(
      url: video_url,
      title: title,
      description: description,
      tags: tags,
      channel: channel,
      private_video: private_video
    )

    @logger.info "Video created successfully!"
    @logger.info "Video ID: #{video['id']}"
    @logger.info "Video URL: https://www.dailymotion.com/video/#{video['id']}"

    video
  end

  # Authenticate using OAuth2 password grant
  def authenticate!
    @logger.info "Authenticating with Dailymotion API..."

    uri = URI.parse(OAUTH_TOKEN_URL)
    http = create_http_client(uri)

    request = Net::HTTP::Post.new(uri.path)
    request['Content-Type'] = 'application/x-www-form-urlencoded'
    
    # Using password grant type for full API access
    request.body = URI.encode_www_form({
      grant_type: 'password',
      client_id: @api_key,
      client_secret: @api_secret,
      username: @username,
      password: @password,
      scope: 'manage_videos'
    })

    response = http.request(request)
    
    unless response.is_a?(Net::HTTPSuccess)
      error_body = parse_json_safely(response.body)
      raise AuthenticationError, "Authentication failed: #{error_body['error_description'] || response.body}"
    end

    data = JSON.parse(response.body)
    @access_token = data['access_token']
    @logger.info "Authentication successful!"
    
    @access_token
  end

  # Get an upload URL from Dailymotion
  def get_upload_url
    @logger.info "Requesting upload URL..."

    uri = URI.parse("#{API_BASE_URL}#{UPLOAD_URL_ENDPOINT}")
    http = create_http_client(uri)

    request = Net::HTTP::Get.new(uri.path)
    request['Authorization'] = "Bearer #{@access_token}"

    response = http.request(request)
    
    unless response.is_a?(Net::HTTPSuccess)
      error_body = parse_json_safely(response.body)
      raise APIError, "Failed to get upload URL: #{error_body['error']&.dig('message') || response.body}"
    end

    data = JSON.parse(response.body)
    data['upload_url']
  end

  # Upload the video file to the upload URL
  def upload_file(file_path, upload_url)
    @logger.info "Uploading file: #{file_path}"
    file_size = File.size(file_path)
    @logger.info "File size: #{format_file_size(file_size)}"

    uri = URI.parse(upload_url)
    http = create_http_client(uri, timeout: 3600) # 1 hour timeout for large files

    # Build multipart form data
    boundary = "----RubyMultipartPost#{rand(1000000)}"
    
    file_name = File.basename(file_path)
    file_content = File.binread(file_path)

    body = build_multipart_body(boundary, file_name, file_content)

    request = Net::HTTP::Post.new(uri.request_uri)
    request['Content-Type'] = "multipart/form-data; boundary=#{boundary}"
    request['Content-Length'] = body.bytesize.to_s
    request.body = body

    # Show progress for large files
    @logger.info "Uploading... (this may take a while for large files)"
    
    response = http.request(request)

    unless response.is_a?(Net::HTTPSuccess)
      raise UploadError, "File upload failed: #{response.body}"
    end

    data = JSON.parse(response.body)
    
    unless data['url']
      raise UploadError, "Upload response did not contain video URL: #{response.body}"
    end

    data['url']
  end

  # Create the video entry on Dailymotion
  def create_video(url:, title:, description: nil, tags: [], channel: nil, private_video: false)
    @logger.info "Creating video entry..."

    uri = URI.parse("#{API_BASE_URL}#{VIDEOS_ENDPOINT}")
    http = create_http_client(uri)

    request = Net::HTTP::Post.new(uri.path)
    request['Authorization'] = "Bearer #{@access_token}"
    request['Content-Type'] = 'application/x-www-form-urlencoded'

    params = {
      url: url,
      title: title,
      published: true,
      is_created_for_kids: false
    }

    params[:description] = description if description
    params[:tags] = tags.join(',') if tags && !tags.empty?
    params[:channel] = channel if channel
    params[:private] = private_video if private_video

    request.body = URI.encode_www_form(params)

    response = http.request(request)

    unless response.is_a?(Net::HTTPSuccess)
      error_body = parse_json_safely(response.body)
      raise APIError, "Failed to create video: #{error_body['error']&.dig('message') || response.body}"
    end

    JSON.parse(response.body)
  end

  # Get video status
  def get_video_status(video_id)
    uri = URI.parse("#{API_BASE_URL}/video/#{video_id}?fields=id,title,status,encoding_progress,url")
    http = create_http_client(uri)

    request = Net::HTTP::Get.new(uri.request_uri)
    request['Authorization'] = "Bearer #{@access_token}"

    response = http.request(request)
    
    unless response.is_a?(Net::HTTPSuccess)
      raise APIError, "Failed to get video status: #{response.body}"
    end

    JSON.parse(response.body)
  end

  # Wait for video encoding to complete
  def wait_for_encoding(video_id, max_wait: 3600, check_interval: 30)
    @logger.info "Waiting for video encoding to complete..."
    
    start_time = Time.now
    
    loop do
      status = get_video_status(video_id)
      progress = status['encoding_progress'] || 0
      
      @logger.info "Encoding progress: #{progress}%"
      
      if status['status'] == 'published' || progress >= 100
        @logger.info "Encoding complete!"
        return status
      end

      if Time.now - start_time > max_wait
        @logger.warn "Encoding timeout reached (#{max_wait}s)"
        return status
      end

      sleep(check_interval)
    end
  end

  private

  def validate_credentials!
    missing = []
    missing << 'DAILYMOTION_API_KEY' if @api_key.nil? || @api_key.empty?
    missing << 'DAILYMOTION_API_SECRET' if @api_secret.nil? || @api_secret.empty?
    missing << 'DAILYMOTION_USERNAME' if @username.nil? || @username.empty?
    missing << 'DAILYMOTION_PASSWORD' if @password.nil? || @password.empty?

    unless missing.empty?
      raise ConfigurationError, "Missing required credentials: #{missing.join(', ')}"
    end
  end

  def validate_file!(file_path)
    raise FileError, "File not found: #{file_path}" unless File.exist?(file_path)
    raise FileError, "Cannot read file: #{file_path}" unless File.readable?(file_path)
    
    ext = File.extname(file_path).downcase
    unless SUPPORTED_FORMATS.include?(ext)
      raise FileError, "Unsupported file format: #{ext}. Supported: #{SUPPORTED_FORMATS.join(', ')}"
    end

    file_size = File.size(file_path)
    if file_size == 0
      raise FileError, "File is empty: #{file_path}"
    end

    # Dailymotion has a 2GB file size limit for standard uploads
    max_size = 2 * 1024 * 1024 * 1024 # 2GB
    if file_size > max_size
      raise FileError, "File exceeds maximum size (2GB): #{format_file_size(file_size)}"
    end
  end

  def create_http_client(uri, timeout: 300)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == 'https')
    http.read_timeout = timeout
    http.open_timeout = 30
    http.verify_mode = OpenSSL::SSL::VERIFY_PEER
    http
  end

  def build_multipart_body(boundary, file_name, file_content)
    body = ""
    body << "--#{boundary}\r\n"
    body << "Content-Disposition: form-data; name=\"file\"; filename=\"#{file_name}\"\r\n"
    body << "Content-Type: application/octet-stream\r\n"
    body << "\r\n"
    body << file_content
    body << "\r\n"
    body << "--#{boundary}--\r\n"
    body
  end

  def format_file_size(bytes)
    units = ['B', 'KB', 'MB', 'GB']
    unit_index = 0
    size = bytes.to_f

    while size >= 1024 && unit_index < units.length - 1
      size /= 1024
      unit_index += 1
    end

    "#{size.round(2)} #{units[unit_index]}"
  end

  def parse_json_safely(body)
    JSON.parse(body)
  rescue JSON::ParserError
    { 'error' => body }
  end

  def create_default_logger
    logger = Logger.new($stdout)
    logger.level = Logger::INFO
    logger.formatter = proc do |severity, datetime, _progname, msg|
      "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
    end
    logger
  end

  # Custom error classes
  class ConfigurationError < StandardError; end
  class AuthenticationError < StandardError; end
  class FileError < StandardError; end
  class UploadError < StandardError; end
  class APIError < StandardError; end
end

# Command-line interface
if __FILE__ == $PROGRAM_NAME
  options = {
    tags: [],
    private: false,
    wait_encoding: false
  }

  parser = OptionParser.new do |opts|
    opts.banner = <<~BANNER
      Dailymotion Video Uploader
      
      Usage: ruby dailymotion_uploader.rb [options]
      
      Required environment variables:
        DAILYMOTION_API_KEY      Your Dailymotion API Key
        DAILYMOTION_API_SECRET   Your Dailymotion API Secret
        DAILYMOTION_USERNAME     Your Dailymotion username
        DAILYMOTION_PASSWORD     Your Dailymotion password
      
      Options:
    BANNER

    opts.on('-f', '--file FILE', 'Path to video file (required)') do |f|
      options[:file] = f
    end

    opts.on('-t', '--title TITLE', 'Video title (required)') do |t|
      options[:title] = t
    end

    opts.on('-d', '--description DESC', 'Video description') do |d|
      options[:description] = d
    end

    opts.on('-g', '--tags TAG1,TAG2,...', Array, 'Comma-separated list of tags') do |tags|
      options[:tags] = tags
    end

    opts.on('-c', '--channel CHANNEL', 'Channel name (e.g., music, sport, gaming)') do |c|
      options[:channel] = c
    end

    opts.on('-p', '--private', 'Make video private') do
      options[:private] = true
    end

    opts.on('-w', '--wait-encoding', 'Wait for encoding to complete') do
      options[:wait_encoding] = true
    end

    opts.on('-v', '--verbose', 'Enable verbose output') do
      options[:verbose] = true
    end

    opts.on('-h', '--help', 'Show this help message') do
      puts opts
      exit
    end
  end

  begin
    parser.parse!

    # Validate required options
    unless options[:file]
      puts "Error: --file is required"
      puts parser
      exit 1
    end

    unless options[:title]
      puts "Error: --title is required"
      puts parser
      exit 1
    end

    # Create uploader and upload video
    uploader = DailymotionUploader.new

    video = uploader.upload(
      file_path: options[:file],
      title: options[:title],
      description: options[:description],
      tags: options[:tags],
      channel: options[:channel],
      private_video: options[:private]
    )

    if options[:wait_encoding]
      uploader.wait_for_encoding(video['id'])
    end

    puts "\n✅ Upload complete!"
    puts "Video ID: #{video['id']}"
    puts "Video URL: https://www.dailymotion.com/video/#{video['id']}"

  rescue DailymotionUploader::ConfigurationError => e
    puts "\n❌ Configuration Error: #{e.message}"
    puts "\nPlease set the required environment variables:"
    puts "  export DAILYMOTION_API_KEY='your_api_key'"
    puts "  export DAILYMOTION_API_SECRET='your_api_secret'"
    puts "  export DAILYMOTION_USERNAME='your_username'"
    puts "  export DAILYMOTION_PASSWORD='your_password'"
    exit 1

  rescue DailymotionUploader::AuthenticationError => e
    puts "\n❌ Authentication Error: #{e.message}"
    puts "\nPlease check your API credentials."
    exit 1

  rescue DailymotionUploader::FileError => e
    puts "\n❌ File Error: #{e.message}"
    exit 1

  rescue DailymotionUploader::UploadError => e
    puts "\n❌ Upload Error: #{e.message}"
    exit 1

  rescue DailymotionUploader::APIError => e
    puts "\n❌ API Error: #{e.message}"
    exit 1

  rescue Interrupt
    puts "\n\n⚠️  Upload cancelled by user"
    exit 130

  rescue StandardError => e
    puts "\n❌ Unexpected error: #{e.message}"
    puts e.backtrace.first(5).join("\n") if options[:verbose]
    exit 1
  end
end
