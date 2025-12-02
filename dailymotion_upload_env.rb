#!/usr/bin/env ruby
# frozen_string_literal: true

# Enhanced version that reads credentials from environment variables
# Usage: DAILYMOTION_CLIENT_ID=xxx DAILYMOTION_CLIENT_SECRET=xxx ruby dailymotion_upload_env.rb video.mp4

require 'net/http'
require 'uri'
require 'json'
require 'fileutils'

# Load the DailymotionUploader class
load File.join(File.dirname(__FILE__), 'dailymotion_upload.rb')

if __FILE__ == $0
  # Read credentials from environment variables
  client_id = ENV['DAILYMOTION_CLIENT_ID']
  client_secret = ENV['DAILYMOTION_CLIENT_SECRET']
  username = ENV['DAILYMOTION_USERNAME']
  password = ENV['DAILYMOTION_PASSWORD']
  
  if [client_id, client_secret, username, password].any?(&:nil?)
    puts <<~USAGE
      Error: Missing required environment variables
      
      Please set the following environment variables:
        export DAILYMOTION_CLIENT_ID="your_client_id"
        export DAILYMOTION_CLIENT_SECRET="your_client_secret"
        export DAILYMOTION_USERNAME="your_username"
        export DAILYMOTION_PASSWORD="your_password"
      
      Then run:
        ruby dailymotion_upload_env.rb <video_path> [title] [description] [tags] [channel]
      
      Example:
        ruby dailymotion_upload_env.rb video.mp4 "My Video" "Description" "tag1,tag2" "tech"
    USAGE
    exit 1
  end

  video_path = ARGV[0]
  
  unless video_path && File.exist?(video_path)
    puts "Error: Please provide a valid video file path"
    exit 1
  end

  # Build metadata hash
  metadata = {}
  metadata[:title] = ARGV[1] if ARGV[1]
  metadata[:description] = ARGV[2] if ARGV[2]
  metadata[:tags] = ARGV[3] if ARGV[3]
  metadata[:channel] = ARGV[4] if ARGV[4]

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
    puts e.backtrace if ENV['DEBUG']
    exit 1
  end
end
