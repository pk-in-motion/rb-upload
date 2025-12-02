# Dailymotion Video Uploader

A Ruby script to upload videos to Dailymotion using their REST API.

Based on the official [Dailymotion Upload Videos documentation](https://developers.dailymotion.com/docs/upload-videos).

## Features

- 📤 Upload videos to Dailymotion via command line
- 🔐 OAuth2 authentication (password grant)
- 📝 Set video title, description, tags, and channel
- 🔒 Support for private videos
- ⏳ Optional encoding progress monitoring
- 📊 Detailed logging and error handling
- 🎥 Supports multiple video formats (MP4, AVI, MKV, MOV, etc.)

## Prerequisites

Before using this script, you need:

1. A Dailymotion account
2. A Dailymotion API application (API Key and Secret)

### Getting Your API Credentials

1. Go to [Dailymotion Developer Portal](https://www.dailymotion.com/partner/x/platform/embed)
2. Log in with your Dailymotion account
3. Navigate to **API** → **Create a new API key**
4. Fill in your application details
5. Copy your **API Key** and **API Secret**

## Installation on Mac

### Step 1: Install Ruby

macOS comes with Ruby pre-installed, but it's recommended to use a Ruby version manager for better control.

#### Option A: Use the built-in Ruby (Quick Start)

Check if Ruby is already installed:

```bash
ruby --version
```

If Ruby 2.7+ is shown, you can proceed to Step 2.

#### Option B: Install via Homebrew (Recommended)

1. Install Homebrew if not already installed:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

2. Install Ruby:

```bash
brew install ruby
```

3. Add Ruby to your PATH (add to `~/.zshrc` or `~/.bash_profile`):

```bash
echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

4. Verify installation:

```bash
ruby --version
```

#### Option C: Install via rbenv (For Multiple Ruby Versions)

1. Install rbenv and ruby-build:

```bash
brew install rbenv ruby-build
```

2. Initialize rbenv (add to `~/.zshrc` or `~/.bash_profile`):

```bash
echo 'eval "$(rbenv init - zsh)"' >> ~/.zshrc
source ~/.zshrc
```

3. Install Ruby:

```bash
rbenv install 3.2.2
rbenv global 3.2.2
```

4. Verify installation:

```bash
ruby --version
```

### Step 2: Download the Script

Clone or download this repository:

```bash
git clone <repository-url>
cd dailymotion-uploader
```

Or simply download `dailymotion_uploader.rb` directly.

### Step 3: Make the Script Executable (Optional)

```bash
chmod +x dailymotion_uploader.rb
```

## Configuration

### Set Environment Variables

Before running the script, set your Dailymotion credentials as environment variables:

```bash
export DAILYMOTION_API_KEY='your_api_key_here'
export DAILYMOTION_API_SECRET='your_api_secret_here'
export DAILYMOTION_USERNAME='your_dailymotion_username'
export DAILYMOTION_PASSWORD='your_dailymotion_password'
```

To make these permanent, add them to your shell profile:

```bash
# Add to ~/.zshrc (or ~/.bash_profile for Bash)
cat >> ~/.zshrc << 'EOF'
export DAILYMOTION_API_KEY='your_api_key_here'
export DAILYMOTION_API_SECRET='your_api_secret_here'
export DAILYMOTION_USERNAME='your_dailymotion_username'
export DAILYMOTION_PASSWORD='your_dailymotion_password'
EOF

source ~/.zshrc
```

## Usage

### Basic Upload

```bash
ruby dailymotion_uploader.rb --file /path/to/video.mp4 --title "My Awesome Video"
```

### Full Example with All Options

```bash
ruby dailymotion_uploader.rb \
  --file /path/to/video.mp4 \
  --title "My Awesome Video" \
  --description "This is a description of my video" \
  --tags "music,tutorial,howto" \
  --channel music \
  --private \
  --wait-encoding
```

### Command-Line Options

| Option | Short | Description |
|--------|-------|-------------|
| `--file FILE` | `-f` | Path to the video file (required) |
| `--title TITLE` | `-t` | Video title (required) |
| `--description DESC` | `-d` | Video description |
| `--tags TAG1,TAG2` | `-g` | Comma-separated list of tags |
| `--channel CHANNEL` | `-c` | Channel name (e.g., music, sport, gaming) |
| `--private` | `-p` | Make video private |
| `--wait-encoding` | `-w` | Wait for encoding to complete |
| `--verbose` | `-v` | Enable verbose output |
| `--help` | `-h` | Show help message |

### Available Channels

- `animals`
- `auto`
- `creation`
- `fun`
- `gaming`
- `lifestyle`
- `music`
- `news`
- `people`
- `school`
- `shortfilms`
- `sport`
- `tech`
- `travel`
- `tv`
- `videogames`

## Supported Video Formats

- MP4 (`.mp4`)
- AVI (`.avi`)
- MKV (`.mkv`)
- MOV (`.mov`)
- WMV (`.wmv`)
- FLV (`.flv`)
- WebM (`.webm`)
- MPEG (`.mpeg`, `.mpg`)
- 3GP (`.3gp`)
- OGV (`.ogv`)

**Maximum file size:** 2GB

## Examples

### Upload a Public Video

```bash
ruby dailymotion_uploader.rb \
  -f ~/Movies/my-video.mp4 \
  -t "How to Cook Pasta" \
  -d "A step-by-step guide to cooking perfect pasta" \
  -g "cooking,tutorial,food" \
  -c lifestyle
```

### Upload a Private Video

```bash
ruby dailymotion_uploader.rb \
  -f ~/Desktop/private-video.mp4 \
  -t "Family Vacation 2024" \
  -p
```

### Upload and Wait for Encoding

```bash
ruby dailymotion_uploader.rb \
  -f ~/Videos/gameplay.mp4 \
  -t "Epic Gaming Moment" \
  -c gaming \
  -w
```

## Using as a Ruby Library

You can also use the uploader in your own Ruby scripts:

```ruby
require_relative 'dailymotion_uploader'

# Create uploader instance
uploader = DailymotionUploader.new(
  api_key: 'your_api_key',
  api_secret: 'your_api_secret',
  username: 'your_username',
  password: 'your_password'
)

# Upload a video
video = uploader.upload(
  file_path: '/path/to/video.mp4',
  title: 'My Video',
  description: 'A great video',
  tags: ['tag1', 'tag2'],
  channel: 'tech',
  private_video: false
)

puts "Video ID: #{video['id']}"
puts "URL: https://www.dailymotion.com/video/#{video['id']}"

# Optionally wait for encoding
uploader.wait_for_encoding(video['id'])
```

## Troubleshooting

### Common Errors

#### "Missing required credentials"

Make sure all environment variables are set:

```bash
echo $DAILYMOTION_API_KEY
echo $DAILYMOTION_API_SECRET
echo $DAILYMOTION_USERNAME
echo $DAILYMOTION_PASSWORD
```

#### "Authentication failed"

- Verify your API key and secret are correct
- Check that your username and password are correct
- Ensure your Dailymotion account is in good standing

#### "Unsupported file format"

Make sure your video file has a supported extension. If you're sure the file is valid, try renaming it with the correct extension.

#### "File exceeds maximum size"

Dailymotion has a 2GB file size limit. Try compressing your video or splitting it into parts.

#### SSL Certificate Errors

If you encounter SSL errors on Mac, try:

```bash
brew install openssl
```

### Debug Mode

For more detailed output, use the verbose flag:

```bash
ruby dailymotion_uploader.rb -f video.mp4 -t "Test" --verbose
```

## API Rate Limits

Dailymotion has API rate limits. If you're uploading many videos:

- Wait a few seconds between uploads
- Consider implementing retry logic with exponential backoff
- Check the API response headers for rate limit information

## License

MIT License - Feel free to use and modify as needed.

## References

- [Dailymotion API Documentation](https://developers.dailymotion.com/)
- [Upload Videos Guide](https://developers.dailymotion.com/docs/upload-videos)
- [API Authentication](https://developers.dailymotion.com/api/#authentication)
