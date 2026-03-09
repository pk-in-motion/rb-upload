export interface DailymotionVideoResult {
  id: string;
  status: string;
  title?: string;
  publishing_progress?: number;
  created_time?: number;
  private_id?: string;
}

interface UserToken {
  partnerToken: string;
}

export const objectToFormData = (data: Record<string, string>): FormData => {
  const formData = new FormData();
  for (const [key, value] of Object.entries(data)) {
    formData.append(key, value);
  }
  return formData;
};

const getUserToken = async (_userId: string): Promise<UserToken> => {
  const partnerToken = process.env.DAILYMOTION_PARTNER_TOKEN;
  if (!partnerToken) {
    throw new Error(
      "Missing DAILYMOTION_PARTNER_TOKEN. Add it to your .env before uploading."
    );
  }

  return { partnerToken };
};

const jsonBody = async <T>(response: Response): Promise<T> => {
  return (await response.json()) as T;
};

export const postPublishVideoToDailymotion = async (
  request: Request,
  bodyParam?: FormData
): Promise<DailymotionVideoResult> => {
  const body = bodyParam ? bodyParam : await request.clone().formData();
  body.append("published", "true");
  const userId = body.get("userId");
  body.delete("userId");

  if (!bodyParam) {
    body.delete("pageId");
    body.delete("videoId");
    body.delete("videoType");
  }

  body.append(
    "fields",
    "status,id,title,publishing_progress,created_time,private_id"
  );

  const theToken = await getUserToken(`${userId ?? ""}`);

  const uploadHeaders = new Headers();
  uploadHeaders.append("Content-Type", "application/x-www-form-urlencoded");
  uploadHeaders.append("Authorization", `Bearer ${theToken.partnerToken}`);

  const searchParams = new URLSearchParams();
  body.forEach((value, key) => {
    searchParams.append(key, String(value));
  });
  const parameters = searchParams.toString();

  return fetch(`https://partner.api.dailymotion.com/rest/user/${userId}/videos`, {
    method: "POST",
    body: parameters,
    headers: uploadHeaders,
  })
    .then(async (res) => {
      if (res.ok) {
        return jsonBody<DailymotionVideoResult>(res);
      }
      const _err = await res.text();
      console.log(
        "--Error--",
        JSON.stringify({ _err, parameters, token: theToken.partnerToken })
      );
      throw new Error(_err);
    })
    .then((res) => res);
};
