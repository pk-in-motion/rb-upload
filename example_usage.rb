#!/usr/bin/env ruby
# frozen_string_literal: true

# Example usage of the DailymotionUploader class
# This demonstrates how to use the uploader programmatically

require_relative 'dailymotion_uploader'

# Example 1: Simple upload
def simple_upload
  uploader = DailymotionUploader.new('config.yml')
  
  video_id = uploader.upload_video(
    'path/to/video.mp4',
    'My Video Title'
  )
  
  puts "Video uploaded with ID: #{video_id}"
end

# Example 2: Upload with full metadata
def full_metadata_upload
  uploader = DailymotionUploader.new('config.yml')
  
  video_id = uploader.upload_video(
    'path/to/video.mp4',
    'My Amazing Video',
    'This is a detailed description of my video. It explains what viewers can expect.',
    ['education', 'tutorial', 'howto'],
    'tech',
    true
  )
  
  puts "Video uploaded with ID: #{video_id}"
end

# Example 3: Upload multiple videos
def batch_upload
  uploader = DailymotionUploader.new('config.yml')
  
  videos = [
    {
      file: 'video1.mp4',
      title: 'First Video',
      description: 'Description for first video',
      tags: ['tag1', 'tag2'],
      channel: 'news',
      public: true
    },
    {
      file: 'video2.mp4',
      title: 'Second Video',
      description: 'Description for second video',
      tags: ['tag3', 'tag4'],
      channel: 'tech',
      public: true
    }
  ]
  
  uploaded_videos = []
  
  videos.each_with_index do |video, index|
    puts "\n=== Uploading video #{index + 1} of #{videos.length} ==="
    
    begin
      video_id = uploader.upload_video(
        video[:file],
        video[:title],
        video[:description],
        video[:tags],
        video[:channel],
        video[:public]
      )
      
      uploaded_videos << {
        id: video_id,
        title: video[:title]
      }
    rescue => e
      puts "Failed to upload #{video[:file]}: #{e.message}"
    end
  end
  
  puts "\n=== Upload Summary ==="
  uploaded_videos.each do |video|
    puts "✓ #{video[:title]} - https://www.dailymotion.com/video/#{video[:id]}"
  end
end

# Example 4: Upload with error handling
def upload_with_error_handling
  uploader = DailymotionUploader.new('config.yml')
  
  begin
    video_id = uploader.upload_video(
      'path/to/video.mp4',
      'My Video Title',
      'Video description',
      ['tag1', 'tag2']
    )
    
    puts "Success! Video ID: #{video_id}"
    puts "URL: https://www.dailymotion.com/video/#{video_id}"
  rescue => e
    puts "Upload failed: #{e.message}"
    # Handle the error (e.g., log it, retry, notify user)
  end
end

# Run examples (uncomment the one you want to try)
if __FILE__ == $0
  puts "Dailymotion Upload Examples"
  puts "=" * 50
  puts ""
  puts "Uncomment the example you want to run in the script."
  puts ""
  puts "Available examples:"
  puts "1. simple_upload - Basic upload with just title"
  puts "2. full_metadata_upload - Upload with all metadata"
  puts "3. batch_upload - Upload multiple videos"
  puts "4. upload_with_error_handling - Upload with error handling"
  puts ""
  puts "Edit this file and uncomment one of the following lines:"
  puts ""
  puts "# simple_upload"
  puts "# full_metadata_upload"
  puts "# batch_upload"
  puts "# upload_with_error_handling"
end
