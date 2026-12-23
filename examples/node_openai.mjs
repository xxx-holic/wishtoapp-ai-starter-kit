// npm i openai ; OPENAI_API_KEY=sk-... node node_openai.mjs
import OpenAI from "openai";

const client = new OpenAI({
  baseURL: process.env.OPENAI_BASE_URL ?? "https://sub2api.wishtoapp.com/v1",
  apiKey: process.env.OPENAI_API_KEY,
});

const r = await client.chat.completions.create({
  model: process.env.MODEL ?? "gpt-6-astra",
  messages: [{ role: "user", content: "Hello from WishToApp starter kit!" }],
});
console.log(r.choices[0].message.content);
