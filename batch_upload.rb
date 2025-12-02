#!/usr/bin/env ruby
# frozen_string_literal: true

# Batch upload script for uploading multiple videos at once
# Usage: ruby batch_upload.rb videos_directory/

require_relative 'dailymotion_uploader'
require 'find'

class BatchUploader
  VIDEO_EXTENSIONS = %w[.mp4 .avi .mov .wmv .flv .mkv .m4v].freeze
  
  def initialize(config_file = 'config.yml')
    @uploader = DailymotionUploader.new(config_file)
    @results = []
  end
  
  def upload_directory(directory_path, default_tags = [], default_channel = nil)
    unless Dir.exist?(directory_path)
      raise "Directory not found: #{directory_path}"
    end
    
    video_files = find_video_files(directory_path)
    
    if video_files.empty?
      puts "No video files found in #{directory_path}"
      return
    end
    
    puts "Found #{video_files.length} video file(s) to upload"
    puts "=" * 60
    puts ""
    
    video_files.each_with_index do |file_path, index|
      puts "\n[#{index + 1}/#{video_files.length}] Processing: #{File.basename(file_path)}"
      
      # Generate title from filename
      title = generate_title_from_filename(file_path)
      
      begin
        video_id = @uploader.upload_video(
          file_path,
          title,
          '', # Empty description
          default_tags,
          default_channel,
          true
        )
        
        @results << {
          success: true,
          file: File.basename(file_path),
          video_id: video_id,
          title: title
        }
      rescue => e
        puts "❌ Failed to upload: #{e.message}"
        @results << {
          success: false,
          file: File.basename(file_path),
          error: e.message
        }
      end
      
      # Small delay between uploads to avoid rate limiting
      sleep(2) unless index == video_files.length - 1
    end
    
    print_summary
  end
  
  private
  
  def find_video_files(directory_path)
    video_files = []
    
    Find.find(directory_path) do |path|
      next unless File.file?(path)
      
      ext = File.extname(path).downcase
      video_files << path if VIDEO_EXTENSIONS.include?(ext)
    end
    
    video_files.sort
  end
  
  def generate_title_from_filename(file_path)
    # Remove extension and replace underscores/hyphens with spaces
    filename = File.basename(file_path, File.extname(file_path))
    filename.gsub(/[-_]/, ' ').split.map(&:capitalize).join(' ')
  end
  
  def print_summary
    puts "\n"
    puts "=" * 60
    puts "UPLOAD SUMMARY"
    puts "=" * 60
    
    successful = @results.select { |r| r[:success] }
    failed = @results.select { |r| !r[:success] }
    
    puts "\nSuccessful uploads: #{successful.length}"
    successful.each do |result|
      puts "  ✓ #{result[:title]}"
      puts "    https://www.dailymotion.com/video/#{result[:video_id]}"
    end
    
    if failed.any?
      puts "\nFailed uploads: #{failed.length}"
      failed.each do |result|
        puts "  ✗ #{result[:file]}"
        puts "    Error: #{result[:error]}"
      end
    end
    
    puts "\nTotal: #{@results.length} video(s)"
  end
end

# Command-line interface
if __FILE__ == $0
  if ARGV.length < 1
    puts "Batch Upload to Dailymotion"
    puts ""
    puts "Usage: ruby batch_upload.rb <directory> [tags] [channel]"
    puts ""
    puts "Arguments:"
    puts "  directory - Directory containing video files"
    puts "  tags      - Comma-separated tags to apply to all videos (optional)"
    puts "  channel   - Channel to assign all videos to (optional)"
    puts ""
    puts "Examples:"
    puts "  ruby batch_upload.rb ./videos"
    puts "  ruby batch_upload.rb ./videos \"travel,vacation,2025\""
    puts "  ruby batch_upload.rb ./videos \"tech,tutorial\" tech"
    puts ""
    puts "Supported video formats:"
    puts "  .mp4, .avi, .mov, .wmv, .flv, .mkv, .m4v"
    exit 1
  end

  directory = ARGV[0]
  tags = ARGV[1] ? ARGV[1].split(',').map(&:strip) : []
  channel = ARGV[2]

  begin
    batch_uploader = BatchUploader.new('config.yml')
    batch_uploader.upload_directory(directory, tags, channel)
  rescue => e
    puts "\n❌ Error: #{e.message}"
    puts e.backtrace if ENV['DEBUG']
    exit 1
  end
end
