# Dailymotion Video Upload Script

This repository contains `dailymotion_upload.rb`, a standalone Ruby utility that follows the [official Dailymotion upload guide](https://developers.dailymotion.com/docs/upload-videos#/) to authenticate, upload a video file, and publish it with metadata in one command.

## Requirements

- Ruby 2.7+ (tested against Ruby 3.x – only standard library dependencies are used).
- A Dailymotion developer account with an API key that has the `manage_videos` scope enabled.
- An existing video file in any of the formats Dailymotion accepts (MP4, MOV, etc.).

## Environment variables

The script expects the following variables to be present in your shell session:

| Variable | Description |
| --- | --- |
| `DAILYMOTION_CLIENT_ID` | OAuth client id from the Dailymotion developer console |
| `DAILYMOTION_CLIENT_SECRET` | OAuth client secret |
| `DAILYMOTION_USERNAME` | Account username (used for the resource-owner password flow) |
| `DAILYMOTION_PASSWORD` | Account password (matching the user above) |

Example:

```bash
export DAILYMOTION_CLIENT_ID=your_app_key
export DAILYMOTION_CLIENT_SECRET=your_app_secret
export DAILYMOTION_USERNAME=creator@example.com
export DAILYMOTION_PASSWORD='super secret passphrase'
```

> **Note:** The password flow is the fastest way to script uploads, but Dailymotion recommends switching to a long-lived refresh token in production. This script can easily be adapted if you already store refresh tokens.

## Usage

```bash
ruby dailymotion_upload.rb \
  --file ~/Videos/demo.mp4 \
  --title "Launch recap" \
  --description "Highlights from the demo day." \
  --channel tech \
  --tags "launch,highlights,startup" \
  --private
```

Key flags:

- `--file` (required): path to the video file you want to upload.
- `--title`, `--description`: optional metadata. Title falls back to the filename.
- `--channel`: any valid Dailymotion channel slug (e.g., `news`, `tech`, `sport`).
- `--tags`: comma-separated list (`"tag-one,tag-two"`). Spaces are trimmed automatically.
- `--private` / `--public`: whether the video is published immediately. Default is public.

On success the script will print the new video id as well as the watch URL. Any API error is surfaced with the HTTP code and message coming back from Dailymotion so you can quickly diagnose authentication, quota, or validation issues.

## macOS quickstart

1. **Install Ruby (if needed).** On Apple silicon:
   ```bash
   brew install ruby
   echo 'export PATH="/opt/homebrew/opt/ruby/bin:$PATH"' >> ~/.zshrc
   source ~/.zshrc
   ```
   Intel users can replace `/opt/homebrew` with `/usr/local`.
2. **Clone this repository** (or copy the script into your workspace) and `cd` into it.
3. **Set the environment variables** listed above in the same terminal session.
4. **Run the script** with `ruby dailymotion_upload.rb --file /path/to/video.mp4 [options]`.
5. (Optional) Add the command to an Automator workflow or a shell script if you plan to batch uploads.

macOS already ships with the certificates required for HTTPS, so no extra SSL setup is needed. If you are behind a corporate proxy, export `https_proxy` before running the script so Ruby's `Net::HTTP` can tunnel the API calls correctly.

## Troubleshooting tips

- **401 Unauthorized:** double-check client id/secret, username/password, and that your application has the `manage_videos` scope enabled in the Dailymotion dashboard.
- **413 Request Entity Too Large / timeout:** ensure the upload URL is reachable (no firewall) and that you have sufficient upstream bandwidth. The script relies on the direct upload endpoint (`/file/upload`) documented by Dailymotion.
- **Validation errors when creating the video:** Dailymotion responds with a descriptive `message` field (e.g., invalid channel or missing title). The script surfaces this verbatim so you can adjust the flags and retry immediately.
