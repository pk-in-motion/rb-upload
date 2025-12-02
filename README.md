# Dailymotion Video Uploader

A Ruby script to upload videos to Dailymotion using their official API.

## Features

- ✅ Upload videos to Dailymotion
- ✅ Set video title, description, and tags
- ✅ Control video privacy (public/private)
- ✅ Assign videos to channels
- ✅ Progress feedback during upload
- ✅ No external gem dependencies (uses Ruby standard library)

## Prerequisites

### For Mac Users

1. **Ruby Installation**
   
   Mac comes with Ruby pre-installed, but it's recommended to use a newer version. Check your Ruby version:
   
   ```bash
   ruby --version
   ```
   
   If you need to install or update Ruby, use Homebrew:
   
   ```bash
   # Install Homebrew if you don't have it
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   
   # Install Ruby
   brew install ruby
   
   # Add Ruby to your PATH (add this to ~/.zshrc or ~/.bash_profile)
   echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> ~/.zshrc
   source ~/.zshrc
   ```
   
   Alternatively, use rbenv for Ruby version management:
   
   ```bash
   # Install rbenv
   brew install rbenv ruby-build
   
   # Initialize rbenv
   rbenv init
   
   # Install Ruby 3.2.0 (or latest)
   rbenv install 3.2.0
   rbenv global 3.2.0
   
   # Verify installation
   ruby --version
   ```

2. **Dailymotion API Credentials**
   
   You need to create a Dailymotion API application to get your credentials:
   
   - Go to https://www.dailymotion.com/settings/developer
   - Click "Create New API Key"
   - Note down your **API Key** and **API Secret**
   - You'll also need your Dailymotion **username** and **password**

## Setup

### 1. Clone or Download the Repository

```bash
cd /path/to/your/projects
git clone <repository-url>
cd <repository-name>
```

Or if you downloaded the files manually, navigate to the directory:

```bash
cd /path/to/dailymotion-uploader
```

### 2. Configure API Credentials

Create your configuration file from the template:

```bash
cp config.yml.example config.yml
```

Edit `config.yml` with your credentials:

```bash
# Use your favorite editor (nano, vim, or open with TextEdit)
nano config.yml
# or
open -e config.yml
```

Fill in your credentials:

```yaml
api_key: YOUR_API_KEY
api_secret: YOUR_API_SECRET
username: YOUR_USERNAME
password: YOUR_PASSWORD
```

### 3. Make the Script Executable (Optional)

```bash
chmod +x dailymotion_uploader.rb
```

## Usage

### Basic Usage

Upload a video with just a title:

```bash
ruby dailymotion_uploader.rb path/to/video.mp4 "My Video Title"
```

### Advanced Usage

Upload with full metadata:

```bash
ruby dailymotion_uploader.rb \
  path/to/video.mp4 \
  "My Amazing Video" \
  "This is a detailed description of my video" \
  "tag1,tag2,tag3" \
  "news" \
  true
```

### Command-Line Arguments

```
ruby dailymotion_uploader.rb <video_file> <title> [description] [tags] [channel] [public]
```

**Arguments:**
- `video_file` (required) - Path to the video file to upload
- `title` (required) - Title of the video
- `description` (optional) - Description of the video
- `tags` (optional) - Comma-separated list of tags
- `channel` (optional) - Channel name (e.g., "news", "tech", "fun")
- `public` (optional) - `true` for public, `false` for private (default: true)

### Examples

1. **Simple upload:**
   ```bash
   ruby dailymotion_uploader.rb vacation.mp4 "Summer Vacation 2025"
   ```

2. **Upload with description:**
   ```bash
   ruby dailymotion_uploader.rb tutorial.mp4 "How to Code" "A beginner's guide to coding"
   ```

3. **Upload with tags:**
   ```bash
   ruby dailymotion_uploader.rb cooking.mp4 "Easy Pasta Recipe" "Learn to make pasta" "cooking,recipe,italian,food"
   ```

4. **Upload to a specific channel:**
   ```bash
   ruby dailymotion_uploader.rb news.mp4 "Breaking News" "Today's headlines" "news,breaking" "news"
   ```

5. **Upload as private:**
   ```bash
   ruby dailymotion_uploader.rb private-video.mp4 "Private Family Video" "" "" "" false
   ```

### Using as a Ruby Library

You can also use the uploader in your own Ruby scripts:

```ruby
require_relative 'dailymotion_uploader'

uploader = DailymotionUploader.new('config.yml')

video_id = uploader.upload_video(
  'path/to/video.mp4',
  'My Video Title',
  'Video description',
  ['tag1', 'tag2', 'tag3'],
  'news',
  true
)

puts "Uploaded video ID: #{video_id}"
```

## Supported Video Formats

Dailymotion supports most common video formats:
- MP4 (recommended)
- AVI
- MOV
- WMV
- FLV
- MKV
- And many more

**Recommended specifications:**
- Max file size: 4 GB (for standard accounts)
- Max duration: 60 minutes (for standard accounts)
- Recommended resolution: 1280x720 or higher
- Recommended format: MP4 with H.264 video codec and AAC audio codec

## Troubleshooting

### Authentication Failed

If you get an authentication error:
- Double-check your API credentials in `config.yml`
- Ensure your Dailymotion account is active
- Verify that your API key has the necessary permissions

### Upload Timeout

For large files:
- The script has a 10-minute timeout for uploads
- Ensure you have a stable internet connection
- Consider compressing your video if it's very large

### File Not Found

If you get a "file not found" error:
- Use absolute paths: `/Users/yourname/Videos/video.mp4`
- Or use paths relative to the script location
- Check that the file exists: `ls -la path/to/video.mp4`

### Permission Denied

If you get permission errors on Mac:
```bash
chmod +x dailymotion_uploader.rb
chmod 644 config.yml
```

### Debug Mode

For detailed error messages, run with debug mode:
```bash
DEBUG=1 ruby dailymotion_uploader.rb video.mp4 "Title"
```

## Available Channels

Common Dailymotion channels include:
- `news` - News & Politics
- `sport` - Sports
- `music` - Music
- `videogames` - Video Games
- `tech` - Technology
- `travel` - Travel
- `animals` - Animals
- `fun` - Entertainment
- `people` - People & Blog
- `creation` - Creative Content
- `school` - Education
- `auto` - Cars & Vehicles

## Security Notes

⚠️ **Important Security Reminders:**

1. **Never commit `config.yml`** - It contains your sensitive credentials
2. The `.gitignore` file is already configured to exclude `config.yml`
3. Keep your API credentials private and secure
4. Use environment variables for production deployments
5. Consider using OAuth tokens instead of password authentication for production use

## API Rate Limits

Dailymotion API has rate limits:
- Standard accounts: Limited uploads per day
- Check your account limits at https://www.dailymotion.com/settings/developer

## Files in This Project

- `dailymotion_uploader.rb` - Main upload script
- `config.yml.example` - Configuration template
- `config.yml` - Your configuration file (not tracked by git)
- `Gemfile` - Ruby dependencies (none required)
- `README.md` - This file
- `.gitignore` - Git ignore rules

## Additional Resources

- [Dailymotion API Documentation](https://developers.dailymotion.com/)
- [Video Upload Guide](https://developers.dailymotion.com/docs/upload-videos)
- [API Reference](https://developers.dailymotion.com/api/)

## License

This script is provided as-is for educational and practical purposes.

## Contributing

Feel free to submit issues, fork the repository, and create pull requests for any improvements.

---

**Happy uploading! 🎥**
