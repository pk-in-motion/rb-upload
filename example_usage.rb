#!/usr/bin/env ruby
# frozen_string_literal: true

#
# Example usage of DailymotionUploader
#
# This script demonstrates how to use the DailymotionUploader class
# programmatically in your own Ruby applications.
#

require_relative 'dailymotion_uploader'

# Example 1: Basic upload using environment variables
def basic_upload_example
  puts "=" * 50
  puts "Example 1: Basic Upload"
  puts "=" * 50

  # Create uploader (uses environment variables for credentials)
  uploader = DailymotionUploader.new

  # Upload a video
  video = uploader.upload(
    file_path: '/path/to/your/video.mp4',
    title: 'My First Upload',
    description: 'This is a test video uploaded via the Ruby API'
  )

  puts "Upload successful!"
  puts "Video ID: #{video['id']}"
  puts "Watch at: https://www.dailymotion.com/video/#{video['id']}"
end

# Example 2: Upload with all options
def full_options_example
  puts "=" * 50
  puts "Example 2: Full Options Upload"
  puts "=" * 50

  uploader = DailymotionUploader.new

  video = uploader.upload(
    file_path: '/path/to/your/video.mp4',
    title: 'Complete Example Video',
    description: <<~DESC,
      This is a longer description that spans multiple lines.
      
      It demonstrates how to use all available options
      when uploading a video to Dailymotion.
    DESC
    tags: ['ruby', 'programming', 'tutorial', 'dailymotion'],
    channel: 'tech',
    private_video: false
  )

  # Wait for the video to finish encoding
  puts "Waiting for encoding..."
  final_status = uploader.wait_for_encoding(video['id'], max_wait: 1800)
  
  puts "Video status: #{final_status['status']}"
  puts "Video URL: #{final_status['url']}"
end

# Example 3: Upload with explicit credentials
def explicit_credentials_example
  puts "=" * 50
  puts "Example 3: Explicit Credentials"
  puts "=" * 50

  # You can pass credentials directly instead of using environment variables
  uploader = DailymotionUploader.new(
    api_key: 'your_api_key_here',
    api_secret: 'your_api_secret_here',
    username: 'your_username',
    password: 'your_password'
  )

  video = uploader.upload(
    file_path: '/path/to/video.mp4',
    title: 'Video with explicit credentials'
  )

  puts "Uploaded: #{video['id']}"
end

# Example 4: Custom logger
def custom_logger_example
  puts "=" * 50
  puts "Example 4: Custom Logger"
  puts "=" * 50

  require 'logger'

  # Create a custom logger that writes to a file
  file_logger = Logger.new('upload.log')
  file_logger.level = Logger::DEBUG

  uploader = DailymotionUploader.new(logger: file_logger)

  video = uploader.upload(
    file_path: '/path/to/video.mp4',
    title: 'Video with file logging'
  )

  puts "Check upload.log for detailed logs"
end

# Example 5: Batch upload
def batch_upload_example
  puts "=" * 50
  puts "Example 5: Batch Upload"
  puts "=" * 50

  uploader = DailymotionUploader.new

  videos_to_upload = [
    { file: 'video1.mp4', title: 'First Video', tags: ['series', 'part1'] },
    { file: 'video2.mp4', title: 'Second Video', tags: ['series', 'part2'] },
    { file: 'video3.mp4', title: 'Third Video', tags: ['series', 'part3'] }
  ]

  uploaded_videos = []

  videos_to_upload.each_with_index do |video_info, index|
    puts "Uploading video #{index + 1} of #{videos_to_upload.length}..."
    
    begin
      video = uploader.upload(
        file_path: video_info[:file],
        title: video_info[:title],
        tags: video_info[:tags]
      )
      
      uploaded_videos << {
        id: video['id'],
        title: video_info[:title],
        url: "https://www.dailymotion.com/video/#{video['id']}"
      }
      
      puts "✓ Uploaded: #{video_info[:title]}"
      
      # Small delay between uploads to be nice to the API
      sleep 2
    rescue StandardError => e
      puts "✗ Failed to upload #{video_info[:title]}: #{e.message}"
    end
  end

  puts "\n" + "=" * 50
  puts "Upload Summary"
  puts "=" * 50
  
  uploaded_videos.each do |v|
    puts "#{v[:title]}: #{v[:url]}"
  end
end

# Example 6: Error handling
def error_handling_example
  puts "=" * 50
  puts "Example 6: Error Handling"
  puts "=" * 50

  uploader = DailymotionUploader.new

  begin
    video = uploader.upload(
      file_path: '/path/to/video.mp4',
      title: 'Test Video'
    )
    puts "Success: #{video['id']}"
    
  rescue DailymotionUploader::ConfigurationError => e
    # Missing or invalid credentials
    puts "Configuration error: #{e.message}"
    puts "Please check your API credentials"
    
  rescue DailymotionUploader::AuthenticationError => e
    # OAuth authentication failed
    puts "Authentication failed: #{e.message}"
    puts "Please verify your username and password"
    
  rescue DailymotionUploader::FileError => e
    # File doesn't exist, wrong format, or too large
    puts "File error: #{e.message}"
    
  rescue DailymotionUploader::UploadError => e
    # File upload failed
    puts "Upload error: #{e.message}"
    puts "Please check your network connection and try again"
    
  rescue DailymotionUploader::APIError => e
    # API returned an error
    puts "API error: #{e.message}"
    
  rescue StandardError => e
    # Catch-all for unexpected errors
    puts "Unexpected error: #{e.class} - #{e.message}"
    puts e.backtrace.first(3).join("\n")
  end
end

# Run examples (comment/uncomment as needed)
if __FILE__ == $PROGRAM_NAME
  puts "Dailymotion Uploader - Example Usage"
  puts "=" * 50
  puts
  puts "This file contains example code for using the DailymotionUploader class."
  puts "Edit and uncomment the examples you want to run."
  puts
  puts "Make sure you have set your environment variables first:"
  puts "  export DAILYMOTION_API_KEY='your_key'"
  puts "  export DAILYMOTION_API_SECRET='your_secret'"
  puts "  export DAILYMOTION_USERNAME='your_username'"
  puts "  export DAILYMOTION_PASSWORD='your_password'"
  puts
  
  # Uncomment the example you want to run:
  # basic_upload_example
  # full_options_example
  # explicit_credentials_example
  # custom_logger_example
  # batch_upload_example
  # error_handling_example
end
