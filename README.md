# Dailymotion Video Upload Script

A Ruby script to upload videos to Dailymotion using their API. Based on the [Dailymotion Upload API documentation](https://developers.dailymotion.com/docs/upload-videos#/).

## Prerequisites

1. **Ruby** (version 2.7.0 or higher)
2. **Dailymotion API Credentials**:
   - Client ID
   - Client Secret
   - Dailymotion account username and password

### Getting Dailymotion API Credentials

1. Go to [Dailymotion Developer Portal](https://www.dailymotion.com/developer)
2. Create a new application
3. Note down your `Client ID` and `Client Secret`
4. Make sure your application has the `manage_videos` scope enabled

## Installation on Mac

### Step 1: Check Ruby Version

```bash
ruby --version
```

If Ruby is not installed or is older than 2.7.0, install a newer version:

**Using Homebrew (recommended):**
```bash
brew install ruby
```

**Or using rbenv:**
```bash
# Install rbenv if not already installed
brew install rbenv

# Install Ruby
rbenv install 3.2.0
rbenv global 3.2.0
```

### Step 2: Make Script Executable

```bash
chmod +x dailymotion_upload.rb
```

### Step 3: Install Dependencies (Optional)

The script uses only Ruby standard library, so no additional gems are required. However, if you want to use the Gemfile:

```bash
bundle install
```

## Usage

### Basic Usage

```bash
ruby dailymotion_upload.rb <client_id> <client_secret> <username> <password> <video_path>
```

### With Metadata

```bash
ruby dailymotion_upload.rb <client_id> <client_secret> <username> <password> <video_path> [title] [description] [tags] [channel]
```

### Example

```bash
ruby dailymotion_upload.rb \
  YOUR_CLIENT_ID \
  YOUR_CLIENT_SECRET \
  myusername \
  mypassword \
  ~/Videos/my_video.mp4 \
  "My Awesome Video" \
  "This is a description of my video" \
  "technology,programming,tutorial" \
  "tech"
```

### Using Environment Variables (Recommended for Security)

For better security, you can set your credentials as environment variables:

```bash
export DAILYMOTION_CLIENT_ID="your_client_id"
export DAILYMOTION_CLIENT_SECRET="your_client_secret"
export DAILYMOTION_USERNAME="your_username"
export DAILYMOTION_PASSWORD="your_password"
```

Then modify the script to read from environment variables, or create a wrapper script:

```bash
#!/bin/bash
ruby dailymotion_upload.rb \
  "$DAILYMOTION_CLIENT_ID" \
  "$DAILYMOTION_CLIENT_SECRET" \
  "$DAILYMOTION_USERNAME" \
  "$DAILYMOTION_PASSWORD" \
  "$@"
```

## How It Works

The script follows the Dailymotion upload workflow:

1. **Authentication**: Obtains an OAuth 2.0 access token using your credentials
2. **Create Upload URL**: Requests an upload URL from Dailymotion
3. **Upload Video**: Uploads the video file to the provided URL
4. **Update Metadata**: Updates video title, description, tags, and other metadata

## Supported Video Formats

Dailymotion supports various video formats including:
- MP4 (recommended)
- AVI
- MOV
- WMV
- FLV
- And more

## Troubleshooting

### "Failed to get access token"
- Verify your client ID, client secret, username, and password are correct
- Ensure your application has the `manage_videos` scope enabled
- Check your internet connection

### "Failed to upload video"
- Verify the video file exists and is readable
- Check file size limits (Dailymotion has upload size limits)
- Ensure the video format is supported
- Check your internet connection (uploads can take time for large files)

### "Permission denied" when running script
- Make sure the script is executable: `chmod +x dailymotion_upload.rb`
- Or run with: `ruby dailymotion_upload.rb ...`

### Ruby version issues
- Ensure you're using Ruby 2.7.0 or higher
- Use `rbenv` or `rvm` to manage multiple Ruby versions

## Security Notes

- **Never commit** your API credentials to version control
- Use environment variables or a secure credential storage system
- Consider using `.env` files with the `dotenv` gem for local development
- Keep your client secret secure and never share it publicly

## API Documentation

For more details, refer to the [Dailymotion Upload API Documentation](https://developers.dailymotion.com/docs/upload-videos#/).

## License

This script is provided as-is for educational and development purposes.
