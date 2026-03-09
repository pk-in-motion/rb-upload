# Dailymotion Video Upload App

Simple TypeScript + Express app that publishes a video to Dailymotion using the flow you provided.

## What it does

- Serves a browser form at `http://localhost:3000`
- Sends the form payload to `POST /api/upload`
- Backend calls Dailymotion partner endpoint:
  - `POST https://partner.api.dailymotion.com/rest/user/{userId}/videos`
- Includes your helper flow:
  - `objectToFormData(uploadParams)`
  - `postPublishVideoToDailymotion(request, formData)`

## Setup

1. Install dependencies:

```bash
npm install
```

2. Create your env file:

```bash
cp .env.example .env
```

3. Set a valid token:

```env
DAILYMOTION_PARTNER_TOKEN=your_real_partner_token
```

4. Run in dev mode:

```bash
npm run dev
```

5. Open:

```text
http://localhost:3000
```

## Build and start

```bash
npm run build
npm start
```

## API

### `POST /api/upload`

JSON payload example:

```json
{
  "title": "Video Title",
  "description": "Video Description",
  "url": "https://streaming.dmvs-apac.com/videoId.mp4",
  "thumbnail_url": "https://thumbnail.jpg",
  "channel": "tech",
  "language": "en",
  "is_created_for_kids": "false",
  "private": "false",
  "userId": "x1abc123",
  "tags": "tag1,tag2,tag3"
}
```
