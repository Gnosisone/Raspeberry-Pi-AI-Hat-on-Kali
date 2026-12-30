# 09 — Run LLMs on the Hailo-10H (hailo-ollama)

Once the base guide (docs/01–08) has the Hailo AI HAT+ working on Kali
(driver, firmware, HailoRT), this adds the **LLM inference layer**: running
language models directly on the Hailo-10H NPU with **hailo-ollama**.

Tested on: Raspberry Pi 5 · Kali 2026.4 · kernel 6.12.119 · HailoRT 5.1.1

## Prerequisites
- Base guide complete — `hailortcli fw-control identify` returns HAILO10H and
  firmware 5.1.1 (see docs/08).
- `jq` installed — `sudo apt install jq` (MIT; official Debian/Kali repo).

## 1. Install hailo-ollama
hailo-ollama is provided by the `hailo-gen-ai-model-zoo` package:

    sudo dpkg -i hailo_gen_ai_model_zoo_5.1.1_arm64.deb

Confirm (alongside HailoRT):

    dpkg -l | grep -i hailo
    # ii  h10-hailort             5.1.1  arm64  AI acceleration runtime library for Hailo hardware
    # ii  hailo-gen-ai-model-zoo  5.1.1  arm64  Hailo Model Zoo Gen AI

## 2. Lock the server to localhost (security)
By default hailo-ollama may listen on 0.0.0.0. Lock it to localhost in
`~/.config/hailo-ollama/hailo-ollama.json`:

    {
      "server":  { "host": "127.0.0.1", "port": 8000 },
      "library": { "host": "dev-public.hailo.ai", "port": 443 },
      "main_poll_time_ms": 200
    }

## 3. Start the server and pull a model
`hailo-ollama` has no `--help` — running it starts the server (port 8000):

    hailo-ollama

Pull a model via the Ollama-compatible API (the field is `model`, not `name`):

    curl -s http://localhost:8000/api/pull \
      -H 'Content-Type: application/json' \
      -d '{"model":"qwen2.5-instruct:1.5b"}'
    # -> {"status":"success"}

List models:

    curl -s http://localhost:8000/api/tags | jq

Models tested (HEF): qwen2.5-instruct:1.5b, qwen2.5-coder:1.5b, qwen2:1.5b,
deepseek_r1_distill_qwen:1.5b, llama3.2:3b.

## 4. Query a model
Use the helper script `scripts/ask-llm-hailo.sh` (it builds the JSON request
with jq, so apostrophes and accents don't break it):

    chmod +x scripts/ask-llm-hailo.sh
    ./scripts/ask-llm-hailo.sh qwen2.5-instruct:1.5b "what is a beam?"

## Notes
- Keep the driver, firmware and HailoRT at the same version (5.1.1 here).

## See also
- docs/07-userspace-library.md
- docs/08-cold-boot-verify.md
- troubleshooting/hailo-ollama-startup.md

## Credits
- Base: Gnosisone — this repository.
- LLM layer: JF Raymond — jf-ia-lab.com
- Knowledge partner: Claude Opus 4.8