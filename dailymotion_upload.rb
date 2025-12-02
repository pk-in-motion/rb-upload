#!/usr/bin/env ruby
# frozen_string_literal: true

require 'json'
require 'net/http'
require 'optparse'
require 'uri'

# Orchestrates the authentication + upload + publication workflow documented by Dailymotion.
class DailymotionUploader
  API_BASE = 'https://api.dailymotion.com'
  TOKEN_URI = URI("#{API_BASE}/oauth/token")
  UPLOAD_URI = URI("#{API_BASE}/file/upload")
  VIDEO_URI = URI("#{API_BASE}/me/videos")
  REQUIRED_ENV_VARS = %w[
    DAILYMOTION_CLIENT_ID
    DAILYMOTION_CLIENT_SECRET
    DAILYMOTION_USERNAME
    DAILYMOTION_PASSWORD
  ].freeze

  def initialize(options)
    @options = options
    @credentials = load_credentials
  end

  def run
    ensure_video_file!
    access_token = fetch_access_token
    upload_slot = request_upload_slot(access_token)
    uploaded_url = upload_binary(upload_slot.fetch('upload_url'))
    video = create_video(access_token, uploaded_url)

    puts 'Upload complete!'
    puts "Video id: #{video.fetch('id')}"
    puts "Watch at: https://www.dailymotion.com/video/#{video['id']}"
  end

  private

  def load_credentials
    missing = REQUIRED_ENV_VARS.select { |key| ENV[key].to_s.strip.empty? }
    unless missing.empty?
      raise ArgumentError,
            "Missing required environment variables: #{missing.join(', ')}"
    end

    {
      client_id: ENV['DAILYMOTION_CLIENT_ID'],
      client_secret: ENV['DAILYMOTION_CLIENT_SECRET'],
      username: ENV['DAILYMOTION_USERNAME'],
      password: ENV['DAILYMOTION_PASSWORD']
    }
  end

  def ensure_video_file!
    file = @options[:file]
    raise ArgumentError, 'You must supply a video file via --file' unless file

    expanded = File.expand_path(file)
    raise ArgumentError, "Video file not found: #{expanded}" unless File.file?(expanded)

    @options[:file] = expanded
  end

  def fetch_access_token
    request = Net::HTTP::Post.new(TOKEN_URI)
    request['Content-Type'] = 'application/x-www-form-urlencoded'
    request.set_form_data(
      'grant_type' => 'password',
      'client_id' => @credentials[:client_id],
      'client_secret' => @credentials[:client_secret],
      'username' => @credentials[:username],
      'password' => @credentials[:password],
      'scope' => 'manage_videos'
    )

    response = perform_request(TOKEN_URI, request)
    body = parse_body(response)
    raise_api_error('fetch access token', response, body)
    body.fetch('access_token')
  end

  def request_upload_slot(token)
    request = Net::HTTP::Post.new(UPLOAD_URI)
    request['Authorization'] = "Bearer #{token}"

    response = perform_request(UPLOAD_URI, request)
    body = parse_body(response)
    raise_api_error('request upload slot', response, body)
    body
  end

  def upload_binary(upload_url)
    uri = URI(upload_url)
    file = File.open(@options[:file], 'rb')
    request = Net::HTTP::Post.new(uri)
    request.set_form([['file', file]], 'multipart/form-data')

    response = perform_request(uri, request)
    body = parse_body(response)
    raise_api_error('upload video file', response, body)
    body.fetch('url')
  ensure
    file&.close
  end

  def create_video(token, uploaded_url)
    request = Net::HTTP::Post.new(VIDEO_URI)
    request['Authorization'] = "Bearer #{token}"
    metadata = {
      'url' => uploaded_url,
      'title' => @options[:title],
      'description' => @options[:description],
      'channel' => @options[:channel],
      'tags' => formatted_tags,
      'published' => @options[:published] ? 'true' : 'false'
    }
    metadata.delete_if { |_key, value| value.nil? || value == '' }
    request.set_form_data(metadata)

    response = perform_request(VIDEO_URI, request)
    body = parse_body(response)
    raise_api_error('create video', response, body)
    body
  end

  def formatted_tags
    return if @options[:tags].nil? || @options[:tags].empty?

    @options[:tags].uniq.join(',')
  end

  def perform_request(uri, request)
    request['User-Agent'] ||= 'dm-upload-script/1.0'
    Net::HTTP.start(
      uri.host,
      uri.port,
      use_ssl: uri.scheme == 'https'
    ) do |http|
      http.read_timeout = 120
      http.request(request)
    end
  end

  def parse_body(response)
    JSON.parse(response.body)
  rescue JSON::ParserError
    raise "Unexpected response (HTTP #{response.code}): #{response.body}"
  end

  def raise_api_error(action, response, payload)
    return if response.is_a?(Net::HTTPSuccess)

    detail = payload['error_description'] || payload['message'] || response.body
    raise "Failed to #{action}: #{detail} (HTTP #{response.code})"
  end
end

def parse_options
  options = {
    published: true,
    tags: [],
    channel: 'news'
  }

  parser = OptionParser.new do |opts|
    opts.banner = 'Usage: ruby dailymotion_upload.rb --file ./video.mp4 [options]'

    opts.on('-f', '--file PATH', 'Video file to upload') do |path|
      options[:file] = path
    end

    opts.on('-t', '--title TITLE', 'Title for the video') do |title|
      options[:title] = title
    end

    opts.on('-d', '--description TEXT', 'Description for the video') do |desc|
      options[:description] = desc
    end

    opts.on('-c', '--channel CHANNEL', 'Target Dailymotion channel (news, tech, sports...)') do |channel|
      options[:channel] = channel
    end

    opts.on('--tags TAGS', 'Comma separated tags') do |tags|
      options[:tags] = tags.split(',').map { |tag| tag.strip }.reject(&:empty?)
    end

    opts.on('--private', 'Mark the video as private (unlisted)') do
      options[:published] = false
    end

    opts.on('--public', 'Mark the video as public (default)') do
      options[:published] = true
    end

    opts.on('-h', '--help', 'Show this help message') do
      puts opts
      exit
    end
  end

  parser.parse!
  if options[:file]
    filename = File.basename(options[:file], File.extname(options[:file]))
    options[:title] ||= filename.tr('_', ' ')
  end
  options
rescue OptionParser::InvalidOption, OptionParser::MissingArgument => e
  warn e.message
  warn parser
  exit 1
end

if __FILE__ == $PROGRAM_NAME
  options = parse_options

  begin
    DailymotionUploader.new(options).run
  rescue StandardError => e
    warn "Error: #{e.message}"
    exit 1
  end
end
