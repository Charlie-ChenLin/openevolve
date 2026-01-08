curl http://localhost:8000/v1/chat/completions \
  -H "Authorization: Bearer local-anything" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen2.5-0.5b-local",
    "messages": [
      {"role":"system","content":"You are a helpful assistant."},
      {"role":"user","content":"say that Im Coldplay 3 times plz."}
    ],
    "temperature": 0.7,
    "max_tokens": 256
  }'
