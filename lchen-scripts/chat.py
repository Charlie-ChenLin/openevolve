# from openai import OpenAI
# client = OpenAI(base_url="http://localhost:8000/v1", api_key="local-anything")

# resp = client.chat.completions.create(
#     model="qwen2.5-0.5b-local",
#     messages=[
#         {"role":"system","content":"You are a helpful assistant."},
#         {"role":"user","content":"输出三次 hi，每行一次。"}
#     ],
#     temperature=0.2,       # 温度：越低越稳（0~2，一般 0~1）
#     top_p=0.9,             # nucleus 采样：保留累计概率 top_p 的候选
# )
# print(resp.choices[0].message.content)


# from openai import OpenAI
# client = OpenAI(base_url="http://localhost:8000/v1", api_key="local-anything")

# resp = client.chat.completions.create(
#     model="qwen2.5-0.5b-local",
#     messages=[
#         {"role":"system","content":"You are a helpful assistant."},
#         {"role":"user","content":"输出三次 hi，每行一次。"}
#     ],
#     # —— 官方支持字段（SDK 直接识别）——
#     temperature=3,
#     top_p=0.9,
#     max_tokens=32,
#     stop=["</s>"],
#     presence_penalty=0.0,
#     frequency_penalty=0.2,
#     n=10,
#     # —— vLLM 扩展字段（通过 extra_body 透传到服务端）——
#     extra_body={
#         "top_k": 50,
#         "repetition_penalty": 1.05,
#         "seed": 123,
#     },
# )
# print(resp.choices[0].message.content)


import requests, json

url = "http://localhost:8000/v1/chat/completions"
headers = {"Authorization": "Bearer local-anything", "Content-Type": "application/json"}
payload = {
    "model": "qwen2.5-0.5b-local",
    "messages": [
        {"role": "system", "content": "You are a helpful assistant."},
        {"role": "user", "content": "输出三次 hi，每行一次。"}
    ],
    "temperature": 0.2,
    "top_p": 0.9,
    "max_tokens": 32,
    "stop": ["</s>"],
    # vLLM 扩展
    "top_k": 50,
    "repetition_penalty": 1.05,
    "seed": 123,
}
r = requests.post(url, headers=headers, data=json.dumps(payload), timeout=600)
print(r.json()["choices"][0]["message"]["content"])

