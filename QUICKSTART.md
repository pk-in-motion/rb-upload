# Quick Start Guide - Mac

Get started with Dailymotion video uploads in 5 minutes!

## Step 1: Check Ruby Installation

Open Terminal and check if Ruby is installed:

```bash
ruby --version
```

You should see something like `ruby 2.7.0` or higher. If not, install Ruby:

```bash
# Install Homebrew (if you don't have it)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Ruby
brew install ruby
```

## Step 2: Get Dailymotion API Credentials

1. Go to: https://www.dailymotion.com/settings/developer
2. Click "Create New API Key"
3. Save your **API Key** and **API Secret**

## Step 3: Configure the Script

```bash
# Navigate to the script directory
cd /path/to/dailymotion-uploader

# Copy the config template
cp config.yml.example config.yml

# Edit the config file
open -e config.yml
```

Fill in your credentials:

```yaml
api_key: your_api_key_here
api_secret: your_api_secret_here
username: your_dailymotion_username
password: your_dailymotion_password
```

Save and close the file.

## Step 4: Upload Your First Video

```bash
ruby dailymotion_uploader.rb /path/to/your/video.mp4 "My First Video"
```

That's it! 🎉

## Quick Examples

**Upload with description:**
```bash
ruby dailymotion_uploader.rb video.mp4 "Title" "Description here"
```

**Upload with tags:**
```bash
ruby dailymotion_uploader.rb video.mp4 "Title" "Description" "tag1,tag2,tag3"
```

**Upload to a channel:**
```bash
ruby dailymotion_uploader.rb video.mp4 "Title" "Description" "tags" "news"
```

**Batch upload a folder:**
```bash
ruby batch_upload.rb /path/to/videos/folder
```

## Common Issues

**Problem:** "Authentication failed"
- **Solution:** Double-check your credentials in `config.yml`

**Problem:** "File not found"
- **Solution:** Use the full path to your video file

**Problem:** "command not found: ruby"
- **Solution:** Install Ruby using the instructions in Step 1

## Need Help?

See the full [README.md](README.md) for detailed documentation and troubleshooting.
