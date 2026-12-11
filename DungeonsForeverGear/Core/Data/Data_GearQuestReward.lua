local ns = _G.DF_NS or {}
local E = C_EncodingUtil
local function D(b64)
    if type(b64) ~= 'string' then return nil end
    local ok1, bytes = pcall(E.DecodeBase64, b64)
    if not ok1 or type(bytes) ~= 'string' then return nil end
    local ok2, raw = pcall(E.DecompressString, bytes, 1)
    if not ok2 or type(raw) ~= 'string' then return nil end
    local ok3, val = pcall(E.DeserializeCBOR, raw)
    if not ok3 then return nil end
    return val
end
local B = {
  ["GearRewardQ"] = "eJxVlntsU1Ucxxm9pZt1rOs26aeXW2Db3dYRW8ZIFaGAg0uLwniYDDYYmgjIFBHY5KUxoZGnAQ34GKAEQR7/CEblpbzELKAmPDQCokTjIyEYDa8pioLnd9vbxH++5/P7nZ5z7vmd8/udHsgZQPQS/kUYf5E3kPhv+LcS/100cRmjkMSvovFrFC0g/C/5JwjftvWOaOJGCqOCUAeJTofKcyn2kLjp2ANcFG8hNxg4y5AciroGu7jOPxDsktMySmiQosUXqC4hfwH+MjSd3HDgbLCLNrKX6lq4Sqi30DqSfTAeIlmK8TDJMox6kuUYo0maGOPoXyPrJisxxpOswhhDMowxluBwtFZCdWhBQoohZNk6UhYLJUSrEyny8+k+gOqkQ8lBagfDMB4k2JBCG4NWT3Airi8ITkFbSLDZ1qm2Poo2n+Bjtj6O1kGkCV8Lgxu5p5nBTbZOtnUK90xhcLNo5Cl8hxkxTb5m5AwCRVTNJ28eVQtE/avo2kFwLVqA4DrR2LIURZUUfUNsuUMNiyi9Svk6vCuIvZTtX61oNkW/E1uTpVccqnsZFtFtl4rq/AepWytW3TpbX6XYTd1rorFNlDQRfBfNILjL1t2isS3Kr04l9IHsIbkZ40Ox9sihuU5fVJM+e0Yc+wI7pdmP65i0B1RL4AiuTrEOBnYQez8z0RE8N6U9qloiH0ngIh/jqyJyMIUvhK9CejvQbkl7HO0haU9k2s/Qdkt7Uk1N6DR5plin1ZG9B28rTh5OZT5KbVf6LuCdRNU58u8V6yLeOWhXyFlM5IfMenS/ng7O3f+oVYhcw7dWZvrFnohIp7Kpvkn3C/S7Q6GXmi4UvENNjijdcf1BjSb+aDd69iGaJ7+v/5tendTfEnWb5KSIFsouozq+cqIGvh+JhmztY2spBfvVqpYu2VIl1NMmrBBsw+qlVLySKC3Visx+8n2bMPurCyQ9pZJd56Wn1u4RX7ntY3gl+jLM+/CGiNZmVqqSvu+EwnaGYg6S/vykfK0Z567TmENsHSoxNIeJlo1MFZK7AUbjPiVj71dj2/wwDvdJGJ/xDkp7vU3kLBI7ruzWb4WGKJp5B71BnSTRMRR8jz7J5rGK5Rcj5LdX8ExX10ZX2XeL6CMpCobj24E1NoXejr4eZuJSl7lFqWx5mhqUypXhDVI/VorvCfF5xDfJ8VmNdp2hqI2uR8WeLPZLQlNsItFMSbuyE3/KRWr9WuRnme2NVGa69Drm6/+3Q6cyl5C+87jrS/q24t5O3zbRMdMobsaap779WfQl1LZSPBXraWW/ib4Ja5ZDiVlqdazZ6BuxnkFvw5pj61ylsuoSOdpjWK3i7bVchRvX6xJ660lndmumQ+YKue7mSlGr0YmcFXZo6J4UzIDPyduYToG4quz+t/BvJn7DoWi9HFJ0Dv4X6Hc//uXEVmVrz0qHohOcM4qOd0jFDC9452K2Z0j20C5r1WJuIPco5kbR6LjsmPXOmJp2qfF6kxPX2vUSRb3RsYOWU6kD7pTkcfFz+KY7voJJGZ88PPH0w1O7WX5T+7bt1awm+6URmpi9H1b68hXuTdeugVtkZG+hrQ5ZwyVd3EJ1WRpsX3CMvVLWjH3pImcNtNNAqDKbbGVOmlp9nFS2emcpJBQWMhwy19vxEnrePn2htizFnGQPHZOM6HE8sF2MQyp73F+mcG/D/amKwdk1Ml83odVZmirJeFWo2SZ6nLQr+5lR6doXP0RJLvHDog3LKO2kYalosgJjAokJlKwhcRh3BYkjth619RPRuhZ55Mq+xqsTv0WRi/h1+WMR2yxPTfgs+R2Ez8lTN+CSzN/vKv7bxFUt9zfjbyN+xqH8y1Kv4185dnS0fSH7qzqG56qqMER+klIeaZQK67kR2ImnU0nf2/KEVe+Qx8hcincenr8C2/H8rcR8UWx9siov/wF/5gzc",
}
ns.GearRewardQ = D(B["GearRewardQ"])
