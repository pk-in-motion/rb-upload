# Running Dailymotion Upload Script on Mac

## Quick Start Guide

### Step 1: Install Ruby (if not already installed)

Check if Ruby is installed:
```bash
ruby --version
```

If Ruby is not installed or is older than 2.7.0:

**Option A: Using Homebrew (Recommended)**
```bash
# Install Homebrew if you don't have it
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Ruby
brew install ruby
```

**Option B: Using rbenv (For managing multiple Ruby versions)**
```bash
# Install Homebrew if needed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install rbenv
brew install rbenv ruby-build

# Add rbenv to your shell profile (~/.zshrc or ~/.bash_profile)
echo 'eval "$(rbenv init - zsh)"' >> ~/.zshrc  # For zsh
# OR
echo 'eval "$(rbenv init - bash)"' >> ~/.bash_profile  # For bash

# Reload your shell
source ~/.zshrc  # or source ~/.bash_profile

# Install Ruby 3.2.0
rbenv install 3.2.0
rbenv global 3.2.0
```

### Step 2: Navigate to Script Directory

```bash
cd /path/to/workspace
```

### Step 3: Make Script Executable

```bash
chmod +x dailymotion_upload.rb
chmod +x dailymotion_upload_env.rb
```

### Step 4: Get Dailymotion API Credentials

1. Visit [Dailymotion Developer Portal](https://www.dailymotion.com/developer)
2. Sign in or create an account
3. Go to "My Apps" → "Create a new app"
4. Fill in the application details
5. Note down:
   - **Client ID** (also called App Key)
   - **Client Secret** (also called App Secret)
6. Make sure your app has the `manage_videos` scope enabled

### Step 5: Run the Script

#### Method 1: Direct Command Line (Simple)

```bash
ruby dailymotion_upload.rb \
  YOUR_CLIENT_ID \
  YOUR_CLIENT_SECRET \
  your_username \
  your_password \
  /path/to/video.mp4 \
  "Video Title" \
  "Video Description" \
  "tag1,tag2,tag3" \
  "tech"
```

#### Method 2: Using Environment Variables (More Secure)

Set your credentials as environment variables:

```bash
export DAILYMOTION_CLIENT_ID="your_client_id"
export DAILYMOTION_CLIENT_SECRET="your_client_secret"
export DAILYMOTION_USERNAME="your_username"
export DAILYMOTION_PASSWORD="your_password"
```

Then run the script:

```bash
ruby dailymotion_upload_env.rb \
  /path/to/video.mp4 \
  "Video Title" \
  "Video Description" \
  "tag1,tag2,tag3" \
  "tech"
```

#### Method 3: Create a Shell Script Wrapper

Create a file `upload.sh`:

```bash
#!/bin/bash

# Set your credentials here (or read from a secure file)
export DAILYMOTION_CLIENT_ID="your_client_id"
export DAILYMOTION_CLIENT_SECRET="your_client_secret"
export DAILYMOTION_USERNAME="your_username"
export DAILYMOTION_PASSWORD="your_password"

# Run the upload script
ruby dailymotion_upload_env.rb "$@"
```

Make it executable:
```bash
chmod +x upload.sh
```

Then use it:
```bash
./upload.sh video.mp4 "Title" "Description" "tags" "channel"
```

### Step 6: Verify Upload

After running the script, you should see:
- ✓ Successfully obtained access token
- ✓ Upload URL created
- ✓ Video uploaded successfully!
- ✓ Video metadata updated successfully!
- A final URL to your uploaded video

## Troubleshooting

### "command not found: ruby"

Ruby might not be in your PATH. Try:
```bash
# Find Ruby location
which ruby

# If using Homebrew Ruby, add to PATH
echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### "Permission denied"

Make sure the script is executable:
```bash
chmod +x dailymotion_upload.rb
```

### "Failed to get access token"

- Double-check your credentials
- Ensure your Dailymotion app has `manage_videos` scope
- Verify your username and password are correct
- Check your internet connection

### "Failed to upload video"

- Verify the video file exists and is readable
- Check file size (Dailymotion has limits)
- Ensure video format is supported (MP4 recommended)
- Large files may take time - be patient

### Script runs but upload fails silently

Enable debug mode:
```bash
DEBUG=1 ruby dailymotion_upload_env.rb video.mp4
```

## Example Workflow

```bash
# 1. Set credentials (one time per terminal session)
export DAILYMOTION_CLIENT_ID="abc123xyz"
export DAILYMOTION_CLIENT_SECRET="secret456"
export DAILYMOTION_USERNAME="myuser"
export DAILYMOTION_PASSWORD="mypass"

# 2. Upload a video
ruby dailymotion_upload_env.rb \
  ~/Movies/my_video.mp4 \
  "My Awesome Video" \
  "This video demonstrates..." \
  "tutorial,howto,tech" \
  "tech"

# 3. Upload another video (credentials still set)
ruby dailymotion_upload_env.rb ~/Movies/another_video.mp4 "Another Video"
```

## Security Best Practices

1. **Never commit credentials** to git
2. Use environment variables instead of command-line arguments
3. Consider using macOS Keychain for storing passwords:
   ```bash
   security add-generic-password -a "dailymotion" -s "dailymotion_api" -w "your_password"
   ```
4. Use a `.env` file (and add it to `.gitignore`) for local development
5. Restrict file permissions: `chmod 600 .env`

## Additional Resources

- [Dailymotion API Documentation](https://developers.dailymotion.com/docs/upload-videos#/)
- [Ruby Documentation](https://www.ruby-lang.org/en/documentation/)
- [Homebrew Documentation](https://docs.brew.sh/)
