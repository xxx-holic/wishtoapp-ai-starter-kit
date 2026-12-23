"""Minimal OpenAI SDK example against an OpenAI-compatible gateway.

pip install openai
set OPENAI_API_KEY=sk-...   (PowerShell: $env:OPENAI_API_KEY="sk-...")
"""
import os

from openai import OpenAI

client = OpenAI(
    base_url=os.environ.get("OPENAI_BASE_URL", "https://sub2api.wishtoapp.com/v1"),
    api_key=os.environ["OPENAI_API_KEY"],
)
model = os.environ.get("MODEL", "gpt-6-astra")

resp = client.chat.completions.create(
    model=model,
    messages=[{"role": "user", "content": "用一句话介绍你自己。"}],
)
print(resp.choices[0].message.content)

print("--- streaming ---")
stream = client.chat.completions.create(
    model=model,
    messages=[{"role": "user", "content": "数到 5。"}],
    stream=True,
)
for chunk in stream:
    delta = chunk.choices[0].delta.content if chunk.choices else None
    if delta:
        print(delta, end="", flush=True)
print()
